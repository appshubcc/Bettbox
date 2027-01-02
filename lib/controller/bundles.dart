part of '../controller.dart';

extension AppControllerBundles on AppController {
  Future<void> createBundle({
    required String label,
    required List<BundleMember> members,
    bool collapsed = false,
    ProfileUsageStyle usageStyle = ProfileUsageStyle.bar,
    String? scriptId,
  }) {
    return _bundleLock.synchronized(() async {
      final profile = Profile.normal(label: label).copyWith(
        autoUpdate: false,
        usageStyle: usageStyle,
        scriptId: scriptId,
        bundle: ProfileBundle(members: members, collapsed: collapsed),
      );
      await addProfile(await _generateBundle(profile, refresh: false));
    });
  }

  Future<void> generateBundle(
    String id, {
    bool refresh = false,
    Profile Function(Profile profile)? update,
  }) {
    return _bundleLock.synchronized(() async {
      final current = _ref.read(profilesProvider).getProfile(id);
      if (current == null || current.bundle == null) return;
      final profile = update?.call(current) ?? current;
      if (refresh) _refreshingBundleIds.add(id);
      setProfile(current.copyWith(isUpdating: true));
      try {
        final file = File(await appPath.getProfilePath(id));
        final modified = await file.exists()
            ? (await file.stat()).modified
            : null;
        final generated = await _generateBundle(profile, refresh: refresh);
        final previous = _ref.read(profilesProvider).getProfile(id);
        final latest = previous == null
            ? null
            : update?.call(previous) ?? previous;
        final latestBundle = latest?.bundle;
        if (latest == null || latestBundle == null) return;
        final setup = _ref.read(needSetupProvider);
        setProfile(
          latest.copyWith(
            isUpdating: false,
            lastUpdateDate: generated.lastUpdateDate,
            providerSubscriptions: generated.providerSubscriptions,
            bundle: latestBundle.copyWith(
              report: generated.bundle?.report ?? latestBundle.report,
              failures: generated.bundle?.failures ?? const {},
              scriptKey: generated.bundle?.scriptKey,
            ),
          ),
        );
        if (id != _ref.read(currentProfileIdProvider)) return;
        if (_ref.read(needSetupProvider) != setup) return;
        if (modified != null && modified == (await file.stat()).modified) {
          return;
        }
        applyProfileDebounce(silence: true);
      } finally {
        _refreshingBundleIds.remove(id);
        final latest = _ref.read(profilesProvider).getProfile(id);
        if (latest != null && latest.isUpdating) {
          setProfile(latest.copyWith(isUpdating: false));
        }
      }
    });
  }

  Future<void> updateBundleScript(
    String id,
    String? scriptId, {
    bool regenerate = false,
  }) async {
    final profile = _ref.read(profilesProvider).getProfile(id);
    if (profile == null || profile.bundle == null) return;
    if (scriptId != profile.scriptId) {
      await generateBundle(
        id,
        update: (profile) => profile.copyWith(scriptId: scriptId),
      );
      return;
    }
    if (regenerate) await generateBundle(id);
  }

  Future<void> deleteScript(String label) async {
    final id = _ref
        .read(scriptStateProvider)
        .scripts
        .where((script) => script.label == label)
        .firstOrNull
        ?.id;
    if (id == null) return;
    try {
      for (final profile in _ref.read(profilesProvider)) {
        if (profile.bundle == null || profile.scriptId != id) continue;
        await updateBundleScript(profile.id, null);
      }
    } finally {
      _ref.read(scriptStateProvider.notifier).del(label);
      final pending = <String>[];
      for (final profile in _ref.read(profilesProvider)) {
        if (profile.scriptId != id) continue;
        _ref
            .read(profilesProvider.notifier)
            .updateProfile(profile.id, (p) => p.copyWith(scriptId: null));
        if (profile.bundle != null) pending.add(profile.id);
      }
      scheduleBundles(pending);
    }
  }

  void _repairBundleScripts() {
    final scripts = _ref.read(scriptStateProvider);
    for (final profile in _ref.read(profilesProvider)) {
      if (profile.bundle == null || profile.scriptId == null) continue;
      if (scripts.findScript(profile.scriptId) != null) continue;
      unawaited(safeRun(() => updateBundleScript(profile.id, null)));
    }
    syncScriptBundles();
  }

  String _bundleScriptKey(Script script) =>
      '${script.id}:${script.digest}:${json.encode(script.customOptions ?? const <String, bool>{})}';

  void syncScriptBundles() {
    final scripts = _ref.read(scriptStateProvider);
    scheduleBundles([
      for (final profile in _ref.read(profilesProvider))
        if (profile.bundle case final bundle? when !profile.isManaged)
          if (scripts.findScript(profile.scriptId) case final script?
              when bundle.scriptKey != _bundleScriptKey(script))
            profile.id,
    ]);
  }

  void updateManagedSetting(ManagedProps Function(ManagedProps state) builder) {
    _ref.read(managedSettingProvider.notifier).updateState(builder);
    generateAllBundles();
  }

  ProxyNode _createNode(
    Map<String, dynamic> proxy,
    Set<String> names, {
    String? warpId,
    String? warpToken,
  }) {
    final base = proxy['name']?.toString() ?? '';
    var name = base;
    for (var index = 2; !names.add(name); index++) {
      name = '$base $index';
    }
    return ProxyNode(
      id: utils.uuidV4,
      proxy: {...proxy, 'name': name},
      warpId: warpId,
      warpToken: warpToken,
    );
  }

  Future<({List<Map<String, dynamic>> proxies, int invalid})> _parseNodes(
    String text,
  ) async {
    final res = await clashCore.parseNodes(text);
    final proxies = res['proxies'];
    if (proxies is! List || proxies.isEmpty) {
      if (res['unsupported'] == true) throw appLocalizations.overlayUnsupported;
      final detail = res['detail']?.toString() ?? '';
      switch (res['reason']) {
        case 'full_config':
          throw appLocalizations.nodeImportFullConfig;
        case 'subscription_url':
          throw appLocalizations.nodeImportSubscriptionUrl;
        case 'inner_format':
          throw appLocalizations.nodeImportInnerFormat;
        case 'unsupported_scheme':
          throw appLocalizations.nodeImportUnsupportedScheme(detail);
        case 'unsupported_transport':
          throw appLocalizations.nodeImportUnsupportedTransport(detail);
        case 'no_links':
          throw appLocalizations.nodeImportEmpty;
      }
      final error = res['error']?.toString() ?? '';
      throw error.isEmpty ? appLocalizations.nodeImportEmpty : error;
    }
    final invalid = res['invalid'];
    return (
      proxies: [
        for (final item in proxies)
          if (item is Map) Map<String, dynamic>.from(item),
      ],
      invalid: invalid is num ? invalid.toInt() : 0,
    );
  }

  Future<({List<ProxyNode> nodes, int invalid})> parseNodes(String text) async {
    final (:proxies, :invalid) = await _parseNodes(text);
    final names = {for (final node in _ref.read(nodesProvider)) node.name};
    return (
      nodes: [for (final proxy in proxies) _createNode(proxy, names)],
      invalid: invalid,
    );
  }

  String _localProfileContent() {
    final locale =
        utils.getLocaleForString(_ref.read(appSettingProvider).locale) ??
        utils.getSystemLocale();
    return localProfileTemplate(
      region: localProfileRegion(
        locale.languageCode,
        WidgetsBinding.instance.platformDispatcher.locale.countryCode,
      ),
      selectGroup: appLocalizations.localSelectGroup,
      autoGroup: appLocalizations.localAutoGroup,
    );
  }

  void _detachLocalNodes() {
    final nodes = _ref.read(nodesProvider);
    final removed = nodes.localOnlyIds(_ref.read(profilesProvider));
    _ref.read(nodesProvider.notifier).value = [
      for (final node in nodes)
        if (!removed.contains(node.id))
          node.copyWith(bindings: {...node.bindings}..remove(localProfileId)),
    ];
  }

  Future<void> importNodes(String text) async {
    final res = await safeRun(
      () async {
        final res = await parseNodes(text);
        final existing = _ref.read(profilesProvider).getProfile(localProfileId);
        final created = existing != null
            ? null
            : await Profile.normal(label: appLocalizations.localProfile)
                  .copyWith(id: localProfileId)
                  .saveFileWithString(_localProfileContent());
        _ref.read(nodesProvider.notifier).add([
          for (final node in res.nodes)
            node.copyWith(
              role: NodeRole.regular,
              managedEnable: false,
              scriptEnable: false,
              bindings: const {localProfileId: NodeBinding()},
            ),
        ]);
        if (created != null) await addProfile(created);
        return res;
      },
      needLoading: true,
      silence: false,
      title: appLocalizations.add,
    );
    if (res == null) return;
    globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    toProfiles();
    final profile = _ref.read(profilesProvider).getProfile(localProfileId);
    globalState.showNotifier(
      appLocalizations.nodesAdded(
        res.nodes.length,
        profile?.label ?? appLocalizations.localProfile,
      ),
    );
    if (res.invalid > 0) {
      globalState.showNotifier(appLocalizations.nodeImportSkipped(res.invalid));
    }
  }

  Future<ProxyNode> updateNodeProxy(ProxyNode node, String text) async {
    final (:proxies, invalid: _) = await _parseNodes(text);
    final names = {
      for (final item in _ref.read(nodesProvider))
        if (item.id != node.id) item.name,
    };
    final updated = node.copyWith(
      proxy: _createNode(proxies.first, names).proxy,
    );
    _ref.read(nodesProvider.notifier).setNode(updated);
    return updated;
  }

  Future<ProxyNode> registerWarp() async {
    final res = await clashCore.registerWarp();
    final proxy = res['proxy'];
    if (proxy is! Map) {
      final error = res['error']?.toString() ?? '';
      throw error.isEmpty ? appLocalizations.registerWarpFailed : error;
    }
    final names = {for (final node in _ref.read(nodesProvider)) node.name};
    return _createNode(
      Map<String, dynamic>.from(proxy),
      names,
      warpId: res['id']?.toString(),
      warpToken: res['token']?.toString(),
    );
  }

  Future<int?> testNode(ProxyNode node, {String? dialer}) async {
    final res = await clashCore.testNode(node.proxy, dialer: dialer);
    final error = res['error']?.toString() ?? '';
    final delay = res['delay'];
    return error.isEmpty && delay is num && delay > 0 ? delay.toInt() : null;
  }

  void generateAllBundles() {
    scheduleBundles([
      for (final profile in _ref.read(profilesProvider))
        if (profile.bundle != null && profile.isManaged) profile.id,
    ]);
  }

  Future<void> checkManagedScriptVersionUpgrade() async {
    final digest = ManagedScript.version(_ref.read(managedSettingProvider));
    if (digest.isEmpty) return;
    final currentVersion = '$scriptCacheVersion:$digest';
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final lastVersion = prefs?.getString(lastManagedScriptVersionKey);
    if (lastVersion == currentVersion) return;
    await prefs?.setString(lastManagedScriptVersionKey, currentVersion);
    final hasBundles = _ref.read(profilesProvider).any((p) => p.bundle != null);
    if (hasBundles) {
      generateAllBundles();
    }
    final current = _ref.read(currentProfileProvider);
    if (current != null && current.runsManagedScript) {
      applyProfileDebounce(silence: true);
    }
  }

  void scheduleBundles(Iterable<String> ids) {
    _pendingBundleIds.addAll(ids);
    if (_pendingBundleIds.isEmpty) return;
    debouncer.call(
      FunctionTag.generateBundles,
      _flushBundles,
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> _flushBundles() async {
    final ids = _pendingBundleIds.toList();
    _pendingBundleIds.clear();
    for (final id in ids) {
      try {
        await generateBundle(id);
      } catch (e) {
        final label = _ref.read(profilesProvider).getProfile(id)?.label ?? id;
        commonPrint.error(
          'Generate $label failed: ${e.formatErrorLog}',
          module: 'Profile',
        );
        globalState.showNotifier('$label: ${e.formatError}');
      }
    }
  }

  void syncBundles(List<Profile> previous, List<Profile> next) {
    final regenerate = <String>{};
    var usageChanged = false;
    for (final profile in next) {
      if (profile.bundle != null) continue;
      final old = previous.getProfile(profile.id);
      if (old == null || old == profile) continue;
      final bundles = next.bundlesOf(profile.id);
      if (bundles.isEmpty) continue;
      if (old.lastUpdateDate != profile.lastUpdateDate ||
          old.label != profile.label ||
          old.ageSecretKey != profile.ageSecretKey) {
        regenerate.addAll(bundles.map((bundle) => bundle.id));
      }
      if (old.subscriptionInfo != profile.subscriptionInfo ||
          !mapEquals(
            old.providerSubscriptions,
            profile.providerSubscriptions,
          )) {
        usageChanged = true;
      }
    }
    if (usageChanged) {
      scheduleMicrotask(_syncBundleUsages);
    }
    regenerate.removeAll(_refreshingBundleIds);
    if (regenerate.isNotEmpty) {
      scheduleBundles(regenerate);
    }
  }

  void _syncBundleUsages() {
    final profiles = _ref.read(profilesProvider);
    for (final profile in profiles) {
      if (profile.bundle == null) continue;
      final usages = _bundleUsages(profile, profiles);
      if (mapEquals(usages, profile.providerSubscriptions)) continue;
      setProfile(profile.copyWith(providerSubscriptions: usages));
    }
  }

  Map<String, SubscriptionInfo> _bundleUsages(
    Profile bundle,
    List<Profile> profiles,
  ) => {
    for (final member in bundle.bundle?.members ?? const <BundleMember>[])
      if (profiles.getProfile(member.id) case final target?)
        for (final usage in target.subscriptionUsages) usage.key: usage.value,
  };

  void _detachBundleMember(String id) {
    final regenerate = <String>[];
    for (final profile in _ref.read(profilesProvider).bundlesOf(id)) {
      final bundle = profile.bundle;
      if (bundle == null) continue;
      final members = [
        for (final member in bundle.members)
          if (member.id != id) member,
      ];
      setProfile(
        profile.copyWith(
          bundle: bundle.copyWith(
            members: members,
            failures: {...bundle.failures}..remove(id),
          ),
        ),
      );
      if (members.isNotEmpty) regenerate.add(profile.id);
    }
    scheduleBundles(regenerate);
  }

  Future<Profile> _generateBundle(
    Profile profile, {
    required bool refresh,
  }) async {
    final members = profile.bundle?.members ?? const <BundleMember>[];
    if (refresh) {
      for (final member in members) {
        final target = _ref.read(profilesProvider).getProfile(member.id);
        if (target == null || target.type != ProfileType.url) continue;
        try {
          await updateProfile(target);
        } catch (_) {}
      }
    }
    final profiles = _ref.read(profilesProvider);
    final script = profile.isManaged
        ? await ManagedScript.script(
            _ref.read(managedSettingProvider),
            nodeNames: _ref.read(nodesProvider).regionNodeNames,
          )
        : _ref.read(scriptStateProvider).findScript(profile.scriptId);
    final inputs = <({String prefix, String path})>[];
    final failures = <String, String>{};
    final files = <File>[];
    try {
      for (final member in members) {
        final target = profiles.getProfile(member.id);
        if (target == null) continue;
        try {
          final path = script == null
              ? await globalState.writeExpandedConfig(target, refresh: refresh)
              : await globalState.writeScriptedConfig(
                  target,
                  script,
                  managed: profile.isManaged,
                  expandProviders: true,
                  refresh: refresh,
                  name: member.prefix,
                  members: members,
                );
          files.add(File(path));
          inputs.add((
            prefix: member.prefix ?? bundlePrefixOf(target.label ?? target.id),
            path: path,
          ));
        } catch (e) {
          failures[member.id] = e.formatError.split('\n').first;
        }
      }
      if (inputs.isEmpty) {
        if (failures.isEmpty) throw appLocalizations.bundleNoMembers;
        throw [
          for (final entry in failures.entries)
            '${profiles.getProfile(entry.key)?.label ?? entry.key}: ${entry.value}',
        ].join('\n');
      }
      final report = await clashCore.mergeProfiles(
        output: await appPath.getProfilePath(profile.id),
        members: inputs,
        setup: await globalState.buildValidateParams(profile),
        nodesOnly: script == null,
      );
      return profile.copyWith(
        lastUpdateDate: DateTime.now(),
        providerSubscriptions: _bundleUsages(
          profile,
          _ref.read(profilesProvider),
        ),
        bundle: profile.bundle?.copyWith(
          report: report,
          failures: failures,
          scriptKey: script == null || profile.isManaged
              ? null
              : _bundleScriptKey(script),
        ),
      );
    } finally {
      for (final file in files) {
        try {
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
  }
}
