part of '../controller.dart';

extension AppControllerRules on AppController {
  Map<String, String> _ruleNodeTargetMap(
    String profileId,
    ClashConfigSnippet snippet, {
    required bool managed,
  }) {
    final used = {
      ...snippet.proxies,
      for (final group in snippet.proxyGroups) group.name,
      ...RuleTarget.values.map((item) => item.name),
      'REJECT-DROP',
      'COMPATIBLE',
      'PASS',
      'GLOBAL',
    };
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    final scripted = profile != null && globalState.nodesScripted(profile);
    final targets = <String, String>{};
    for (final node in _ref.read(nodesProvider)) {
      if (!node.activeOf(profileId, managed: managed, scripted: scripted)) {
        continue;
      }
      var name = node.name;
      for (var index = 2; used.contains(name); index++) {
        name = '${node.name} $index';
      }
      used.add(name);
      targets[node.id] = name;
    }
    return targets;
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
      globalState.showNotifier(appLocalizations.overlayRulesExist);
      return;
    }
    _prependRules(current.id, added, shared: managed);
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
        .showAdaptiveSheet<({List<Rule> rules, bool shared})>(
          child: AddRuleDialog(
            snippet: snippet,
            metadata: metadata,
            shared: managed ? true : null,
            nodes: ruleNodeTargets(profile.id, snippet, managed: managed),
          ),
        );
    if (result == null) return;
    _prependRules(profile.id, result.rules, shared: result.shared);
    _showRuleAdded(profile.id, managed: managed);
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
    required bool shared,
  }) {
    if (shared) {
      _ref
          .read(managedSettingProvider.notifier)
          .updateState(
            (state) => state.copyWith(rules: [...rules, ...state.rules]),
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
    globalState.showNotifier(
      managed ? appLocalizations.ruleAdded : appLocalizations.nonManagedRuleTip,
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
}
