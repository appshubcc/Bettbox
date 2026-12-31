part of '../controller.dart';

extension AppControllerSyncDocument on AppController {
  static final _defaults = syncJsonMap(
    Config(themeProps: defaultThemeProps).toJson(),
  );

  Future<Map<String, dynamic>> captureSyncDocument(
    Map<String, dynamic> baseline, {
    Config? snapshot,
  }) async {
    snapshot ??= globalState.config;
    final store = SyncAssetStore(await appPath.homeDirPath);
    final config = syncJsonMap(snapshot.toJson());
    final profiles = <String, String>{};
    for (final profile in snapshot.profiles) {
      if (profile.bundle != null ||
          (profile.url.isNotEmpty && !isLocalSyncUrl(profile.url))) {
        continue;
      }
      final content = store.readRequired(SyncAssetStore.profile(profile.id));
      validateSyncProfileFile(content);
      profiles[profile.id] = content;
    }
    final bodies = <String, String>{};
    for (final script in snapshot.scriptProps.scripts) {
      final content = store.read(SyncAssetStore.script(script.id));
      if (content != null) bodies[script.id] = content;
    }
    // The runtime may fall back to its bundled script; never publish that
    // fallback as a user edit when the custom file is missing.
    final managed = ManagedScript.isCustom(snapshot.managedProps)
        ? store.readRequired(SyncAssetStore.script(managedScriptId))
        : null;
    final document = projectSyncDocument(
      config,
      _defaults,
      profileFiles: profiles,
      scriptBodies: bodies,
      managedScript: managed,
      baseline: baseline,
    );
    validateSyncData(document);
    return document;
  }

  Future<void> validateSyncDocument(Map<String, dynamic> document) async {
    validateSyncData(document);
    final local = syncJsonMap(globalState.config.toJson());
    final merged = restoreSyncConfig(local, document, _defaults);
    final translated = Config.fromJson(merged);
    final ids = translated.profiles.map((p) => p.id).toSet();
    for (final row in (document['profiles'] as List? ?? const [])) {
      if (row is! Map || row['file'] is! String) continue;
      final id = row['id'] as String;
      final content = row['file'] as String;
      validateSyncProfileFile(content);
      if (!ids.contains(id)) {
        throw const FormatException('Synced profile is missing');
      }
    }
  }

  Future<void> applySyncDocument(
    Map<String, dynamic> document, {
    Map<String, dynamic>? expected,
  }) async {
    await validateSyncDocument(document);
    final before = globalState.config;
    if (expected != null) {
      final current = await captureSyncDocument(expected);
      if (!syncDocumentsEqual(current, expected)) {
        throw const FileSystemException(
          'Local configuration changed during sync',
        );
      }
    }
    final beforeJson = syncJsonMap(before.toJson());
    final nextJson = restoreSyncConfig(beforeJson, document, _defaults);
    var next = Config.fromJson(nextJson);
    final store = SyncAssetStore(await appPath.homeDirPath);
    final changes = <String, String?>{};
    final nextScripts = {
      for (final row
          in ((document['scriptProps'] as Map?)?['scripts'] as List? ??
              const []))
        if (row is Map && row['id'] is String) row['id'] as String: row,
    };
    for (final row in nextScripts.values) {
      final id = row['id'] as String;
      final content = row['content'];
      if (content is! String) continue;
      final path = SyncAssetStore.script(id);
      if (store.read(path) != content) changes[path] = content;
    }
    final previousScriptIds = {
      for (final script in before.scriptProps.scripts) script.id,
    };
    for (final id in previousScriptIds.difference(nextScripts.keys.toSet())) {
      final path = SyncAssetStore.script(id);
      if (store.read(path) != null) changes[path] = null;
    }
    final managedBody = document['managedScript'];
    final hadCustomManaged = ManagedScript.isCustom(before.managedProps);
    final managedPath = SyncAssetStore.script(managedScriptId);
    final oldManagedBody = hadCustomManaged ? store.read(managedPath) : null;
    final managedChanged = managedBody is String
        ? !hadCustomManaged || oldManagedBody != managedBody
        : hadCustomManaged;
    if (managedBody is String) {
      if (managedChanged) changes[managedPath] = managedBody;
    } else if (hadCustomManaged) {
      changes[managedPath] = null;
      next = next.copyWith(
        managedProps: next.managedProps.copyWith(syncedVersion: null),
      );
    }
    if (managedBody is String && managedChanged) {
      next = next.copyWith(
        managedProps: next.managedProps.copyWith(
          syncedVersion:
              'custom:${managedBody.replaceAll(RegExp(r'\r\n?'), '\n').toMd5()}',
        ),
      );
    }
    final updatedScripts = <Script>[];
    for (final script in next.scriptProps.scripts) {
      final body = nextScripts[script.id]?['content'];
      if (body is! String) {
        updatedScripts.add(script);
        continue;
      }
      final normalized = body.replaceAll(RegExp(r'\r\n?'), '\n');
      final head = normalized.length > 2000
          ? normalized.substring(0, 2000)
          : normalized;
      final updated = script.copyWith(
        content: '',
        digest: normalized.toMd5(),
        compatible: head.contains('Compatible_With_Bettbox'),
        volatile: volatileScriptPattern.hasMatch(normalized),
      );
      updatedScripts.add(updated);
    }
    next = next.copyWith(
      scriptProps: next.scriptProps.copyWith(scripts: updatedScripts),
    );
    if (_updatingProfileIds.isNotEmpty ||
        _refreshingBundleIds.isNotEmpty ||
        (!identical(globalState.config, before) &&
            globalState.config != before)) {
      throw const FileSystemException('Configuration changed during sync');
    }
    var configChanged = false;
    Future<void> commit() async {
      configChanged = true;
      _applyConfig(next);
      if (!await preferences.saveConfig(next)) {
        throw const FileSystemException(
          'Could not persist synced configuration',
        );
      }
    }

    Future<void> restore() async {
      if (!configChanged) return;
      _applyConfig(before);
      if (!await preferences.saveConfig(before) ||
          !syncDocumentsEqual(
            syncJsonMap(globalState.config.toJson()),
            beforeJson,
          )) {
        throw const FileSystemException(
          'Could not restore config after sync failure',
        );
      }
    }

    await store.replace(
      changes,
      before: beforeJson,
      document: document,
      commit: commit,
      restore: restore,
      onCleanupError: (error) => commonPrint.warn(
        'Sync cleanup deferred: ${error.runtimeType}',
        module: 'Sync',
      ),
    );
    if (managedChanged) await ManagedScript.loadBundledDigest();
    if (next.currentProfileId != null) {
      applyProfileDebounce(silence: true);
    }
  }

  void _applyConfig(Config value) {
    _ref.read(appSettingProvider.notifier).updateState((_) => value.appSetting);
    _ref
        .read(themeSettingProvider.notifier)
        .updateState((_) => value.themeProps);
    _ref.read(profilesProvider.notifier).value = value.profiles;
    _ref.read(currentProfileIdProvider.notifier).value = value.currentProfileId;
    _ref.read(overrideDnsProvider.notifier).value = value.overrideDns;
    _ref.read(nodeDnsProvider.notifier).value = value.nodeDns;
    _ref.read(overrideNtpProvider.notifier).value = value.overrideNtp;
    _ref.read(overrideSnifferProvider.notifier).value = value.overrideSniffer;
    _ref.read(overrideTunnelProvider.notifier).value = value.overrideTunnel;
    _ref.read(overrideExperimentalProvider.notifier).value =
        value.overrideExperimental;
    _ref
        .read(nodeExcludeFilterProvider.notifier)
        .updateState((_) => value.nodeExcludeFilter);
    _ref
        .read(healthCheckTimeoutProvider.notifier)
        .updateState((_) => value.healthCheckTimeout);
    _ref.read(testIntervalProvider.notifier).value = value.testInterval;
    _ref.read(testToleranceProvider.notifier).value = value.testTolerance;
    _ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((_) => value.proxiesStyle);
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((_) => value.patchClashConfig);
    _ref
        .read(managedSettingProvider.notifier)
        .updateState((_) => value.managedProps);
    _ref.read(scriptStateProvider.notifier).value = value.scriptProps;
    _ref.read(nodesProvider.notifier).value = value.nodes;
  }
}
