part of '../controller.dart';

extension AppControllerStartup on AppController {
  Future<void> handleBackOrExit() async {
    if (_ref.read(backBlockProvider)) {
      return;
    }
    if (system.isDesktop) {
      await savePreferences();
    }
    await system.back();
  }

  void backBlock() {
    _ref.read(backBlockProvider.notifier).value = true;
  }

  void unBackBlock() {
    _ref.read(backBlockProvider.notifier).value = false;
  }

  Future<void> setProcessPriority(bool enable) async {
    if (!system.isWindows) return;

    try {
      await system.setProcessPriority(
        '${AppIdentity.mainExecutableName}.exe',
        enable,
      );
      if (kDebugMode || appPath.isPortable) return;
      await helperClient.setProcessPriority(
        '${AppIdentity.coreExecutableName}.exe',
        enable,
      );
    } catch (e) {
      commonPrint.warn('Set process priority failed: $e', module: 'System');
      rethrow;
    }
  }

  Future<void> handleExit() async {
    if (_exitLock != null) {
      return _exitLock!.future;
    }

    final exitLock = Completer<void>();
    _exitLock = exitLock;
    globalState.isExiting = true;
    if (system.isDesktop) {
      Timer(const Duration(seconds: 10), () => exit(0));
    }

    try {
      if (system.isAndroid) {
        final isSmartStopped =
            await vpn_service.service?.isSmartStopped().catchError(
              (_) => false,
            ) ??
            false;
        final isRunning =
            isSmartStopped ||
            globalState.isStart ||
            _ref.read(runTimeProvider.notifier).isStart;
        if (isRunning) {
          try {
            await updateStatus(false).timeout(const Duration(seconds: 3));
          } catch (e) {
            commonPrint.warn('Stop before exit failed: $e');
            await vpn_service.service?.stopVpn();
          }
        }
      }
      if (system.isDesktop) {
        try {
          await trayManager.destroy();
        } catch (e) {
          commonPrint.warn('Destroy tray failed: $e', module: 'System');
        }
      }
      stopWakelockAutoRecovery();
      await globalState.handleBackground();
      if (system.isDesktop) {
        final prefs = await preferences.sharedPreferencesCompleter.future;
        await prefs?.setBool('is_tun_running', false);
      }
      await savePreferences();
      if (proxy != null) {
        await proxy!.stopProxy();
      }
      await clashCore.shutdown();
      if (clashService != null) {
        await clashService!.destroy();
      }
    } catch (e) {
      commonPrint.warn('Exit cleanup failed: $e');
    } finally {
      try {
        await system.updateDns(true);
      } catch (e) {
        commonPrint.warn('Restore system DNS failed: $e', module: 'System');
      }
      if (!exitLock.isCompleted) {
        exitLock.complete();
      }
      await system.exit();
    }
  }

  Future<void> handleClear() async {
    await preferences.clearPreferences();
    await cleanWallpapers();
    commonPrint.log('Preferences cleared');
    globalState.config = Config(
      themeProps: defaultThemeProps,
      networkProps: defaultNetworkProps,
    );
    await system.restartApp();
  }

  Future<void> _handlePreference() async {
    if (await preferences.isInit) {
      return;
    }
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      if (await file.exists()) {
        await file.delete();
      }
      final configFile = File(await appPath.appConfigPath);
      if (await configFile.exists()) {
        await configFile.delete();
      }
    }
    await handleExit();
  }

  Future<void> init() async {
    FlutterError.onError = (details) {
      if (kDebugMode) {
        FlutterError.dumpErrorToConsole(details);
        return;
      }
      commonPrint.error(details.exceptionAsString(), module: 'UI');
    };

    await _handlePreference();
    if (globalState.isExiting) return;
    if (!await _handleDisclaimer()) return;

    try {
      vpn_service.service?.addNativeEventCallback((method, arguments) async {
        if (method == 'log') {
          final data = arguments as Map? ?? const {};
          final message = '${data['message'] ?? ''}';
          if (data['level'] == 'error') {
            commonPrint.error(message, module: 'VPN');
          } else {
            commonPrint.warn(message, module: 'VPN');
          }
        } else if (method == 'vpnStartFailed') {
          globalState.showNotifier(appLocalizations.vpnStartFailed);
          await updateStatus(false);
        } else if (method == 'runStateChanged') {
          final state = arguments as String?;
          if (state == 'STOP' && globalState.isStart) {
            await updateStatus(false);
          } else if (state == 'START' && !globalState.isStart) {
            await globalState.syncVpnState();
          }
        } else if (method == 'screenStateChanged') {
          await globalState.handleScreenStateChanged(
            arguments as bool? ?? true,
          );
        }
      });

      if (system.isAndroid) {
        unawaited(app.isIgnoringBatteryOptimizations().catchError((_) => false));
        unawaited(vpn_service.service?.requestNotificationsPermission());
      }

      try {
        final wakelockEnabled = await WakelockPlus.enabled;
        _ref.read(wakelockStateProvider.notifier).value = wakelockEnabled;

        if (wakelockEnabled) {
          startWakelockAutoRecovery();
        }
      } catch (e) {
        commonPrint.warn('Check wake lock failed: $e');
      }

      try {
        await updateTray(true);
      } catch (e) {
        commonPrint.warn('Init tray failed: $e');
      }

      if (system.isDesktop) {
        unawaited(updateLocalNetwork(silent: true));
      }
      try {
        await _initCore();
      } catch (e) {
        commonPrint.warn('Init core failed: $e');
      }
      try {
        await _initStatus();
      } catch (e) {
        commonPrint.warn('Init status failed, applying profile: $e');
        try {
          await applyProfile(silence: true);
        } catch (_) {}
      }

      try {
        await updateGroups();
      } catch (e) {
        commonPrint.warn('Init groups failed: $e');
      }
      unawaited(checkManagedScriptVersionUpgrade());
      syncScriptBundles();

      unawaited(
        autoLaunch?.updateStatus(_ref.read(appSettingProvider).autoLaunch),
      );
      Future.delayed(const Duration(seconds: 5), () {
        autoUpdateProfiles();
      });
      unawaited(autoCheckUpdate());

      final isWindowVisible = await window?.isVisible ?? false;
      if (isWindowVisible) {
        unawaited(window?.show());
      } else {
        if (!_ref.read(appSettingProvider).silentLaunch) {
          unawaited(window?.show());
        } else {
          unawaited(window?.hide());
        }
      }
      try {
        await syncDesktopRuntimeState(preferCurrentState: true);
      } catch (e) {
        commonPrint.warn('Sync desktop runtime state failed: $e');
      }
      try {
        await updateTray(true, false, true);
      } catch (e) {
        commonPrint.warn('Refresh tray failed: $e');
      }

      if (system.isWindows) {
        unawaited(
          setProcessPriority(
            _ref.read(appSettingProvider).enableHighPriority,
          ).catchError((e) {
            commonPrint.warn(
              'Set process priority failed: $e',
              module: 'System',
            );
          }),
        );
      }
    } finally {
      if (!globalState.isExiting) {
        _ref.read(initProvider.notifier).value = true;
      }
    }
  }

  Future<bool?> _takeRestartAutoStart() async {
    if (!system.isAndroid) return null;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final record = prefs?.getStringList(restartAutoStartKey);
    if (record == null) return null;
    await prefs?.remove(restartAutoStartKey);
    final time = int.tryParse(record.elementAtOrNull(1) ?? '');
    if (record.length != 2 || time == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - time;
    if (age < 0 || age > const Duration(minutes: 1).inMilliseconds) return null;
    return record.first == '1';
  }

  Future<void> restartAndroidApp() async {
    final isSmartStopped = await vpn_service.service?.isSmartStopped() ?? false;
    final wasRunning =
        isSmartStopped ||
        globalState.isStart ||
        _ref.read(runTimeProvider.notifier).isStart;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs?.setStringList(restartAutoStartKey, [
      wasRunning ? '1' : '0',
      '${DateTime.now().millisecondsSinceEpoch}',
    ]);
    if (wasRunning) {
      try {
        await updateStatus(false).timeout(const Duration(seconds: 3));
      } catch (e) {
        commonPrint.warn('Stop before restart failed: $e');
        await vpn_service.service?.stopVpn();
      }
    }
    await savePreferences();
    final result = await Restart.restartApp(forceKill: true);
    if (result.success) return;
    await prefs?.remove(restartAutoStartKey);
    if (wasRunning) await updateStatus(true);
  }

  Future<void> _initStatus() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final restartAutoStart = await _takeRestartAutoStart();

    if (system.isAndroid) {
      await globalState.updateStartTime();
      if (globalState.isStart && _ref.read(runTimeProvider) == null) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
    } else if (system.isDesktop) {
      await syncDesktopRuntimeState();
    }

    final needRecovery = await _detectAbnormalExit();

    if (needRecovery) {
      commonPrint.warn('Abnormal exit detected');
      if (system.isAndroid) {
        await prefs?.setBool('is_vpn_running', false);
      }
    }
    if (!globalState.isStart) {
      await system.updateDns(true);
    }
    if (system.isAndroid && globalState.isStart) {
      await _coreLifecycleLock.synchronized(() async {
        await globalState.handleStart([updateRunTime, updateTraffic]);
      });
      _scheduleCheckIpRefresh();
      _backgroundLoad();
      return;
    }
    final hasProfile = _ref.read(currentProfileProvider) != null;
    final isSmartStopped =
        system.isAndroid &&
        (await vpn_service.service?.isSmartStopped() ?? false);
    final autoStart =
        restartAutoStart == true || _ref.read(appSettingProvider).autoRun;
    final shouldStart =
        hasProfile && !isSmartStopped && (globalState.isStart || autoStart);

    if (shouldStart) {
      if (await _shouldDelayAutoStart()) {
        _autoStartPending = true;
        await applyProfile();
        unawaited(_autoStartWhenConnected());
        return;
      }
      await _autoStart();
    } else {
      await applyProfile();
      addCheckIpNumDebounce();
    }
  }

  Future<bool> _shouldSmartAutoStopDesktop() async {
    if (!system.isDesktop || globalState.isStart) return false;
    final vpnProps = _ref.read(vpnSettingProvider);
    if (!vpnProps.smartAutoStop || vpnProps.smartAutoStopNetworks.isEmpty) {
      return false;
    }
    try {
      final ips = await utils.getInterfaceIPv4Addresses();
      final gateways = await utils.getLocalGateways();
      if (ips.isEmpty && gateways.isEmpty) return false;
      final matched = NetworkMatcher.shouldStop(
        ips: ips,
        gateways: gateways,
        rules: vpnProps.smartAutoStopNetworks,
      );
      commonPrint.debug(
        'Startup IP ${ips.join(',')} gateway ${gateways.join(',')} match $matched',
        module: 'AutoStop',
      );
      return matched;
    } catch (e) {
      commonPrint.warn('Startup network check failed: $e', module: 'AutoStop');
      return false;
    }
  }

  Future<void> _autoStart() async {
    if (await _shouldSmartAutoStopDesktop()) {
      _ref.read(isSmartStoppedProvider.notifier).set(true);
      commonPrint.log(
        'Network matched, skipping auto start',
        module: 'AutoStop',
      );
      await applyProfile();
      addCheckIpNumDebounce();
      return;
    }
    try {
      await updateStatus(true);
    } catch (e) {
      commonPrint.error('Auto start failed: $e');
      await applyProfile();
      addCheckIpNumDebounce();
    }
  }

  Future<bool> _shouldDelayAutoStart() async {
    if (!system.isDesktop || globalState.isStart) return false;
    final (autoLaunch, autoRun) = _ref.read(
      appSettingProvider.select((state) => (state.autoLaunch, state.autoRun)),
    );
    if (!autoLaunch || !autoRun) return false;
    return !await _hasNetwork();
  }

  Future<void> _autoStartWhenConnected() async {
    commonPrint.log('Auto start delayed, waiting for network');
    final stopwatch = Stopwatch()..start();
    while (_autoStartPending &&
        !globalState.isExiting &&
        stopwatch.elapsed < const Duration(seconds: 10)) {
      await Future.delayed(const Duration(seconds: 1));
      if (await _hasNetwork()) break;
    }
    if (!_autoStartPending || globalState.isExiting) return;
    await _autoStart();
  }

  Future<bool> _hasNetwork() async {
    try {
      final results = await Connectivity().checkConnectivity().timeout(
        const Duration(seconds: 2),
      );
      return results.any((result) => result != ConnectivityResult.none);
    } catch (e) {
      commonPrint.warn('Check network failed: $e');
      return true;
    }
  }

  Future<void> syncDesktopRuntimeState({
    bool preferCurrentState = false,
  }) async {
    if (!system.isDesktop) return;
    if (!preferCurrentState || !globalState.isStart) {
      await globalState.updateStartTime();
    }

    if (globalState.isStart) {
      if (_ref.read(runTimeProvider) == null) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      await globalState.startUpdateTasks([updateTraffic]);
      return;
    }

    if (_ref.read(runTimeProvider) != null) {
      _ref.read(runTimeProvider.notifier).value = null;
    }
    globalState.stopUpdateTasks();
  }

  Future<bool> _detectAbnormalExit() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;

    if (system.isAndroid) {
      final isVpnRunningFlag = prefs?.getBool('is_vpn_running') ?? false;
      return !globalState.isStart && isVpnRunningFlag;
    }

    if (system.isDesktop) {
      final wasTunRunning = prefs?.getBool('is_tun_running') ?? false;
      return !globalState.isStart && wasTunRunning;
    }

    return false;
  }
}
