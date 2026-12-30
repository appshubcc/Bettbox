import 'dart:async';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/app.dart';
import 'package:bett_box/providers/config.dart';
import 'package:bett_box/providers/state.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/proxies/common.dart' show delayTestCoordinator;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ClashManager extends ConsumerStatefulWidget {
  final Widget child;

  const ClashManager({super.key, required this.child});

  @override
  ConsumerState<ClashManager> createState() => _ClashContainerState();
}

class _ClashContainerState extends ConsumerState<ClashManager>
    with AppMessageListener {
  final List<TrackerInfo> _pendingRequests = [];
  static const _flushDuration = Duration(milliseconds: 300);
  static const _errorInterval = Duration(seconds: 10);
  static const _mixedPortError = 'Start Mixed(http+socks) server error';
  static const _tunError = 'Start TUN listening error';
  final Map<String, DateTime> _errorNotified = {};
  bool _pendingDelaySort = false;

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  void _syncForeground() {
    final foreground = globalState.appController.shouldCorePushForeground;
    clashCore.setForeground(foreground);
    if (foreground && _pendingDelaySort) {
      _pendingDelaySort = false;
      _refreshDelaySort();
    }
  }

  @override
  void initState() {
    super.initState();
    clashMessage.addListener(this);
    globalState.backgroundMode.addListener(_syncForeground);
    if (system.isAndroid) {
      unawaited(clashCore.preload().then((_) => _syncForeground()));
    }
    ref.listenManual(needSetupProvider, (prev, next) {
      if (prev != next) {
        final fullRestart =
            system.isDesktop &&
            prev?.a != next.a &&
            ref.read(networkSettingProvider).profileSwitchMode ==
                ProfileSwitchMode.fullRestart;
        unawaited(
          globalState.appController
              .handleChangeProfile(
                hardRestart: fullRestart,
                previousProfileId: prev?.a != next.a ? prev?.a : null,
              )
              .catchError((Object _) {}),
        );
      }
    });
    ref.listenManual(
      currentPageLabelProvider.select((state) => state == PageLabel.proxies),
      (prev, next) {
        if (next && prev == false) _refreshDelaySort();
      },
    );
    ref.listenManual(coreStateProvider, (prev, next) async {
      if (prev != next) {
        await clashCore.setState(next);
        if (prev?.delayHistory == true && !next.delayHistory) {
          await clashCore.clearDelayHistory();
        }
        if (prev != null && prev.smartNetwork != next.smartNetwork) {
          _refreshDelaySort();
        }
      }
    });
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) {
        globalState.appController.updateClashConfigDebounce();
      }
    });

    ref.listenManual(appSettingProvider.select((state) => state.openLogs), (
      prev,
      next,
    ) {
      if (!next) {
        clashCore.stopLog();
      }
    });
  }

  void _flushRequests() {
    if (!mounted || _pendingRequests.isEmpty) return;
    final requests = List.of(_pendingRequests);
    _pendingRequests.clear();
    ref.read(requestsProvider.notifier).addRequests(requests);
  }

  @override
  void dispose() {
    throttler.cancel(FunctionTag.requests);
    debouncer.cancel(FunctionTag.delaySort);
    clashMessage.removeListener(this);
    globalState.backgroundMode.removeListener(_syncForeground);
    super.dispose();
  }

  @override
  void onDelays(List<Delay> delays) {
    super.onDelays(delays);
    final appController = globalState.appController;
    for (final delay in delays) {
      appController.setDelay(delay);
    }
    if (!appController.shouldCorePushForeground) {
      _pendingDelaySort = true;
      return;
    }
    debouncer.call(
      FunctionTag.delaySort,
      _refreshDelaySort,
      duration: const Duration(seconds: 5),
    );
  }

  void _refreshDelaySort() {
    if (!mounted || delayTestCoordinator.isTesting) return;
    if (!globalState.appController.shouldCorePushForeground) {
      _pendingDelaySort = true;
      return;
    }
    final proxiesStyle = ref.read(proxiesStyleSettingProvider);
    if (proxiesStyle.sortType != ProxiesSortType.delay &&
        proxiesStyle.sortType != ProxiesSortType.stability &&
        !proxiesStyle.hideTimeoutProxies) {
      return;
    }
    globalState.appController.addSortNum();
  }

  @override
  void onGroupsChanged() {
    super.onGroupsChanged();
    globalState.appController.updateGroupsDebounce();
  }

  void _notifyError(String text, VoidCallback notify) {
    final now = DateTime.now();
    _errorNotified.removeWhere(
      (_, time) => now.difference(time) >= _errorInterval,
    );
    if (_errorNotified.containsKey(text)) return;
    _errorNotified[text] = now;
    notify();
  }

  @override
  void onLog(Log log) {
    if (globalState.backgroundMode.value) return;
    globalState.appController.addLog(log);
    if (log.logLevel == LogLevel.error) {
      if (log.payload.startsWith(_mixedPortError)) {
        final port = ref.read(patchClashConfigProvider).mixedPort;
        _notifyError(
          '$_mixedPortError $port',
          () => globalState.showPortInUse(port),
        );
      } else if (!log.payload.startsWith(_tunError)) {
        _notifyError(log.payload, () => globalState.showNotifier(log.payload));
      }
    }
    super.onLog(log);
  }

  @override
  void onTunForwarding(String interfaceName) {
    final command =
        'Set-NetIPInterface -InterfaceAlias "$interfaceName" -AddressFamily IPv4 -Forwarding Disabled';
    unawaited(
      globalState.showMessage(
        message: TextSpan(
          text:
              '${appLocalizations.tunForwardingConflict(interfaceName)}\n$command',
        ),
        cancelable: false,
        copyText: command,
      ),
    );
    super.onTunForwarding(interfaceName);
  }

  @override
  void onTunFailed(String reason) {
    globalState.handleTunFailed(reason);
    super.onTunFailed(reason);
  }

  @override
  void onRequest(TrackerInfo trackerInfo) async {
    _pendingRequests.add(trackerInfo);
    throttler.call(
      FunctionTag.requests,
      _flushRequests,
      duration: _flushDuration,
    );
    super.onRequest(trackerInfo);
  }
}
