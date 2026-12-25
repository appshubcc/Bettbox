part of '../controller.dart';

extension AppControllerSyncDocument on AppController {
  static final _defaults = syncJsonMap(
    Config(themeProps: defaultThemeProps).toJson(),
  );

  Future<Map<String, dynamic>> captureSyncDocument(
    Map<String, dynamic> baseline,
  ) async {
    final store = SyncAssetStore(await appPath.homeDirPath);
    final snapshot = globalState.config;
    final config = syncJsonMap(snapshot.toJson());
    final profiles = <String, String>{};
    for (final row in (config['profiles'] as List? ?? const [])) {
      if (row is! Map) continue;
      final profile = Map<String, dynamic>.from(row);
      final id = profile['id'];
      if (id is! String ||
          profile['bundle'] != null ||
          (profile['url'] is String &&
              (profile['url'] as String).isNotEmpty &&
              !isLocalSyncUrl(profile['url']))) {
        continue;
      }
      final content = store.read(SyncAssetStore.profile(id));
      if (content == null) {
        throw const FormatException('Local profile file is missing');
      }
      validateSyncProfileFile(content);
      profiles[id] = content;
    }
    final bodies = <String, String>{};
    final scriptRows =
        (config['scriptProps'] as Map?)?['scripts'] as List? ?? const [];
    for (final row in scriptRows) {
      if (row is! Map || row['id'] is! String) continue;
      final id = row['id'] as String;
      final content = store.read(SyncAssetStore.script(id));
      if (content != null) bodies[id] = content;
    }
    final managed = ManagedScript.isCustom(snapshot.managedProps)
        ? await ManagedScript.read(snapshot.managedProps)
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
    final selected = {
      for (final row in (document['profiles'] as List? ?? const []))
        if (row is Map && row['id'] is String) row['id'] as String: row,
    };
    for (final profile in next.profiles) {
      if (profile.bundle != null) continue;
      final row = selected[profile.id];
      if (row == null || row['file'] is! String) continue;
      final path = SyncAssetStore.profile(profile.id);
      final content = row['file'] as String;
      if (store.read(path) != content) changes[path] = content;
    }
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
    final oldManagedBody = hadCustomManaged
        ? await ManagedScript.read(before.managedProps)
        : null;
    final managedChanged = managedBody is String
        ? !hadCustomManaged || oldManagedBody != managedBody
        : hadCustomManaged;
    if (managedBody is String) {
      changes[SyncAssetStore.script(managedScriptId)] = managedBody;
    } else if (hadCustomManaged) {
      changes[SyncAssetStore.script(managedScriptId)] = null;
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
    for (final old in before.profiles) {
      final row = selected[old.id];
      if (row == null || (row['file'] == null && row['url'] != old.url)) {
        final path = SyncAssetStore.profile(old.id);
        if (store.exists(path)) changes[path] = null;
      }
    }
    if (!identical(globalState.config, before) &&
        globalState.config != before) {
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

    await store.replace(changes, commit: commit, restore: restore);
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
