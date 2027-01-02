part of '../controller.dart';

extension AppControllerSettings on AppController {
  void updateOrAddHotKeyAction(HotKeyAction hotKeyAction) {
    final hotKeyActions = _ref.read(hotKeyActionsProvider);
    final index = hotKeyActions.indexWhere(
      (item) => item.action == hotKeyAction.action,
    );

    final newList = List.of(hotKeyActions);
    if (index == -1) {
      newList.add(hotKeyAction);
    } else {
      newList[index] = hotKeyAction;
    }

    _ref.read(hotKeyActionsProvider.notifier).value = newList;
  }

  void updateBrightness() {
    _ref.read(systemBrightnessProvider.notifier).value =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  void updateTun() {
    _canPromptAdmin = true;
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith.tun(enable: !state.tun.enable));
    if (system.isLinux && globalState.backgroundMode.value) {
      unawaited(updateClashConfig());
    } else {
      updateClashConfigDebounce();
    }
  }

  void updateAllowLan(bool value) {
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith(allowLan: value));
    if (value) unawaited(_ensureLanAccess());
  }

  Future<void> _ensureLanAccess() async {
    if (system.isAndroid) {
      if (await app.requestLocalNetworkPermission()) return;
      final confirmed = await globalState.showMessage(
        message: TextSpan(text: appLocalizations.localNetworkPermissionTip),
        confirmText: appLocalizations.openSettings,
      );
      if (confirmed == true) await app.openAppSettings();
      return;
    }
    final helperWindows = windows;
    if (helperWindows == null || !helperWindows.usesHelper) return;
    if (await helperWindows.hasCoreFirewallRule()) return;
    final confirmed = await globalState.showMessage(
      message: TextSpan(text: appLocalizations.lanFirewallTip),
      confirmText: appLocalizations.add,
    );
    if (confirmed == true) helperWindows.addCoreFirewallRule();
  }

  void updateSystemProxy() {
    _ref
        .read(networkSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(systemProxy: !state.systemProxy),
        );
  }

  Future<List<Package>> getPackages({bool forceRefresh = false}) async {
    final cached = _ref.read(packagesProvider);
    if (!forceRefresh && cached.isNotEmpty) return cached;

    final packages = await app.getPackages(forceRefresh: forceRefresh);
    _ref.read(packagesProvider.notifier).value = packages;
    return packages;
  }

  void updateStart() {
    updateStatus(!_ref.read(runTimeProvider.notifier).isStart, manual: true);
  }

  void updateAutoLaunch() {
    _ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(autoLaunch: !state.autoLaunch));
  }

  Future<void> updateVisible() async {
    final visible = await window?.isVisible;
    if (visible != null && !visible) {
      unawaited(window?.show());
    } else {
      unawaited(window?.hide());
    }
  }

  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {
    var trayState = _ref.read(trayStateProvider);
    if (tray.showHiddenGroups) {
      trayState = trayState.copyWith(
        groups: getVisibleGroups(
          mode: trayState.mode,
          groups: _ref.read(groupsProvider),
          showHiddenItems: true,
        ),
      );
    }
    await tray.update(
      trayState: trayState,
      focus: focus,
      silent: silent,
      force: force,
    );
  }
}
