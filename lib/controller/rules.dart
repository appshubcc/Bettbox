part of '../controller.dart';

extension AppControllerRules on AppController {
  Map<String, String> _ruleNodeTargetMap(
    String profileId,
    ClashConfigSnippet snippet, {
    required bool managed,
  }) {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    final scripted = profile != null && globalState.nodesScripted(profile);
    return _ref
        .read(nodesProvider)
        .ruleTargets(profileId, snippet, managed: managed, scripted: scripted);
  }

  List<String> ruleNodeTargets(
    String profileId,
    ClashConfigSnippet snippet, {
    required bool managed,
  }) =>
      _ruleNodeTargetMap(profileId, snippet, managed: managed).values.toList();

  Future<void> addOverlayRules(String nodeId, List<String> routes) async {
    if (routes.isEmpty) return;
    final profile = _ref.read(currentProfileProvider);
    if (profile == null) {
      globalState.showNotifier(appLocalizations.nullProfileDesc);
      return;
    }
    final snippet = await _loadEffectiveSnippet(profile.id);
    if (snippet == null) return;
    final current = _ref.read(profilesProvider).getProfile(profile.id);
    if (current == null) return;
    final managed = current.isManaged;
    final target = _ruleNodeTargetMap(
      current.id,
      snippet,
      managed: managed,
    )[nodeId];
    if (target == null) {
      globalState.showNotifier(appLocalizations.overlayUnloaded);
      return;
    }
    final existing = managed
        ? _ref.read(managedSettingProvider).rules
        : current.overrideData.rule.rules;
    final covered = <String>{
      for (final rule in existing)
        if (ParsedRule.parseString(rule.value)
            case ParsedRule(
              ruleAction: RuleAction.IP_CIDR || RuleAction.IP_CIDR6,
              src: false,
              ruleTarget: final ruleTarget,
              content: final content?,
            )
            when ruleTarget == target)
          content,
    };
    final added = [
      for (final route in routes)
        if (covered.add(route)) Rule.value('IP-CIDR,$route,$target,no-resolve'),
    ];
    if (added.isEmpty && (managed || current.overrideData.enable)) {
      _showRuleView(current.id, appLocalizations.overlayRulesExist);
      return;
    }
    _prependRules(
      current.id,
      added,
      scope: managed ? RuleScope.managed : RuleScope.profile,
    );
    if (showVpnRestartTip(_ref)) return;
    _showRuleAdded(current.id, managed: managed);
  }

  Future<void> handleQuickAddRule(Metadata metadata) async {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null) {
      globalState.showNotifier(appLocalizations.nullProfileDesc);
      return;
    }
    final snippet = await _loadEffectiveSnippet(profile.id);
    if (snippet == null) return;
    final managed = profile.isManaged;
    final result = await globalState
        .showAdaptiveSheet<({List<Rule> rules, RuleScope scope})>(
          child: AddRuleDialog(
            snippet: snippet,
            metadata: metadata,
            managed: managed,
            scope: managed ? RuleScope.managed : RuleScope.profile,
            nodes: ruleNodeTargets(profile.id, snippet, managed: managed),
          ),
        );
    if (result == null) return;
    _prependRules(profile.id, result.rules, scope: result.scope);
    _showRuleAdded(
      profile.id,
      managed: managed || result.scope == RuleScope.global,
    );
  }

  Future<ClashConfigSnippet?> _loadEffectiveSnippet(String profileId) {
    return safeRun(
      () async => ClashConfigSnippet.fromJson(
        await globalState.getProfileSnippet(profileId, effective: true),
      ),
      needLoading: true,
    );
  }

  void _prependRules(
    String profileId,
    List<Rule> rules, {
    required RuleScope scope,
  }) {
    if (scope != RuleScope.profile) {
      _ref
          .read(managedSettingProvider.notifier)
          .updateState(
            (state) => scope == RuleScope.global
                ? state.copyWith(globalRules: [...rules, ...state.globalRules])
                : state.copyWith(rules: [...rules, ...state.rules]),
          );
    } else {
      _ref.read(profilesProvider.notifier).updateProfile(profileId, (state) {
        final overrideData = state.overrideData;
        return state.copyWith(
          overrideData: overrideData.copyWith(
            enable: true,
            rule: overrideData.rule.updateRules(
              (current) => [...rules, ...current],
            ),
          ),
        );
      });
    }
    setupClashConfigDebounce();
  }

  void _showRuleAdded(String profileId, {required bool managed}) {
    _showRuleView(
      profileId,
      managed ? appLocalizations.ruleAdded : appLocalizations.nonManagedRuleTip,
    );
  }

  void _showRuleView(String profileId, String message) {
    globalState.showNotifier(
      message,
      actionLabel: appLocalizations.view,
      onAction: () {
        if (!this.context.mounted) return;
        BaseNavigator.push(
          this.context,
          OverrideProfileView(profileId: profileId),
        );
      },
    );
  }

  Future<bool> deleteNodes(Set<String> ids, {required String message}) async {
    if (ids.isEmpty) return false;
    final plan = await _rulesOfNodes(ids);
    final total =
        plan.sharedRuleIds.length +
        plan.profileRuleIds.values.fold(0, (sum, set) => sum + set.length);
    final confirmed = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: total > 0
            ? '$message\n${appLocalizations.deleteNodeRulesTip(total)}'
            : message,
      ),
      confirmText: appLocalizations.delete,
    );
    if (confirmed != true) return false;
    final beforeSetup = _ref.read(needSetupProvider);
    _ref.read(nodesProvider.notifier).removeAll(ids);
    if (plan.sharedRuleIds.isNotEmpty) {
      _ref
          .read(managedSettingProvider.notifier)
          .updateState(
            (state) => state.copyWith(
              rules: [
                for (final rule in state.rules)
                  if (!plan.sharedRuleIds.contains(rule.id)) rule,
              ],
            ),
          );
    }
    final currentProfileId = _ref.read(currentProfileIdProvider);
    var reloadCurrentOverride = false;
    for (final MapEntry(key: profileId, value: ruleIds)
        in plan.profileRuleIds.entries) {
      if (ruleIds.isEmpty) continue;
      final profile = _ref.read(profilesProvider).getProfile(profileId);
      if (profile != null &&
          profileId == currentProfileId &&
          profile.overrideData.enable) {
        reloadCurrentOverride = true;
      }
      _ref.read(profilesProvider.notifier).updateProfile(profileId, (state) {
        final overrideData = state.overrideData;
        return state.copyWith(
          overrideData: overrideData.copyWith(
            rule: overrideData.rule.updateRules(
              (rules) => [
                for (final rule in rules)
                  if (!ruleIds.contains(rule.id)) rule,
              ],
            ),
          ),
        );
      });
    }
    if (reloadCurrentOverride && _ref.read(needSetupProvider) == beforeSetup) {
      setupClashConfigDebounce();
    }
    return true;
  }

  Future<ClashConfigSnippet?> _tryLoadEffectiveSnippet(String profileId) async {
    try {
      return ClashConfigSnippet.fromJson(
        await globalState.getProfileSnippet(
          profileId,
          effective: true,
          silent: true,
        ),
      );
    } on Object catch (e) {
      commonPrint.warn('Load profile snippet failed ($profileId): $e');
      return null;
    }
  }

  Future<({Set<String> sharedRuleIds, Map<String, Set<String>> profileRuleIds})>
  _rulesOfNodes(Set<String> ids) async {
    const empty = (
      sharedRuleIds: <String>{},
      profileRuleIds: <String, Set<String>>{},
    );
    final nodes = _ref.read(nodesProvider);
    final removedNames = {
      for (final node in nodes)
        if (ids.contains(node.id) && node.name.isNotEmpty) node.name,
    };
    if (removedNames.isEmpty) return empty;
    final profiles = _ref.read(profilesProvider);
    final managedProfiles = [
      for (final profile in profiles)
        if (profile.isManaged) profile,
    ];
    final sharedCandidates = [
      for (final item in nodeIpRules(_ref.read(managedSettingProvider).rules))
        if (mayBeRuleTargetOf(item.target, removedNames)) item,
    ];
    final candidateProfiles = <Profile, List<({Rule rule, String target})>>{};
    for (final profile in profiles) {
      final candidates = [
        for (final item in nodeIpRules(profile.overrideData.rule.rules))
          if (mayBeRuleTargetOf(item.target, removedNames)) item,
      ];
      if (candidates.isNotEmpty) {
        candidateProfiles[profile] = candidates;
      }
    }
    final checkShared =
        sharedCandidates.isNotEmpty && managedProfiles.isNotEmpty;
    if (!checkShared && candidateProfiles.isEmpty) return empty;
    final result = await safeRun(() async {
      final snippets = <String, ClashConfigSnippet?>{};
      Future<ClashConfigSnippet?> loadSnippet(String profileId) async {
        if (snippets.containsKey(profileId)) return snippets[profileId];
        return snippets[profileId] = await _tryLoadEffectiveSnippet(profileId);
      }

      var sharedRuleIds = <String>{};
      if (checkShared) {
        final removedTargets = <String>{};
        final keptTargets = <String>{};
        var failed = false;
        for (final profile in managedProfiles) {
          final snippet = await loadSnippet(profile.id);
          if (snippet == null) {
            failed = true;
            break;
          }
          final (:removed, :kept) = nodes.removedRuleTargets(
            profile.id,
            snippet,
            removedIds: ids,
            managed: true,
          );
          removedTargets.addAll(removed);
          keptTargets.addAll(kept);
        }
        if (!failed) {
          final removable = removedTargets.difference(keptTargets);
          sharedRuleIds = {
            for (final item in sharedCandidates)
              if (removable.contains(item.target)) item.rule.id,
          };
        }
      }
      final profileRuleIds = <String, Set<String>>{};
      for (final MapEntry(key: profile, value: candidates)
          in candidateProfiles.entries) {
        final snippet = await loadSnippet(profile.id);
        if (snippet == null) continue;
        final (:removed, :kept) = nodes.removedRuleTargets(
          profile.id,
          snippet,
          removedIds: ids,
          managed: profile.isManaged,
          scripted: !profile.isManaged && globalState.nodesScripted(profile),
        );
        final removable = removed.difference(kept);
        final matched = {
          for (final item in candidates)
            if (removable.contains(item.target)) item.rule.id,
        };
        if (matched.isNotEmpty) {
          profileRuleIds[profile.id] = matched;
        }
      }
      return (sharedRuleIds: sharedRuleIds, profileRuleIds: profileRuleIds);
    }, needLoading: true);
    return result ?? empty;
  }
}
