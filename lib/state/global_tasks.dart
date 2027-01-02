part of '../state.dart';

extension GlobalStateTasks on GlobalState {
  Future<void> startUpdateTasks([UpdateTasks? tasks]) async {
    if (tasks != null) {
      this.tasks = tasks;
    }
    if (backgroundMode.value && !_keepBackgroundTrafficUpdates) {
      stopUpdateTasks();
      return;
    }
    final token = ++_taskLoopToken;
    timer?.cancel();
    timer = null;
    if (_isExecutingTasks) {
      _needsTaskRestart = true;
      return;
    }
    await _runUpdateLoop(token);
  }

  Future<void> _runUpdateLoop(int token) async {
    if (token != _taskLoopToken) return;
    _isExecutingTasks = true;
    try {
      await executorUpdateTask();
    } finally {
      _isExecutingTasks = false;
    }
    if (_needsTaskRestart) {
      _needsTaskRestart = false;
      await _runUpdateLoop(_taskLoopToken);
      return;
    }
    if (token != _taskLoopToken) return;
    timer = Timer(const Duration(seconds: 1), () {
      unawaited(_runUpdateLoop(token));
    });
  }

  Future<void> executorUpdateTask() async {
    for (final task in tasks) {
      try {
        await task();
      } catch (e) {
        commonPrint.warn('Background task failed: $e');
      }
    }
    timer = null;
  }

  void stopUpdateTasks() {
    _taskLoopToken++;
    _needsTaskRestart = false;
    timer?.cancel();
    timer = null;
  }

  Future<void> handleBackground() async {
    if (system.isDesktop) {
      final isMinimized = await window?.isMinimized ?? false;
      final isVisible = await window?.isVisible ?? true;
      if (!isMinimized && isVisible) {
        return;
      }
      animationEnabled.value = false;
    }
    if (!backgroundMode.value) {
      backgroundMode.value = true;
      windows?.setBackgroundMemoryPriority(true);
      _scheduleBackgroundCleanup();
    }
    render?.pause();

    if (!_keepBackgroundTrafficUpdates) {
      stopUpdateTasks();
    }

    dashboardRefreshManager.stop();
  }

  bool get _keepBackgroundTrafficUpdates {
    final vpnProps = appController.ref.read(vpnSettingProvider);
    return system.isMacOS && vpnProps.enableTraySpeed;
  }

  Future<void> handleScreenStateChanged(bool isOn) async {
    isScreenOn = isOn;
    if (!backgroundMode.value) return;
    if (!_keepBackgroundTrafficUpdates) {
      stopUpdateTasks();
      return;
    }
    if (!isStart) return;
    await startUpdateTasks([
      appController.updateRunTime,
      appController.updateTraffic,
    ]);
  }

  void handleForeground() {
    isScreenOn = true;
    if (system.isDesktop) {
      animationEnabled.value = true;
    }
    if (!backgroundMode.value) {
      return;
    }
    backgroundMode.value = false;
    final blockedPort = _pendingBlockedPort;
    _pendingBlockedPort = null;
    if (blockedPort != null) showPortInUse(blockedPort);
    final tunError = _pendingTunError;
    _pendingTunError = null;
    if (tunError != null && !appState.realTunEnable) {
      showNotifier(appLocalizations.tunStartFailed(tunError));
    }
    windows?.setBackgroundMemoryPriority(false);
    _backgroundCoreGcTimer?.cancel();
    _backgroundCoreGcTimer = null;
    _backgroundCleanupTimer?.cancel();
    _backgroundCleanupTimer = null;
    syncVpnState();
  }

  Future<void> syncVpnState() async {
    if (!system.isAndroid) return;
    try {
      final actuallyRunning = await service?.getStatus() ?? false;
      if (!actuallyRunning || isStart) return;
      await updateStartTime();
      if (!isStart) return;
      appController.ref.read(runTimeProvider.notifier).value = 0;
      await startUpdateTasks([
        appController.updateRunTime,
        appController.updateTraffic,
      ]);
    } catch (e) {
      commonPrint.warn('Sync VPN state failed: $e');
    }
  }

  Future<void> resumeForegroundUpdates() async {
    dashboardRefreshManager.start();
    if (!isStart) {
      return;
    }

    await appController.updateRunTime();
    await appController.updateTraffic();
    await startUpdateTasks([
      appController.updateRunTime,
      appController.updateTraffic,
    ]);
  }

  void _scheduleBackgroundCleanup() {
    _backgroundCoreGcTimer?.cancel();
    _backgroundCoreGcTimer = Timer(const Duration(seconds: 30), () {
      _backgroundCoreGcTimer = null;
      if (!backgroundMode.value) {
        return;
      }
      unawaited(_checkAndRunBackgroundCoreGc());
    });

    _backgroundCleanupTimer?.cancel();
    _backgroundCleanupTimer = Timer(const Duration(seconds: 180), () {
      _backgroundCleanupTimer = null;
      if (!backgroundMode.value) {
        return;
      }
      cleanupBackgroundResources();
    });
  }

  Future<void> _checkAndRunBackgroundCoreGc() async {
    if (!backgroundMode.value || !isInit) {
      return;
    }
    try {
      await clashCore.requestGc(
        forceFreeOSMemory: true,
        purge: !system.isWindows,
      );
    } catch (e) {
      commonPrint.debug('Background requestGc ignored: $e');
    }
  }

  void cleanupBackgroundResources() async {
    if (!backgroundMode.value) return;

    final ref = appController.ref;
    if (system.isAndroid && !ref.read(packagesProvider.exists)) {
      ref.read(packagesProvider.notifier).value = const [];
    }

    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clearLiveImages();

    await Future.delayed(const Duration(milliseconds: 250));
    if (!backgroundMode.value) return;
    WidgetsBinding.instance.handleMemoryPressure();
    if (system.isAndroid) await app.notifyLowMemory();

    await Future.delayed(const Duration(seconds: 3));
    if (!backgroundMode.value) return;
    android?.purgeMemory();
    system.purgeMemory();
    windows?.emptyWorkingSet();
    await system.releaseCodePages();
  }

  void setBlockedMixedPort(int? port) {
    appController.ref.read(blockedMixedPortProvider.notifier).value = port;
    _pendingBlockedPort = null;
    if (port == null) return;
    if (backgroundMode.value) {
      _pendingBlockedPort = port;
    } else {
      showPortInUse(port);
    }
  }

  void handleTunFailed(String reason) {
    appController.ref.read(realTunEnableProvider.notifier).value = false;
    if (backgroundMode.value) {
      _pendingTunError = reason;
    } else {
      showNotifier(appLocalizations.tunStartFailed(reason));
    }
    appController.stopIfUnreachable();
  }

  Future<void> handleStart([
    UpdateTasks? tasks,
    bool includeVpnService = true,
  ]) async {
    final started = await clashCore.startListener();
    setBlockedMixedPort(started ? null : config.patchClashConfig.mixedPort);
    final expectsTun =
        config.patchClashConfig.tun.enable &&
        (system.isWindows || appState.realTunEnable);
    if (!started && system.isDesktop && !expectsTun) {
      await handleStop(includeVpnService);
      appController.ref.read(runTimeProvider.notifier).value = null;
      return;
    }
    startTime ??= DateTime.now();
    if (includeVpnService) {
      await service?.startVpn();
    }
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs?.setBool('is_vpn_running', true);

    if (system.isAndroid) {
      await service?.setHighPriorityNotification(
        config.vpnProps.highPriorityNotification,
      );
    }
    await startUpdateTasks(tasks);
  }

  Future<void> updateStartTime() async {
    startTime = await clashLib?.getRunTime();
  }

  void updateWakelockState(bool enabled) {
    if (_appController != null) {
      final container = _appController!.context;
      if (container.mounted) {
        final providerContainer = flutter_riverpod.ProviderScope.containerOf(
          container,
          listen: false,
        );
        providerContainer
                .read(providers_state.wakelockStateProvider.notifier)
                .value =
            enabled;
      }
    }
  }

  Future<void> handleStop([bool includeVpnService = true]) async {
    startTime = null;
    await clashCore.stopListener();
    if (!includeVpnService) {
      stopUpdateTasks();
      return;
    }
    await service?.stopVpn();
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs?.setBool('is_vpn_running', false);
    if (system.isDesktop) {
      await prefs?.setBool('is_tun_running', false);
    }
    stopUpdateTasks();
  }
}
