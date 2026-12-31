import 'dart:async';
import 'dart:convert';

import 'package:bett_box/clash/core.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppStateManager extends ConsumerStatefulWidget {
  final Widget child;

  const AppStateManager({super.key, required this.child});

  @override
  ConsumerState<AppStateManager> createState() => _AppStateManagerState();
}

class _AppStateManagerState extends ConsumerState<AppStateManager>
    with WidgetsBindingObserver {
  bool _isRefreshActive = false;
  Timer? _dashboardRefreshDebounceTimer;
  Timer? _missedUpdateCheckTimer;
  DateTime? _lastMissedUpdateCheck;
  AppLifecycleState? _lifecycleState;
  late final VoidCallback _dashboardTickListener;

  static const _missedUpdateCheckDelay = Duration(seconds: 5);
  static const _missedUpdateCheckThrottle = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycleState = WidgetsBinding.instance.lifecycleState;
    _dashboardTickListener = () {
      if (!globalState.isStart) {
        return;
      }
      unawaited(globalState.appController.updateRunTime());
    };
    dashboardRefreshManager.tick1s.addListener(_dashboardTickListener);
    ref.listenManual(layoutChangeProvider, (prev, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (prev != next) {
          globalState.computeHeightMapCache = {};
        }
      });
    });
    ref.listenManual(checkIpProvider, (prev, next) {
      if (!next.b) return;
      if (prev?.b == false) {
        detectionState.startCheck(immediate: true, force: true);
      } else if (prev?.a != next.a) {
        detectionState.startCheck();
      }
    });
    ref.listenManual(initProvider, (prev, next) {
      if (next) {
        detectionState.flushPendingCheck();
        _startDeviceSync();
      }
    });
    ref.listenManual(checkMediaUnlockProvider, (prev, next) {
      if (next.b && (prev?.a != next.a)) {
        mediaUnlockState.startCheckOnNodeChange();
      }
    });
    ref.listenManual(configStateProvider, (prev, next) {
      if (prev != next) {
        globalState.appController.savePreferencesDebounce();
        final sync = globalState.appController.deviceSync;
        sync.configure(next.dav, next.appSetting.backupPassword);
        sync.changed(next);
      }
    });
    ref.listenManual(profilesProvider, (prev, next) {
      if (prev == null) return;
      globalState.appController.syncBundles(prev, next);
      if (prev.length == next.length && !next.hasAddedOrChanged(prev)) return;
      globalState.appController.autoBackupDebounce();
    });
    ref.listenManual(
      nodesProvider,
      (_, _) => globalState.appController.autoBackupDebounce(),
    );
    ref.listenManual(
      nodesProvider.select((state) => jsonEncode(state.regionNodeNames)),
      (_, _) => globalState.appController.generateAllBundles(),
    );
    ref.listenManual(scriptStateProvider, (_, _) {
      globalState.appController.autoBackupDebounce();
      globalState.appController.syncScriptBundles();
    });
    ref.listenManual(
      managedSettingProvider,
      (_, _) => globalState.appController.autoBackupDebounce(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(initProvider)) _startDeviceSync();
      _updateDashboardRefreshState();
      detectionState.tryStartCheck();
      mediaUnlockState.tryStartCheck();
      globalState.appController.updateGroupsDebounce();
    });
    if (window == null) {
      return;
    }
    ref.listenManual(systemDnsTakeoverProvider, (prev, next) async {
      if (prev == next) {
        return;
      }
      await system.updateDns(!next);
    });
    ref.listenManual(currentBrightnessProvider, (prev, next) {
      if (prev == next) {
        return;
      }
      window?.updateMacOSBrightness(next);
    }, fireImmediately: true);
  }

  void _startDeviceSync() {
    final config = ref.read(configStateProvider);
    globalState.appController.deviceSync.start(
      config.dav,
      config.appSetting.backupPassword,
      foreground:
          _lifecycleState == null ||
          _lifecycleState == AppLifecycleState.resumed,
    );
  }

  @override
  void dispose() {
    globalState.appController.deviceSync.stop();
    _dashboardRefreshDebounceTimer?.cancel();
    _missedUpdateCheckTimer?.cancel();
    dashboardRefreshManager.tick1s.removeListener(_dashboardTickListener);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _updateDashboardRefreshState() async {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    final isForeground =
        lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed ||
        lifecycleState == AppLifecycleState.inactive;
    var isVisible = true;
    var isMinimized = false;
    if (system.isDesktop) {
      final visible = await window?.isVisible;
      if (visible == false) {
        isVisible = false;
      }
      isMinimized = await window?.isMinimized ?? false;
    }
    final isPinned =
        system.isDesktop &&
        ref.read(windowSettingProvider.select((s) => s.isPinned));
    final shouldRun = system.isDesktop
        ? (isPinned || (isVisible && !isMinimized))
        : isForeground;

    if (!shouldRun) {
      _dashboardRefreshDebounceTimer?.cancel();
      _dashboardRefreshDebounceTimer = null;
      if (_isRefreshActive) {
        dashboardRefreshManager.stop();
        _isRefreshActive = false;
      }
      return;
    }

    if (_isRefreshActive) {
      return;
    }

    _dashboardRefreshDebounceTimer?.cancel();
    _dashboardRefreshDebounceTimer = Timer(
      const Duration(milliseconds: 1000),
      () {
        if (!mounted) return;
        if (_isRefreshActive) return;
        dashboardRefreshManager.start();
        _isRefreshActive = true;
      },
    );
  }

  bool get _shouldCheckMissedUpdates {
    if (_lastMissedUpdateCheck == null) return true;
    return DateTime.now().difference(_lastMissedUpdateCheck!) >
        _missedUpdateCheckThrottle;
  }

  void _scheduleMissedUpdateCheck() {
    if (!_shouldCheckMissedUpdates) return;
    _missedUpdateCheckTimer?.cancel();
    _missedUpdateCheckTimer = Timer(_missedUpdateCheckDelay, () {
      _lastMissedUpdateCheck = DateTime.now();
      globalState.appController.checkAndUpdateMissedProfiles();
    });
  }

  Future<bool> get _isHiddenInBackground async =>
      globalState.backgroundMode.value && !(await window?.isVisible ?? true);

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    final previousState = _lifecycleState;
    _lifecycleState = state;
    final isLeaving =
        previousState == null || state.index > previousState.index;
    final isBackgroundState =
        isLeaving &&
        (state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden);

    final onProfiles = ref.read(currentPageLabelProvider) == PageLabel.profiles;
    if (isBackgroundState) {
      globalState.appController.deviceSync.foreground(false);
      if (onProfiles) ref.read(profilesSlideProvider.notifier).leave();
      _missedUpdateCheckTimer?.cancel();
      unawaited(globalState.appController.savePreferences());
      await globalState.handleBackground();
    } else if (state == AppLifecycleState.resumed &&
        !await _isHiddenInBackground) {
      if (onProfiles) ref.read(profilesSlideProvider.notifier).enter();
      globalState.handleForeground();
      render?.resume();
      await globalState.resumeForegroundUpdates();
      await globalState.appController.syncWakelockIfNeeded();
      _scheduleMissedUpdateCheck();
      globalState.appController.deviceSync.foreground(true);
      unawaited(globalState.appController.flushAutoBackup());
      try {
        final isInit = await clashCore.isInit;
        if (isInit) {
          await globalState.appController.updateGroups();
        }
      } catch (e) {
        commonPrint.debug('Foreground refresh skipped: $e');
      }

      detectionState.checkOnForegroundResume();
      mediaUnlockState.checkOnForegroundResume();
    }
    if (state == AppLifecycleState.resumed && system.isAndroid) {
      final hidden = ref.read(appSettingProvider.select((s) => s.hidden));
      unawaited(app.updateExcludeFromRecents(hidden));
      SystemChrome.setSystemUIOverlayStyle(
        globalState.appState.systemUiOverlayStyle,
      );
    }
    unawaited(_updateDashboardRefreshState());
  }

  @override
  void didChangePlatformBrightness() {
    globalState.appController.updateBrightness();
    globalState.appController.updateTray();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
