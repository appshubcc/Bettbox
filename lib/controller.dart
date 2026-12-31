import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/helper/helper.dart';

import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/plugins/service.dart' as vpn_service;
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/app_update_dialog.dart';
import 'package:bett_box/widgets/dialog.dart';
import 'package:bett_box/widgets/input.dart';
import 'package:collection/collection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' hide windows;
import 'package:restart_app/restart_app.dart';
import 'package:synchronized/synchronized.dart';
import 'package:tray_manager/tray_manager.dart';

import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:yaml/yaml.dart';

import 'common/archive.dart'
    show
        BackupPasswordException,
        createRestoreStaging,
        decodeBackupArchive,
        restoreBackupFiles;
import 'common/common.dart';
import 'common/dav_client.dart';
import 'common/network_matcher.dart';
import 'common/profile_recovery.dart';
import 'models/models.dart';
import 'views/config/network.dart' show showVpnRestartTip;
import 'views/profiles/add_rule_dialog.dart';
import 'views/profiles/override_profile.dart' show OverrideProfileView;
import 'views/proxies/common.dart' show cancelDelayTests;

part 'controller/runtime.dart';
part 'controller/profiles.dart';
part 'controller/bundles.dart';
part 'controller/proxies.dart';
part 'controller/app_update.dart';
part 'controller/startup.dart';
part 'controller/navigation.dart';
part 'controller/settings.dart';
part 'controller/rules.dart';
part 'controller/backup.dart';
part 'controller/recovery.dart';

const _autoBackupFingerprintKey = 'auto_backup_fingerprint';
const List<Duration> _kGroupRetryDelays = [
  Duration.zero,
  Duration(milliseconds: 50),
  Duration(milliseconds: 150),
  Duration(milliseconds: 400),
];
const _managedScriptBackupKey = 'managedScript';
const _backupDesktopKey = 'backupDesktop';
const _configBackupName = 'config.json';
const _profilesBackupName = 'profiles.json';
const _profileBackupKeys = {
  'profiles',
  'currentProfileId',
  'scriptProps',
  'managedProps',
  'nodes',
  _managedScriptBackupKey,
};

class AppController {
  int? lastProfileModified;

  final BuildContext context;
  final WidgetRef _ref;
  WidgetRef get ref => _ref;

  Timer? _wakelockSyncTimer;
  final List<Log> _pendingLogs = [];
  Completer<void>? _exitLock;
  final Lock _coreLifecycleLock = Lock(reentrant: true);
  int _backgroundLoadVersion = 0;

  int _updateGroupsRetryCount = 0;
  bool _isUpdatingGroups = false;
  Timer? _updateGroupsRetryTimer;
  int _coreGeneration = 0;
  int _setupGeneration = 0;
  String? _loadedProfileId;
  String? _prunedOverlay;
  final Set<String> _updatingProfileIds = {};
  final Lock _bundleLock = Lock();
  final Set<String> _pendingBundleIds = {};
  final Set<String> _refreshingBundleIds = {};
  int _localNetworkId = 0;
  Timer? _idleGcTimer;
  Timer? _expandedUpdateTimer;
  bool _isAutoBackupPending = false;
  bool _isAutoBackupRunning = false;
  bool _isAutoBackupSuppressed = false;
  bool _autoStartPending = false;
  bool? _canPromptAdmin;
  String? _rolledBackFrom;
  DateTime _lastModeChangeTime = DateTime.fromMillisecondsSinceEpoch(0);
  Mode? _appliedMode;
  bool _downloadWatched = false;
  bool _isUpdateDialogOpen = false;
  bool _isUpdateChecked = false;
  Timer? _updateCheckTimer;
  bool _resumeAfterInstall = false;
  Future<void>? _initCoreFuture;

  AppController(this.context, WidgetRef ref) : _ref = ref;

  bool get shouldCorePushForeground =>
      !globalState.backgroundMode.value ||
      (system.isDesktop && _ref.read(vpnSettingProvider).trayEnhancement);

  bool get _closeConnectionsOnSwitch => system.isAndroid
      ? _ref.read(vpnSettingProvider).quickResponse
      : _ref.read(appSettingProvider).closeConnections;

  void scheduleIdleGc({Duration delay = const Duration(seconds: 2)}) {
    _idleGcTimer?.cancel();
    _idleGcTimer = Timer(delay, () {
      _idleGcTimer = null;
      unawaited(
        clashCore.requestGc(forceFreeOSMemory: true, purge: system.isAndroid),
      );
    });
  }

  void setupClashConfigDebounce() {
    debouncer.call(FunctionTag.setupClashConfig, () async {
      await safeRun(() async {
        await setupClashConfig();
      }, needLoading: true);
    });
  }

  void updateClashConfigDebounce() {
    debouncer.call(FunctionTag.updateClashConfig, () async {
      await updateClashConfig();
    });
  }

  void updateGroupsDebounce() {
    debouncer.call(FunctionTag.updateGroups, updateGroups);
  }

  void addCheckIpNumDebounce() {
    debouncer.call(FunctionTag.addCheckIpNum, () {
      _ref.read(checkIpNumProvider.notifier).add();
    });
  }

  void addCheckIp() {
    _ref.read(checkIpNumProvider.notifier).add();
  }

  void applyProfileDebounce({bool silence = false}) {
    debouncer.call(FunctionTag.applyProfile, (bool silence) {
      applyProfile(silence: silence);
    }, args: [silence]);
  }

  void savePreferencesDebounce() {
    debouncer.call(FunctionTag.savePreferences, () async {
      await routeIdleObserver.whenIdle();
      await savePreferences();
    });
  }

  void changeProxyDebounce(String groupName, String proxyName) {
    debouncer.call(FunctionTag.changeProxy, (
      String groupName,
      String proxyName,
    ) async {
      await changeProxy(groupName: groupName, proxyName: proxyName);
      await updateGroups();
      addCheckIp();
    }, args: [groupName, proxyName]);
  }

  void _invalidateCoreReads() {
    _coreGeneration++;
    _backgroundLoadVersion++;
    _updateGroupsRetryTimer?.cancel();
    _updateGroupsRetryTimer = null;
    _updateGroupsRetryCount = 0;
  }

  void _cancelDelayTests() {
    cancelDelayTests();
    _ref.read(delayDataSourceProvider.notifier).dropTesting();
  }

  Future<void> flushDns() async {
    await clashCore.flushFakeIP();
    await clashCore.flushDnsCache();
  }

  Future<void> restartCore() {
    return _coreLifecycleLock.synchronized(() async {
      _ref.read(isRestartingCoreProvider.notifier).value = true;
      try {
        await _restartCore();
      } catch (err) {
        _reportCoreRestartFailure(err);
        rethrow;
      } finally {
        _ref.read(isRestartingCoreProvider.notifier).value = false;
      }
    });
  }

  Future<void> _restartCore({
    bool setupConfig = true,
    bool refreshData = true,
  }) async {
    commonPrint.log('Restarting core');
    _invalidateCoreReads();
    _cancelDelayTests();

    final wasRunning = _ref.read(runTimeProvider.notifier).isStart;
    if (wasRunning) {
      await globalState.handleStop();
      _ref.read(runTimeProvider.notifier).value = null;
    }
    if (system.isAndroid) {
      await clashCore.closeConnections();
      await clashCore.flushFakeIP();
      await clashCore.flushDnsCache();
      await clashCore.requestGc(forceFreeOSMemory: true);
      if (wasRunning) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
    if (system.isDesktop) {
      lastProfileModified = null;
      await clashService!.reStart();
    }
    await _initCore();

    final configured = setupConfig ? await _setupCoreConfig() : false;
    if (refreshData && configured) {
      await updateGroups();
      await updateProviders();
      scheduleIdleGc();
    }

    if (wasRunning) {
      await globalState.handleStart([updateRunTime, updateTraffic]);
      stopIfUnreachable();
      _scheduleCheckIpRefresh();
      _backgroundLoad();
    }
  }

  Future<void> updateStatus(bool isStart, {bool manual = false}) {
    _autoStartPending = false;
    if (isStart) _canPromptAdmin = manual || (_canPromptAdmin ?? true);
    return _coreLifecycleLock.synchronized(() => _updateStatus(isStart));
  }

  Future<void> _updateStatus(bool isStart) async {
    if (isStart) {
      await _fastStart();
      if (globalState.isStart) {
        final mode = _ref.read(patchClashConfigProvider).mode;
        commonPrint.log('Proxy started in ${mode.name} mode');
      }
      if (globalState.isStart && !_ref.read(runTimeProvider.notifier).isStart) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      if (globalState.isStart) _scheduleUpdateCheck();
      unawaited(_autoDownloadAppUpdate());
    } else {
      await globalState.handleStop();
      commonPrint.log('Proxy stopped');
      clashCore.resetTraffic();
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = Traffic();
      _ref.read(runTimeProvider.notifier).value = null;
      addCheckIpNumDebounce();
    }
  }

  bool get _isUnreachable =>
      system.isDesktop &&
      globalState.isStart &&
      !_ref.read(realTunEnableProvider) &&
      _ref.read(blockedMixedPortProvider) ==
          _ref.read(patchClashConfigProvider).mixedPort;

  void stopIfUnreachable() {
    if (!_isUnreachable) return;
    Zone.root.run(() {
      unawaited(
        _coreLifecycleLock.synchronized(() async {
          if (_isUnreachable) await _updateStatus(false);
        }),
      );
    });
  }

  Future<void> _fastStart() async {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      commonPrint.warn('Start skipped, no profile selected');
      return;
    }

    final patchConfig = _ref.read(patchClashConfigProvider);
    final isDesktop = system.isDesktop;

    if (isDesktop && patchConfig.tun.enable) {
      await _quickSetupConfig(enableTun: false);

      if (system.isMacOS || system.isLinux) {
        try {
          final res = await _requestAdmin(true);
          if (res.needRestart) {
            await restartCore();
            return;
          }
          await globalState.handleStart([updateRunTime, updateTraffic]);
          if (res.data == true) {
            _runAfterFastStart(_updateClashConfig);
          } else {
            _backgroundLoad();
          }
        } catch (e) {
          commonPrint.warn('TUN authorization failed: $e');
          await globalState.handleStart([updateRunTime, updateTraffic]);
          _backgroundLoad();
        }
        _scheduleCheckIpRefresh();
        return;
      }

      await globalState.handleStart([updateRunTime, updateTraffic]);

      _runAfterFastStart(() async {
        final res = await _requestAdmin(true);
        if (res.needRestart) {
          await restartCore();
          return;
        }
        if (res.data == true) {
          await _updateClashConfig();
        }
      });

      _scheduleCheckIpRefresh();
      return;
    }

    final needReapply = await _needsSetupConfig();
    if (needReapply) {
      final setupResult = await _quickSetupConfig();
      if (setupResult != true) return;
    }

    await globalState.handleStart([updateRunTime, updateTraffic]);

    _scheduleCheckIpRefresh();

    _backgroundLoad();
  }

  void _runAfterFastStart(Future<void> Function() action) {
    Zone.root.run(() {
      unawaited(
        _coreLifecycleLock.synchronized(() async {
          if (!globalState.isStart) return;
          try {
            await action();
          } catch (e) {
            commonPrint.warn('TUN update failed: $e');
          }
          _backgroundLoad();
        }),
      );
    });
  }

  void _scheduleCheckIpRefresh() {
    Future.delayed(const Duration(seconds: 1), () {
      addCheckIpNumDebounce();
    });
  }

  void _backgroundLoad() {
    final version = ++_backgroundLoadVersion;
    final generation = _coreGeneration;

    Future.microtask(() async {
      try {
        await updateProviders();
        if (version != _backgroundLoadVersion) return;
        if (generation != _coreGeneration) return;

        List<Group> groups = [];
        for (var attempt = 0; attempt < 3; attempt++) {
          if (version != _backgroundLoadVersion) return;
          if (generation != _coreGeneration) return;
          if (attempt > 0) {
            await Future.delayed(Duration(milliseconds: 200 * attempt));
          }
          groups = await clashCore.getProxiesGroups();
          if (groups.isNotEmpty) break;
        }
        if (version != _backgroundLoadVersion) return;
        if (generation != _coreGeneration) return;

        if (groups.isNotEmpty) {
          _ref.read(groupsProvider.notifier).value = groups;
        }

        scheduleIdleGc();
      } catch (e) {
        commonPrint.warn('Background load failed: $e');
      }
    });
  }

  Future<bool> _checkIfNeedReapply() async {
    final currentLastModified = await _ref
        .read(currentProfileProvider)
        ?.profileLastModified;
    if (currentLastModified != null &&
        lastProfileModified != null &&
        currentLastModified <= lastProfileModified!) {
      return false;
    }
    return true;
  }

  Future<bool> _needsSetupConfig() async {
    if (_setupGeneration != _coreGeneration) {
      return true;
    }
    return _checkIfNeedReapply();
  }

  Future<bool> _setupCoreConfig({bool? enableTun}) async {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      return false;
    }
    await _initCore();
    final isFileExists = await currentProfile.check();
    if (!isFileExists) {
      await currentProfile.checkAndUpdate();
    }
    final patchConfig = _ref.read(patchClashConfigProvider);
    final targetTun = enableTun ?? patchConfig.tun.enable;

    final realTunEnable = await _prepareTun(targetTun);
    if (realTunEnable == null) return false;

    final realPatchConfig = patchConfig.copyWith.tun(enable: realTunEnable);
    final params = await globalState.buildSetupParams(
      patchConfig: realPatchConfig,
    );
    await globalState.stageColdStartScript(params.scriptedConfig);
    _cancelDelayTests();
    var result = await clashCore.setupConfig(params);
    var message = result.message;
    if (message.isNotEmpty && params.scriptedConfig.isNotEmpty) {
      commonPrint.warn('Script config rejected: $message', module: 'Script');
      globalState.showNotifier(
        '${appLocalizations.profileParseErrorDesc}: $message',
      );
      final managed = currentProfile.runsManagedScript;
      final fallbackScripted =
          managed &&
              ManagedScript.syncedVersion(globalState.config.managedProps) !=
                  null
          ? await globalState.writeBundledManagedConfig(currentProfile)
          : '';
      if (!managed || fallbackScripted.isNotEmpty) {
        await globalState.stageColdStartScript(fallbackScripted);
        result = await clashCore.setupConfig(
          params.copyWith(scriptedConfig: fallbackScripted),
        );
        message = result.message;
      }
    }
    if (message.isNotEmpty) throw message;
    _appliedMode = realPatchConfig.mode;
    _applyGlobalSelection(result.global);
    _loadedProfileId = currentProfile.id;
    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', realTunEnable);
    }
    lastProfileModified = await _ref.read(
      currentProfileProvider.select((state) => state?.profileLastModified),
    );
    _setupGeneration = _coreGeneration;
    await globalState.commitColdStartScript(currentProfile.id);
    _pruneOverlay();
    return true;
  }

  void _pruneOverlay() {
    final ids = [
      for (final node in _ref.read(nodesProvider))
        if (node.isOverlay) node.id,
    ];
    final key = ids.join(',');
    if (key == _prunedOverlay) return;
    unawaited(
      clashCore
          .pruneOverlay(ids)
          .then<void>((_) => _prunedOverlay = key, onError: (_) {}),
    );
  }

  void _applyGlobalSelection(String global) {
    final profile = _ref.read(currentProfileProvider);
    if (global.isEmpty ||
        profile == null ||
        profile.selectedMap['GLOBAL'] != null) {
      return;
    }
    setProfile(
      profile.copyWith(selectedMap: {...profile.selectedMap, 'GLOBAL': global}),
    );
  }

  Future<bool?> _quickSetupConfig({bool? enableTun}) async {
    return await safeRun(() async {
      return await _setupCoreConfig(enableTun: enableTun);
    }, needLoading: false);
  }

  Future<void> updateClashConfig() {
    return _coreLifecycleLock.synchronized(() async {
      await safeRun(() async {
        await _updateClashConfig();
      }, needLoading: true);
    });
  }

  Future<bool?> _prepareTun(bool targetTun) async {
    final res = await _requestAdmin(targetTun);
    if (res.needRestart) {
      await _restartCore(setupConfig: false, refreshData: false);
    } else if (res.isError) {
      return null;
    }
    return res.data ?? _ref.read(realTunEnableProvider);
  }

  Future<void> _updateClashConfig() async {
    await _initCore();
    final updateParams = _ref.read(updateParamsProvider);
    final tunResult = await _requestAdmin(updateParams.tun.enable);
    if (tunResult.isError) return;

    final bool realTunEnable =
        tunResult.data ?? _ref.read(realTunEnableProvider);
    if (tunResult.needRestart) {
      await _restartCore();
      return;
    }

    final message = await clashCore.updateConfig(
      updateParams.copyWith.tun(enable: realTunEnable),
    );
    if (message.isNotEmpty) throw message;
    final previousMode = _appliedMode;
    _appliedMode = updateParams.mode;
    if (previousMode != null &&
        previousMode != updateParams.mode &&
        globalState.isStart &&
        _closeConnectionsOnSwitch) {
      await clashCore.closeConnections();
    }

    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', realTunEnable);
    }
    scheduleIdleGc();
  }

  Future<Result<bool>> _requestAdmin(bool enableTun) async {
    final realTunEnable = _ref.read(realTunEnableProvider);
    final hasAdmin = await system.checkIsAdmin();
    if (enableTun && (!realTunEnable || !hasAdmin)) {
      if (!hasAdmin && _canPromptAdmin != true) {
        commonPrint.log('TUN disabled, authorization prompt skipped');
        _ref.read(realTunEnableProvider.notifier).value = false;
        stopIfUnreachable();
        return Result.success(false);
      }
      final code = await system.authorizeCore();
      switch (code) {
        case AuthorizeCode.success:
          _ref.read(realTunEnableProvider.notifier).value = enableTun;
          return Result.success(enableTun, needRestart: true);
        case AuthorizeCode.none:
          break;
        case AuthorizeCode.error:
          commonPrint.warn('TUN disabled, authorization failed');
          _canPromptAdmin = false;
          if (system.isWindows) {
            globalState.showNotifier(
              appLocalizations.tunEnableRequireAdmin,
              actionLabel: appPath.isPortable ? appLocalizations.restart : null,
              onAction: appPath.isPortable ? system.restartAsAdmin : null,
            );
          }
          enableTun = false;
          break;
      }
    }
    _ref.read(realTunEnableProvider.notifier).value = enableTun;
    stopIfUnreachable();
    return Result.success(enableTun);
  }

  Future<void> setupClashConfig() {
    return _coreLifecycleLock.synchronized(() async {
      await safeRun(() async {
        final configured = await _setupCoreConfig();
        if (configured) {
          scheduleIdleGc();
        }
      }, needLoading: false);
    });
  }

  Future<void> _applyProfile() async {
    _invalidateCoreReads();
    final configured = await _setupCoreConfig();
    if (!configured) return;
    _ref.read(delayDataSourceProvider.notifier).clear();
    _setProviders(await _loadProviders());
    await updateGroups();
    scheduleIdleGc();
  }

  Future<void> applyProfile({bool silence = false}) {
    return _coreLifecycleLock.synchronized(() async {
      if (silence) {
        try {
          await _applyProfile();
        } catch (err) {
          commonPrint.error('Apply profile failed: ${err.formatErrorLog}');
          globalState.showNotifier(err.toString());
          rethrow;
        }
      } else {
        await safeRun(() async {
          await _applyProfile();
        }, needLoading: true);
      }
    });
  }

  Future<void> handleChangeProfile({
    bool hardRestart = false,
    String? previousProfileId,
  }) {
    return _coreLifecycleLock.synchronized(() async {
      final rolledBackFrom = _rolledBackFrom;
      _rolledBackFrom = null;
      if (hardRestart) {
        _ref.read(isRestartingCoreProvider.notifier).value = true;
        try {
          await _restartCore();
          _ref.read(delayDataSourceProvider.notifier).clear();
        } catch (err) {
          _reportCoreRestartFailure(err);
          rethrow;
        } finally {
          _ref.read(isRestartingCoreProvider.notifier).value = false;
        }
      } else {
        try {
          await _applyProfile();
        } catch (err) {
          commonPrint.error('Switch profile failed: ${err.formatErrorLog}');
          globalState.showNotifier(err.toString());
          if (previousProfileId != null &&
              previousProfileId != rolledBackFrom &&
              _ref.read(profilesProvider).getProfile(previousProfileId) !=
                  null) {
            _rolledBackFrom = _ref.read(currentProfileIdProvider);
            Zone.root.run(() {
              _ref.read(currentProfileIdProvider.notifier).value =
                  previousProfileId;
            });
          }
        }
        await clashCore.closeConnections();
        await clashCore.flushFakeIP();
        await clashCore.flushDnsCache();
      }
      _ref.read(logsProvider.notifier).clearCoreLogs();
      _ref.read(requestsProvider.notifier).value = FixedList(maxLength);
      globalState.computeHeightMapCache = {};
      addCheckIpNumDebounce();
    });
  }

  void _reportCoreRestartFailure(Object error) {
    final message = error.formatError;
    commonPrint.error('Restart core failed: ${error.formatErrorLog}');
    globalState.showNotifier('${appLocalizations.restartCoreTitle}: $message');
  }

  Future<void> savePreferences() async {
    debouncer.cancel(FunctionTag.savePreferences);
    await preferences.saveConfig(globalState.config);
    await globalState.syncColdStart();
  }

  Future<void> _initCore() {
    return _initCoreFuture ??= () async {
      try {
        if (!await _waitForCoreConnection()) {
          commonPrint.debug('Core not connected, init skipped');
          return;
        }
        final isInit = await clashCore.isInit;
        if (!isInit) {
          await clashCore.init();
          await clashCore.setState(globalState.getCoreState());
          clashCore.setForeground(shouldCorePushForeground);
        }
      } finally {
        _initCoreFuture = null;
      }
    }();
  }

  Future<bool> _waitForCoreConnection() async {
    final completer = clashService?.socketCompleter;
    if (completer == null || completer.isCompleted) return true;
    try {
      await completer.future.timeout(const Duration(seconds: 15));
      return true;
    } on TimeoutException {
      return false;
    }
  }

  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    bool needLoading = false,
    bool silence = true,
  }) async {
    try {
      if (needLoading) {
        _ref.read(loadingProvider.notifier).value = true;
      }
      final res = await futureFunction();
      return res;
    } on Object catch (e) {
      commonPrint.error(e.formatErrorLog);
      final errorMessage = e.formatError;
      if (needLoading) {
        _ref.read(loadingProvider.notifier).value = false;
      }
      if (silence) {
        globalState.showNotifier(errorMessage);
      } else {
        try {
          await globalState.showMessage(
            title: title ?? appLocalizations.tip,
            message: TextSpan(text: errorMessage),
            cancelable: false,
          );
        } catch (_) {
          globalState.showNotifier(errorMessage);
        }
      }
      return null;
    } finally {
      if (needLoading) {
        _ref.read(loadingProvider.notifier).value = false;
      }
    }
  }
}
