part of '../controller.dart';

extension AppControllerUpdate on AppController {
  void scheduleUpdateCheck(bool isStart) {
    _updateCheckTimer?.cancel();
    _updateCheckTimer = isStart
        ? Zone.root.run(
            () => Timer(
              const Duration(seconds: 10),
              () => unawaited(autoCheckUpdate()),
            ),
          )
        : null;
  }

  Future<void> autoCheckUpdate() async {
    if (_isUpdateChecked) return;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final lastCheckTime = prefs?.getInt('last_check_update_time') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    final isAutoCheck = _ref.read(appSettingProvider).autoCheckUpdate;

    final forceCheck =
        (now - lastCheckTime) > const Duration(days: 28).inMilliseconds;

    if (appUpdater.isSupported && !globalState.isPre) {
      unawaited(appUpdater.removeVersion(globalState.packageInfo.version));
    }

    if (!isAutoCheck && !forceCheck) return;

    final Map<String, dynamic>? res;
    try {
      res = await request.checkForUpdate();
    } catch (_) {
      return;
    }
    _isUpdateChecked = true;
    if (res != null && !kDebugMode) {
      unawaited(_handleNewVersion(res));
    }

    await prefs?.setInt('last_check_update_time', now);
  }

  void _setAppUpdate(AppUpdate? update) {
    _ref.read(appUpdateStateProvider.notifier).value = update;
  }

  Future<void> _markAppUpdate(String tagName) async {
    final current = _ref.read(appUpdateStateProvider);
    if (current?.tagName == tagName) {
      final path = current?.filePath;
      if (current?.status != AppUpdateStatus.ready ||
          (path != null && File(path).existsSync())) {
        return;
      }
    }
    final downloaded = appUpdater.isSupported
        ? await appUpdater.findDownloaded(tagName)
        : null;
    final latest = _ref.read(appUpdateStateProvider);
    if (latest?.tagName == tagName &&
        latest?.status == AppUpdateStatus.downloading) {
      return;
    }
    _setAppUpdate(
      downloaded == null
          ? AppUpdate(tagName: tagName)
          : AppUpdate(
              tagName: tagName,
              status: AppUpdateStatus.ready,
              filePath: downloaded.path,
            ),
    );
  }

  Future<void> _handleNewVersion(Map<String, dynamic> data) async {
    await _markAppUpdate(data['tag_name'] as String);
    await _autoDownloadAppUpdate();
  }

  bool get _isAutoDownloadUpdate {
    final appSetting = _ref.read(appSettingProvider);
    return appSetting.autoCheckUpdate && appSetting.autoDownloadUpdate;
  }

  Future<void> _autoDownloadAppUpdate() async {
    if (!appUpdater.isSupported || !_isAutoDownloadUpdate) return;
    if (!globalState.isStart) return;
    await downloadAppUpdate(silent: true);
  }

  bool _isUpdateTag(String tagName) =>
      _ref.read(appUpdateStateProvider)?.tagName == tagName;

  Future<void> _showUpdateDialog() async {
    _downloadWatched = true;
    _isUpdateDialogOpen = true;
    final res = await globalState.showCommonDialog<bool>(
      child: const AppUpdateDialog(),
    );
    _isUpdateDialogOpen = false;
    if (res == true) await installAppUpdate();
  }

  Future<void> downloadAppUpdate({bool silent = false}) async {
    final update = _ref.read(appUpdateStateProvider);
    if (update == null || update.status != AppUpdateStatus.available) return;
    final tagName = update.tagName;
    _downloadWatched = !silent;
    _setAppUpdate(update.copyWith(status: AppUpdateStatus.downloading));
    if (!silent && !_isUpdateDialogOpen) unawaited(_showUpdateDialog());
    try {
      var percent = 0;
      final file = await appUpdater.download(tagName, (progress) {
        final next = (progress * 100).floor();
        if (next == percent || !_isUpdateTag(tagName)) return;
        percent = next;
        _setAppUpdate(
          AppUpdate(
            tagName: tagName,
            status: AppUpdateStatus.downloading,
            progress: progress,
          ),
        );
      });
      if (!_isUpdateTag(tagName)) return;
      _setAppUpdate(
        AppUpdate(
          tagName: tagName,
          status: AppUpdateStatus.ready,
          filePath: file.path,
        ),
      );
      if (_downloadWatched && !_isUpdateDialogOpen) {
        if (globalState.isAndroidTV) return unawaited(_showUpdateDialog());
        globalState.showNotifier(
          appLocalizations.updateDownloaded,
          onAction: () => unawaited(installAppUpdate()),
          actionLabel: appLocalizations.install,
          showCountdown: true,
        );
      }
    } catch (e) {
      if (!_isUpdateTag(tagName)) return;
      commonPrint.warn(
        'Download failed: ${e.formatErrorLog}',
        module: 'Update',
      );
      _setAppUpdate(AppUpdate(tagName: tagName));
      if (_downloadWatched && !_isUpdateDialogOpen) {
        globalState.showNotifier(appLocalizations.updateDownloadFailed);
      }
    }
  }

  Future<void> installAppUpdate() async {
    final update = _ref.read(appUpdateStateProvider);
    final path = update?.filePath;
    if (update == null || path == null) return;
    final file = File(path);
    if (!file.existsSync()) {
      _setAppUpdate(AppUpdate(tagName: update.tagName));
      return downloadAppUpdate();
    }
    if (globalState.isStart) {
      final res = await globalState.showMessage(
        title: appLocalizations.updateTip,
        message: TextSpan(
          text: appLocalizations.updateReadyAppTip(AppIdentity.displayName),
        ),
      );
      if (res != true) return;
      if (system.isAndroid || system.isLinux) {
        await updateStatus(false);
        _resumeAfterInstall = true;
      }
    }
    var installed = false;
    try {
      installed = await appUpdater.install(update.tagName, file);
    } catch (e) {
      commonPrint.warn('Install failed: ${e.formatErrorLog}', module: 'Update');
    }
    if (!installed) {
      globalState.showNotifier(appLocalizations.updateInstallFailed);
    }
    if (!installed || (system.isLinux && _exitLock == null)) {
      await resumeAfterInstall();
    }
  }

  Future<void> resumeAfterInstall() async {
    if (!_resumeAfterInstall) return;
    _resumeAfterInstall = false;
    await updateStatus(true);
  }

  Future<void> handleAppUpdate() async {
    final update = _ref.read(appUpdateStateProvider);
    if (update == null) return;
    final data = {'tag_name': update.tagName};
    if (!appUpdater.isSupported) return checkUpdateResultHandle(data: data);
    switch (update.status) {
      case AppUpdateStatus.available:
        return checkUpdateResultHandle(data: data);
      case AppUpdateStatus.downloading:
        return _showUpdateDialog();
      case AppUpdateStatus.ready:
        return installAppUpdate();
    }
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool handleError = false,
  }) async {
    if (data == null) {
      if (handleError) {
        unawaited(
          globalState.showMessage(
            title: appLocalizations.checkUpdate,
            message: TextSpan(text: appLocalizations.checkUpdateError),
            cancelable: false,
          ),
        );
      }
      return;
    }
    final tagName = data['tag_name'] as String;
    final tagStyle = this.context.textTheme.headlineSmall;
    await _markAppUpdate(tagName);
    final status = _ref.read(appUpdateStateProvider)?.status;
    final supported = appUpdater.isSupported;
    if (supported && status == AppUpdateStatus.downloading) {
      return _showUpdateDialog();
    }
    final res = await globalState.showMessage(
      title: appLocalizations.discoverNewVersion,
      message: TextSpan(text: tagName, style: tagStyle),
      confirmText: !supported
          ? appLocalizations.goDownload
          : status == AppUpdateStatus.ready
          ? appLocalizations.install
          : appLocalizations.download,
      cancelText: supported ? appLocalizations.viewChangelog : null,
    );
    if (res == null || (!supported && !res)) return;
    if (!supported || !res) {
      return globalState.openUrl(appUpdater.releaseTagUrl(tagName));
    }
    return status == AppUpdateStatus.ready
        ? installAppUpdate()
        : downloadAppUpdate();
  }
}
