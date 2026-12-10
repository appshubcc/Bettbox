part of '../controller.dart';

extension AppControllerBackup on AppController {
  Future<List<int>> backupData({
    String password = '',
    BackupScope scope = BackupScope.all,
  }) async {
    final homeDirPath = await appPath.homeDirPath;
    final profilesPath = await appPath.profilesPath;
    final scripts = await Future.wait(
      globalState.config.scriptProps.scripts.map(
        (script) async => script.copyWith(content: await script.readContent()),
      ),
    );
    final configJson = json.decode(
      json.encode(globalState.config.copyWith.scriptProps(scripts: scripts)),
    ) as Map<String, dynamic>;
    if (configJson['dav'] is Map) {
      final davMap = Map<String, dynamic>.from(configJson['dav'] as Map);
      if (davMap['user'] is String) {
        davMap['user'] = utils.encryptSecret(davMap['user'] as String);
      }
      if (davMap['password'] is String) {
        davMap['password'] = utils.encryptSecret(davMap['password'] as String);
      }
      configJson['dav'] = davMap;
    }
    if (configJson['appSetting'] case final Map<String, dynamic> appSetting) {
      appSetting.remove('backupPassword');
    }
    if (configJson['themeProps'] case final Map<String, dynamic> themeProps) {
      themeProps.remove('wallpaper');
    }
    configJson[_backupDesktopKey] = system.isDesktop;
    final managedProps = globalState.config.managedProps;
    if (ManagedScript.isCustom(managedProps)) {
      configJson[_managedScriptBackupKey] = await ManagedScript.read(
        managedProps,
      );
    }
    final onlyProfiles = scope == BackupScope.onlyProfiles;
    if (onlyProfiles) {
      configJson.removeWhere((key, _) => !_profileBackupKeys.contains(key));
    }
    final configName = onlyProfiles ? _profilesBackupName : _configBackupName;

    // Get valid profile IDs
    final validProfileIds = globalState.config.profiles
        .map((p) => p.id)
        .toSet();
    final currentProfileId = globalState.config.currentProfileId;

    commonPrint.log(
      'Backing up ${validProfileIds.length} profiles',
      module: 'Backup',
    );

    return Isolate.run<List<int>>(() async {
      // Use ZipFileEncoder like FLClash - more reliable than ZipEncoder + Archive
      final tempDir = Directory.systemTemp;
      final tempZipPath = join(
        tempDir.path,
        'bettbox_backup_${DateTime.now().millisecondsSinceEpoch}.zip',
      );
      final encoder = ZipFileEncoder(
        password: password.isEmpty ? null : password,
      );
      encoder.create(tempZipPath);

      // Add marker file
      final markerData = json.encode({
        'app': 'Bettbox',
        'version': '1.0',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      final markerBytes = utf8.encode(markerData);
      final tempMarkerFile = File(
        join(
          tempDir.path,
          'bettbox_marker_${DateTime.now().millisecondsSinceEpoch}.tmp',
        ),
      );
      await tempMarkerFile.writeAsBytes(markerBytes);
      await encoder.addFile(tempMarkerFile, '.bettbox_marker');
      await tempMarkerFile.delete();

      // Add config file
      final configStr = json.encode(configJson);
      final tempConfigFile = File(
        join(
          tempDir.path,
          'bettbox_config_${DateTime.now().millisecondsSinceEpoch}.tmp',
        ),
      );
      await tempConfigFile.writeAsString(configStr);
      await encoder.addFile(tempConfigFile, configName);
      await tempConfigFile.delete();

      // Add profiles dir (valid subscriptions only)
      final profilesDir = Directory(profilesPath);
      if (await profilesDir.exists()) {
        final files = await profilesDir
            .list(recursive: false)
            .toList(); // First level only

        for (final file in files) {
          if (file is File) {
            // Check if valid subscription config
            final fileName = basename(file.path);
            final profileId = fileName.replaceAll(RegExp(r'\.(yaml|yml)$'), '');

            if (validProfileIds.contains(profileId)) {
              // Normalize path: use Unix-style / separator
              final relativePath = relative(
                file.path,
                from: homeDirPath,
              ).replaceAll('\\', '/');
              await encoder.addFile(file, relativePath);
            }
          }
        }

        // Add current active subscription Providers
        if (currentProfileId != null &&
            validProfileIds.contains(currentProfileId)) {
          final providersDir = Directory(
            join(profilesPath, 'providers', currentProfileId),
          );

          if (await providersDir.exists()) {
            final providerFiles = await providersDir
                .list(recursive: true)
                .toList();

            for (final providerFile in providerFiles) {
              if (providerFile is File) {
                final relativePath = relative(
                  providerFile.path,
                  from: homeDirPath,
                ).replaceAll('\\', '/');
                await encoder.addFile(providerFile, relativePath);
              }
            }
          }
        }
      }

      await encoder.close();

      // Read the zip file and return bytes
      final zipFile = File(tempZipPath);
      final bytes = await zipFile.readAsBytes();
      await zipFile.delete();
      return bytes;
    });
  }

  Future<String> _webDAVBackupFingerprint(DAV dav) async {
    final profiles = _ref.read(profilesProvider);
    final profilesPath = await appPath.profilesPath;
    final meta = json.encode([
      dav.uri,
      dav.fileName,
      ...profiles.map(
        (profile) => profile.backupView.copyWith(lastUpdateDate: null),
      ),
      _ref.read(nodesProvider),
      _ref.read(scriptStateProvider),
      _ref.read(managedSettingProvider),
    ]);
    final ids = profiles.map((profile) => profile.id).toList();
    return Isolate.run(() {
      final builder = BytesBuilder(copy: false)..add(utf8.encode(meta));
      for (final id in ids) {
        final file = File(join(profilesPath, '$id.yaml'));
        if (!file.existsSync()) continue;
        final bytes = file.readAsBytesSync();
        builder
          ..add(utf8.encode('\n$id:${bytes.length}\n'))
          ..add(bytes);
      }
      return sha256.convert(builder.takeBytes()).toString();
    });
  }

  Future<bool> backupToWebDAV(
    DAVClient client,
    DAV dav, {
    BackupScope scope = BackupScope.all,
  }) async {
    final fingerprint = await _webDAVBackupFingerprint(dav);
    final data = await backupData(
      password: _ref.read(
        appSettingProvider.select((state) => state.backupPassword),
      ),
      scope: scope,
    );
    final res = await client.backup(Uint8List.fromList(data));
    if (res && scope == BackupScope.all) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setString(_autoBackupFingerprintKey, fingerprint);
    }
    return res;
  }

  void autoBackupDebounce() {
    if (_isAutoBackupSuppressed) return;
    if (_ref.read(appDAVSettingProvider)?.autoBackup != true) return;
    debouncer.call(FunctionTag.autoBackup, () {
      _isAutoBackupPending = true;
      unawaited(flushAutoBackup());
    }, duration: const Duration(seconds: 10));
  }

  Future<void> flushAutoBackup() async {
    if (!_isAutoBackupPending ||
        _isAutoBackupRunning ||
        _isAutoBackupSuppressed) {
      return;
    }
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (lifecycleState != null && lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final dav = _ref.read(appDAVSettingProvider);
    _isAutoBackupPending = false;
    if (dav == null || !dav.autoBackup) return;
    _isAutoBackupRunning = true;
    try {
      final fingerprint = await _webDAVBackupFingerprint(dav);
      final prefs = await preferences.sharedPreferencesCompleter.future;
      if (prefs?.getString(_autoBackupFingerprintKey) == fingerprint) {
        commonPrint.debug('Auto backup skipped, no changes', module: 'Backup');
        return;
      }
      final res = await backupToWebDAV(DAVClient(dav), dav);
      if (res) {
        globalState.showNotifier(appLocalizations.autoBackupSuccess);
      }
    } catch (e) {
      commonPrint.error(
        'Auto backup failed: ${e.formatErrorLog}',
        module: 'Backup',
      );
      globalState.showNotifier(
        appLocalizations.autoBackupFailed(e.formatError),
      );
    } finally {
      _isAutoBackupRunning = false;
    }
    if (_isAutoBackupPending) {
      unawaited(flushAutoBackup());
    }
  }
}
