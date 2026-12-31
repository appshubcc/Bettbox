part of '../controller.dart';

class _RecoveryApplyException implements Exception {
  const _RecoveryApplyException(this.error);

  final Object error;
}

extension AppControllerRecovery on AppController {
  Future<String?> _requestBackupPassword(bool wrong) async {
    if (wrong) {
      globalState.showNotifier(appLocalizations.backupPasswordWrong);
    }
    final loading = _ref.read(loadingProvider);
    if (loading) {
      _ref.read(loadingProvider.notifier).value = false;
    }
    final password = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.backupPassword,
        value: '',
        hintText: appLocalizations.backupPasswordRequired,
        obscureText: true,
        autofocus: true,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.password);
          }
          return null;
        },
      ),
    );
    if (loading) {
      _ref.read(loadingProvider.notifier).value = true;
    }
    return password;
  }

  Future<({bool decrypted})?> _processRecoveryArchive(
    Future<({Archive archive, bool encrypted})> Function(String? password)
    getArchive,
    BackupScope recoveryOption,
  ) async {
    final savedPassword = _ref.read(
      appSettingProvider.select((state) => state.backupPassword),
    );
    String? password = savedPassword.isEmpty ? null : savedPassword;
    var userInput = false;
    _isAutoBackupSuppressed = true;
    try {
      while (true) {
        try {
          final (:archive, :encrypted) = await getArchive(password);
          commonPrint.debug(
            'Archive has ${archive.files.length} files',
            module: 'Backup',
          );
          if (!await _recoveryFromArchive(archive, recoveryOption)) {
            return null;
          }
          if (userInput && password != null && savedPassword.isEmpty) {
            final value = password;
            _ref
                .read(appSettingProvider.notifier)
                .updateState((state) => state.copyWith(backupPassword: value));
          }
          return (decrypted: encrypted);
        } on BackupPasswordException catch (e) {
          final value = await _requestBackupPassword(e.wrong && userInput);
          if (value == null) return null;
          password = value;
          userInput = true;
        }
      }
    } on _RecoveryApplyException catch (e) {
      commonPrint.error(
        'Apply after restore failed: ${e.error}',
        module: 'Backup',
      );
      throw e.error;
    } catch (e) {
      commonPrint.error('Restore failed: $e', module: 'Backup');
      throw '${appLocalizations.backupFileInvalid}\n${e.formatError}';
    } finally {
      debouncer.cancel(FunctionTag.autoBackup);
      _isAutoBackupPending = false;
      _isAutoBackupSuppressed = false;
    }
  }

  /// Restore data from bytes
  Future<({bool decrypted})?> recoveryData(
    List<int> data,
    BackupScope recoveryOption,
  ) async {
    commonPrint.log(
      'Restoring backup of ${data.length} bytes',
      module: 'Backup',
    );
    return _processRecoveryArchive(
      (password) => Isolate.run(
        () => decodeBackupArchive(InputMemoryStream(data), password),
      ),
      recoveryOption,
    );
  }

  /// Restore data from file path
  Future<({bool decrypted})?> recoveryDataFromFile(
    String path,
    BackupScope recoveryOption,
  ) async {
    commonPrint.log('Restoring from $path', module: 'Backup');
    return _processRecoveryArchive(
      (password) => Isolate.run(() {
        try {
          final input = InputFileStream(path);
          try {
            final result = decodeBackupArchive(input, password);
            if (result.archive.files.isNotEmpty) {
              return result;
            }
          } finally {
            input.close();
          }
        } on BackupPasswordException {
          rethrow;
        } catch (e) {
          commonPrint.warn('Decode stream failed: $e', module: 'Backup');
        }

        final bytes = File(path).readAsBytesSync();
        return decodeBackupArchive(InputMemoryStream(bytes), password);
      }),
      recoveryOption,
    );
  }

  /// Unified recovery entry: check marker and dispatch to recovery logic
  Future<bool> _recoveryFromArchive(
    Archive archive,
    BackupScope recoveryOption,
  ) async {
    if (archive.files.isEmpty) {
      throw 'Backup file is empty or corrupted';
    }

    final homeDirPath = await appPath.homeDirPath;

    // Check for Bettbox marker
    final hasBettboxMarker = archive.files.any(
      (file) => file.name == '.bettbox_marker',
    );

    if (hasBettboxMarker) {
      // Bettbox backup
      return await _recoveryBettboxBackup(archive, recoveryOption, homeDirPath);
    } else {
      // Legacy backup
      return await _recoveryLegacyBackup(archive, recoveryOption, homeDirPath);
    }
  }

  /// Restore Bettbox
  Future<bool> _recoveryBettboxBackup(
    Archive archive,
    BackupScope recoveryOption,
    String homeDirPath,
  ) async {
    // Separate config and profile files
    final configs = archive.files
        .where(
          (item) =>
              item.name.endsWith('.json') && item.name != '.bettbox_marker',
        )
        .toList();
    final profileFiles = archive.files.where(
      (item) => !item.name.endsWith('.json') && item.name != '.bettbox_marker',
    );

    // Find config.json
    final configIndex = configs.indexWhere(
      (config) =>
          config.name == _configBackupName ||
          config.name == _profilesBackupName,
    );
    if (configIndex == -1) throw 'invalid backup file';

    // Parse config
    final configFile = configs[configIndex];
    final scope = configFile.name == _profilesBackupName
        ? BackupScope.onlyProfiles
        : recoveryOption;
    final configContent = configFile.content;
    if (configContent.isEmpty) {
      throw 'Config file is empty or corrupted';
    }
    final configJson =
        json.decode(utf8.decode(configContent)) as Map<String, Object?>;
    var tempConfig = Config.compatibleFromJson(configJson);
    if (tempConfig.dav != null) {
      tempConfig = tempConfig.copyWith(
        dav: tempConfig.dav!.copyWith(
          user: utils.decryptSecret(tempConfig.dav!.user),
          password: utils.decryptSecret(tempConfig.dav!.password),
        ),
      );
    }

    final recoveryStrategy = _ref.read(
      appSettingProvider.select((state) => state.recoveryStrategy),
    );
    ProfileRecovery? recovery;
    if (recoveryStrategy == RecoveryStrategy.compatible) {
      recovery = ProfileRecovery.compatible(
        tempConfig.profiles,
        _ref.read(profilesProvider),
      );
      tempConfig = tempConfig.copyWith(
        profiles: recovery.profiles,
        currentProfileId: recovery.targetId(tempConfig.currentProfileId),
      );
    }

    final profiles = await _restoreArchiveProfiles(
      tempConfig.profiles,
      profileFiles,
      homeDirPath,
      recovery: recovery,
    );
    if (profiles == null) return false;

    tempConfig = tempConfig.copyWith(
      profiles: profiles,
      scriptProps: await tempConfig.scriptProps.externalize(),
    );
    final managedProps = configJson['managedProps'] is Map
        ? await _restoreManagedProps(
            tempConfig.managedProps,
            configJson[_managedScriptBackupKey],
          )
        : null;

    _recovery(
      tempConfig,
      scope,
      recovery: recovery,
      fromDesktop: switch (configJson[_backupDesktopKey]) {
        final bool value => value,
        _ => null,
      },
    );
    if (managedProps != null) {
      _ref
          .read(managedSettingProvider.notifier)
          .value = recoveryStrategy == RecoveryStrategy.override
          ? managedProps
          : mergeCompatibleManagedProps(
              managedProps,
              _ref.read(managedSettingProvider),
            );
    }
    await savePreferences();
    await _applyRecoveredProfile();
    return true;
  }

  Future<void> _applyRecoveredProfile() async {
    if (!globalState.isStart) return;
    try {
      await applyProfile(silence: true);
    } catch (e) {
      throw _RecoveryApplyException(e);
    }
  }

  Future<ManagedProps> _restoreManagedProps(
    ManagedProps props,
    Object? script,
  ) async {
    if (script is String &&
        script.isNotEmpty &&
        ManagedScript.isCustom(props)) {
      return props.copyWith(syncedVersion: await ManagedScript.save(script));
    }
    await ManagedScript.restore();
    return props.copyWith(syncedVersion: null);
  }

  Future<bool> _confirmSkipProfiles(Iterable<String> failures) async {
    final loading = _ref.read(loadingProvider);
    if (loading) {
      _ref.read(loadingProvider.notifier).value = false;
    }
    final res = await globalState.showMessage(
      title: appLocalizations.recovery,
      message: TextSpan(
        text:
            '${appLocalizations.recoverySkipInvalidProfiles}\n\n${failures.join('\n\n')}',
      ),
    );
    if (loading) {
      _ref.read(loadingProvider.notifier).value = true;
    }
    return res == true;
  }

  Future<List<Profile>?> _restoreArchiveProfiles(
    List<Profile> profiles,
    Iterable<ArchiveFile> files,
    String homeDirPath, {
    ProfileRecovery? recovery,
  }) async {
    final fileMap = <String, ArchiveFile>{};
    final otherFiles = <ArchiveFile>[];
    for (final file in files) {
      final name = file.name.replaceAll('\\', '/');
      if (!name.contains('/providers/') &&
          (name.endsWith('.yaml') || name.endsWith('.yml'))) {
        fileMap[basenameWithoutExtension(name)] = file;
      } else if (recovery == null) {
        otherFiles.add(file);
      } else if (recovery.providerFile(file, name) case final entry?) {
        otherFiles.add(entry);
      }
    }
    final staging = await createRestoreStaging(homeDirPath);
    try {
      final staged = <String, String>{};
      final failures = <String, String>{};
      for (final profile in profiles) {
        for (final id in recovery?.sourceIds(profile.id) ?? [profile.id]) {
          final file = fileMap[id];
          if (file == null) continue;
          final path = join(staging.path, '${profile.id}.yaml');
          try {
            await profile.saveFile(
              file.content,
              validate: !profile.isLocalNodes,
              output: path,
            );
            staged[profile.id] = path;
          } catch (e) {
            commonPrint.warn(
              'Skip profile ${profile.id}: $e',
              module: 'Backup',
            );
            failures[profile.id] =
                '${profile.label ?? profile.id}\n${e.formatError}';
          }
          break;
        }
      }
      if (failures.isNotEmpty && !await _confirmSkipProfiles(failures.values)) {
        return null;
      }
      final override =
          _ref.read(appSettingProvider).recoveryStrategy ==
          RecoveryStrategy.override;
      if (override) {
        await _cleanProfilesDirForOverride();
      }
      await restoreBackupFiles(otherFiles, homeDirPath, overwrite: override);
      for (final MapEntry(:key, :value) in staged.entries) {
        await File(value).copy(await appPath.getProfilePath(key));
      }
      return [
        for (final profile in profiles)
          if (!failures.containsKey(profile.id)) profile,
      ];
    } finally {
      try {
        await staging.delete(recursive: true);
      } catch (_) {}
    }
  }

  Future<void> _cleanProfilesDirForOverride() async {
    try {
      final profilesDirPath = await appPath.profilesPath;
      final dir = Directory(profilesDirPath);
      if (await dir.exists()) {
        await for (final entity in dir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (e) {
            commonPrint.warn(
              'Delete profile file failed: $e',
              module: 'Backup',
            );
          }
        }
      }
    } catch (e) {
      commonPrint.warn('Clean profiles dir failed: $e', module: 'Backup');
    }
  }

  /// Restore legacy
  Future<bool> _recoveryLegacyBackup(
    Archive archive,
    BackupScope recoveryOption,
    String homeDirPath,
  ) async {
    // Separate config and profile files
    final configs = archive.files
        .where((item) => item.name.endsWith('.json'))
        .toList();
    final profileFiles = archive.files
        .where(
          (item) =>
              !item.name.endsWith('.json') && !item.name.endsWith('.sqlite'),
        )
        .toList();

    // Find config.json
    final configIndex = configs.indexWhere(
      (config) => config.name == 'config.json',
    );
    if (configIndex == -1) throw 'invalid backup file';

    // Parse backup config
    final configFile = configs[configIndex];
    final configContent = configFile.content;
    if (configContent.isEmpty) {
      throw 'Config file is empty or corrupted';
    }
    final backupConfig = Config.compatibleFromJson(
      json.decode(utf8.decode(configContent)) as Map<String, Object?>,
    );

    final recoveryStrategy = _ref.read(
      appSettingProvider.select((state) => state.recoveryStrategy),
    );

    List<Profile> profiles = [];

    if (backupConfig.profiles.isNotEmpty) {
      profiles = backupConfig.profiles;
    } else {
      for (final profileFile in profileFiles) {
        final fileName = profileFile.name.split('/').last;
        if (fileName.endsWith('.yaml') || fileName.endsWith('.yml')) {
          final id = fileName.replaceAll(RegExp(r'\.(yaml|yml)$'), '');
          final label = await _extractLabelFromYaml(profileFile) ?? id;

          profiles.add(
            Profile(
              id: id,
              label: label,
              autoUpdateDuration: defaultUpdateDuration,
              url: '',
            ),
          );
        }
      }
    }

    final recovery = recoveryStrategy == RecoveryStrategy.compatible
        ? ProfileRecovery.compatible(profiles, _ref.read(profilesProvider))
        : null;
    final restored = await _restoreArchiveProfiles(
      recovery?.profiles ?? profiles,
      profileFiles,
      homeDirPath,
      recovery: recovery,
    );
    if (restored == null) return false;
    profiles = restored;

    Config limitedConfig = globalState.config.copyWith(profiles: profiles);

    if (system.isAndroid) {
      final vpnProps = backupConfig.vpnProps;
      AccessControl? accessControl;

      try {
        accessControl = vpnProps.accessControl;
      } catch (_) {
        try {
          final configJson = json.decode(
            utf8.decode(configFile.content),
          ) as Map<String, dynamic>;
          final vpnPropsJson = configJson['vpnProps'];
          if (vpnPropsJson != null && vpnPropsJson is Map) {
            final accessControlPropsJson = vpnPropsJson['accessControlProps'];
            if (accessControlPropsJson != null &&
                accessControlPropsJson is Map) {
              accessControl = AccessControl.fromJson(
                Map<String, dynamic>.from(accessControlPropsJson),
              );
            }
          }
        } catch (_) {}
      }

      if (accessControl != null) {
        limitedConfig = limitedConfig.copyWith.vpnProps(
          accessControl: accessControl,
        );
      }
    }

    _recoveryLimited(limitedConfig, recoveryOption);
    await savePreferences();
    await _applyRecoveredProfile();

    _showRecoveryResultMessage(profiles);
    return true;
  }

  /// Extract label
  Future<String?> _extractLabelFromYaml(ArchiveFile profileFile) async {
    try {
      final yamlContent = utf8.decode(profileFile.content);

      // Try to extract from comments
      final lines = yamlContent.split('\n');
      for (final line in lines) {
        if (line.trim().startsWith('#')) {
          final comment = line.trim().substring(1).trim();
          if (comment.isNotEmpty &&
              comment.length < 50 &&
              !comment.startsWith('!')) {
            return comment;
          }
        }
      }

      // Try to extract from first proxy name
      final yamlMap = loadYaml(yamlContent);
      if (yamlMap is Map && yamlMap['proxies'] is List) {
        final proxies = yamlMap['proxies'] as List;
        if (proxies.isNotEmpty && proxies[0] is Map) {
          final firstProxy = proxies[0] as Map;
          final name = firstProxy['name'];
          if (name != null && name.toString().isNotEmpty) {
            return 'Sub - $name';
          }
        }
      }
    } catch (e) {
      commonPrint.warn('Read profile label failed: $e', module: 'Profile');
    }
    return null;
  }

  /// Show results
  void _showRecoveryResultMessage(List<Profile> profiles) {
    if (profiles.isEmpty) return;

    final hasEmptyUrl = profiles.any((p) => p.url.isEmpty);

    final restored = appLocalizations.recoveredProfiles(profiles.length);
    final message = hasEmptyUrl
        ? '$restored\n\n${appLocalizations.recoveredProfilesNoUrl}'
        : restored;

    globalState.showMessage(
      title: appLocalizations.recoverySuccess,
      message: TextSpan(text: message),
      cancelable: false,
    );
  }

  void _restoreProfiles(List<Profile> profiles) {
    final recoveryStrategy = _ref.read(
      appSettingProvider.select((state) => state.recoveryStrategy),
    );
    if (recoveryStrategy == RecoveryStrategy.override) {
      _ref.read(profilesProvider.notifier).value = profiles;
    } else {
      for (final profile in profiles) {
        _ref.read(profilesProvider.notifier).setProfile(profile);
      }
    }
  }

  void _ensureCurrentProfile(List<Profile> profiles) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null && profiles.isNotEmpty) {
      _ref.read(currentProfileIdProvider.notifier).value = profiles.first.id;
    }
  }

  /// Partial restore
  void _recoveryLimited(Config config, BackupScope recoveryOption) {
    final profiles = config.profiles;

    // Restore subscriptions
    _restoreProfiles(profiles);

    // Android: restore app list
    if (system.isAndroid) {
      _ref
          .read(vpnSettingProvider.notifier)
          .updateState(
            (state) =>
                state.copyWith(accessControl: config.vpnProps.accessControl),
          );
    }

    // Ensure current profile exists
    _ensureCurrentProfile(profiles);
    _repairBundleScripts();
  }

  /// Full restore
  void _recovery(
    Config config,
    BackupScope recoveryOption, {
    ProfileRecovery? recovery,
    bool? fromDesktop,
  }) {
    final profiles = config.profiles;
    final override =
        _ref.read(appSettingProvider).recoveryStrategy ==
        RecoveryStrategy.override;

    _restoreProfiles(profiles);
    if (config.currentProfileId case final id?) {
      _ref.read(currentProfileIdProvider.notifier).value = id;
    }
    _restoreScripts(config.scriptProps, override);
    _restoreNodes(config.nodes, recovery, override);

    if (recoveryOption == BackupScope.all) {
      _restoreSettings(config, fromDesktop);
    }

    _ensureCurrentProfile(profiles);
    _repairBundleScripts();
  }

  void _restoreScripts(ScriptProps scriptProps, bool override) {
    final scriptIds = scriptProps.scripts.map((e) => e.id).toSet();
    final localScripts = _ref
        .read(scriptStateProvider)
        .scripts
        .where((script) => !scriptIds.contains(script.id));
    if (override) {
      for (final script in localScripts) {
        unawaited(script.deleteContent());
      }
      _ref.read(scriptStateProvider.notifier).value = scriptProps;
    } else {
      _ref.read(scriptStateProvider.notifier).value = scriptProps.copyWith(
        scripts: [...scriptProps.scripts, ...localScripts],
      );
    }
  }

  void _restoreNodes(
    List<ProxyNode> nodes,
    ProfileRecovery? recovery,
    bool override,
  ) {
    final restored = [
      for (final node in nodes)
        recovery == null
            ? node
            : node.copyWith(
                bindings: {
                  for (final entry in node.bindings.entries)
                    recovery.targetId(entry.key) ?? entry.key: entry.value,
                },
              ),
    ];
    if (override) {
      _ref.read(nodesProvider.notifier).value = restored;
      return;
    }
    final ids = {for (final node in restored) node.id};
    final names = {for (final node in restored) node.name};
    _ref.read(nodesProvider.notifier).value = [
      ...restored,
      for (final node in _ref.read(nodesProvider))
        if (!ids.contains(node.id) && !names.contains(node.name)) node,
    ];
  }

  void _restoreSettings(Config config, bool? fromDesktop) {
    final sameOrigin = fromDesktop == system.isDesktop;
    final foreign = fromDesktop != null && !sameOrigin;
    final localAppSetting = _ref.read(appSettingProvider);
    final localVpnProps = _ref.read(vpnSettingProvider);
    final localNetworkProps = _ref.read(networkSettingProvider);

    var appSetting = config.appSetting.copyWith(
      backupPassword: localAppSetting.backupPassword,
      recoveryStrategy: localAppSetting.recoveryStrategy,
    );
    var vpnProps = config.vpnProps;
    var networkProps = sameOrigin
        ? config.networkProps
        : config.networkProps.copyWith(
            bypassPrivateRouteAddress:
                localNetworkProps.bypassPrivateRouteAddress,
          );

    if (system.isDesktop) {
      vpnProps = vpnProps.copyWith(enable: localVpnProps.enable);
      if (foreign) {
        appSetting = appSetting.copyWith(
          silentLaunch: localAppSetting.silentLaunch,
          minimizeOnExit: localAppSetting.minimizeOnExit,
          closeConnections: localAppSetting.closeConnections,
          keepDockIcon: localAppSetting.keepDockIcon,
          enableHighPriority: localAppSetting.enableHighPriority,
          sidebarCollapsed: localAppSetting.sidebarCollapsed,
          sidebarFlyout: localAppSetting.sidebarFlyout,
          sidebarFlyoutOutsideTools: localAppSetting.sidebarFlyoutOutsideTools,
          sidebarFlyoutDelay: localAppSetting.sidebarFlyoutDelay,
          sidebarFlyoutEntries: localAppSetting.sidebarFlyoutEntries,
          desktopDashboardWidgets: localAppSetting.desktopDashboardWidgets,
          desktopDashboardSizes: localAppSetting.desktopDashboardSizes,
        );
        vpnProps = vpnProps.copyWith(
          networkFix: localVpnProps.networkFix,
          trayEnhancement: localVpnProps.trayEnhancement,
          trayLeftClickBehavior: localVpnProps.trayLeftClickBehavior,
          trayRightClickBehavior: localVpnProps.trayRightClickBehavior,
          enableTraySpeed: localVpnProps.enableTraySpeed,
          alwaysShowTitleBar: localVpnProps.alwaysShowTitleBar,
        );
        networkProps = networkProps.copyWith(
          systemProxy: localNetworkProps.systemProxy,
          profileSwitchMode: localNetworkProps.profileSwitchMode,
        );
      }
      _ref.read(patchClashConfigProvider.notifier).value = config
          .patchClashConfig
          .copyWith
          .tun(enable: _ref.read(patchClashConfigProvider).tun.enable);
      if (!foreign) {
        _ref.read(windowSettingProvider.notifier).value = config.windowProps;
        _ref.read(hotKeyActionsProvider.notifier).value = config.hotKeyActions;
      }
    } else {
      final accessControl = vpnProps.accessControl;
      final hasBackupAccessControl =
          accessControl.enable ||
          accessControl.acceptList.isNotEmpty ||
          accessControl.rejectList.isNotEmpty;
      if (!hasBackupAccessControl) {
        vpnProps = vpnProps.copyWith(
          accessControl: localVpnProps.accessControl,
        );
      }
      if (foreign) {
        appSetting = appSetting.copyWith(
          hidden: localAppSetting.hidden,
          enableNavBarHapticFeedback:
              localAppSetting.enableNavBarHapticFeedback,
          mobileDashboardWidgets: localAppSetting.mobileDashboardWidgets,
          mobileDashboardSizes: localAppSetting.mobileDashboardSizes,
        );
        vpnProps = vpnProps.copyWith(
          enable: localVpnProps.enable,
          systemProxy: localVpnProps.systemProxy,
          allowBypass: localVpnProps.allowBypass,
          dozeSuspend: localVpnProps.dozeSuspend,
          quickResponse: localVpnProps.quickResponse,
          storeFix: localVpnProps.storeFix,
          highPriorityNotification: localVpnProps.highPriorityNotification,
          networkSpeedNotification: localVpnProps.networkSpeedNotification,
        );
      }
      _ref.read(patchClashConfigProvider.notifier).value =
          config.patchClashConfig;
    }

    _ref.read(appSettingProvider.notifier).value = appSetting.copyWith(
      dashboardWidgets: system.isAndroid
          ? appSetting.mobileDashboardWidgets
          : appSetting.desktopDashboardWidgets,
    );
    _ref.read(vpnSettingProvider.notifier).value = vpnProps;
    _ref.read(networkSettingProvider.notifier).value = networkProps;
    if (config.dav case final dav?) {
      _ref.read(appDAVSettingProvider.notifier).value = dav;
    }
    _ref.read(themeSettingProvider.notifier).value = config.themeProps.copyWith(
      wallpaper: _ref.read(themeSettingProvider).wallpaper,
    );
    _ref.read(proxiesStyleSettingProvider.notifier).value = config.proxiesStyle;
    _ref.read(trafficStatsSettingProvider.notifier).value =
        config.trafficStatsProps;
    _ref.read(overrideDnsProvider.notifier).value = config.overrideDns;
    _ref.read(nodeDnsProvider.notifier).value = config.nodeDns;
    _ref.read(overrideNtpProvider.notifier).value = config.overrideNtp;
    _ref.read(overrideSnifferProvider.notifier).value = config.overrideSniffer;
    _ref.read(overrideTunnelProvider.notifier).value = config.overrideTunnel;
    _ref.read(overrideExperimentalProvider.notifier).value =
        config.overrideExperimental;
    _ref.read(nodeExcludeFilterProvider.notifier).value =
        config.nodeExcludeFilter;
    _ref.read(healthCheckTimeoutProvider.notifier).value =
        config.healthCheckTimeout;
    _ref.read(testIntervalProvider.notifier).value = config.testInterval;
    _ref.read(testToleranceProvider.notifier).value = config.testTolerance;
  }
}
