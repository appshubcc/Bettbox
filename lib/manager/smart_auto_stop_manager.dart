import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/common/network_matcher.dart';
import 'package:bett_box/plugins/service.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synchronized/synchronized.dart';

/// Smart Auto Stop Manager
class SmartAutoStopManager extends ConsumerStatefulWidget {
  final Widget child;

  const SmartAutoStopManager({super.key, required this.child});

  @override
  ConsumerState<SmartAutoStopManager> createState() =>
      _SmartAutoStopManagerState();
}

class _SmartAutoStopManagerState extends ConsumerState<SmartAutoStopManager> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  Timer? _debounceTimer;

  final _checkLock = Lock();

  int _checkSequence = 0;

  String? _overrideNetwork;

  bool _overridePending = false;

  late final NativeEventCallback _nativeEventCallback;

  @override
  void initState() {
    super.initState();
    if (!system.isAndroid) {
      _initConnectivityListener();
    }
    _initNativeNetworkListener();
    _syncSmartStopped();
    ref.listenManual(vpnSettingProvider, (prev, next) {
      if (prev?.smartAutoStop != next.smartAutoStop ||
          prev?.smartAutoStopNetworks != next.smartAutoStopNetworks) {
        _onSettingsChanged();
      }
    });
    ref.listenManual(runTimeProvider.select((value) => value != null), (
      prev,
      next,
    ) {
      if (system.isAndroid) {
        _syncSmartStopped();
        return;
      }
      final isSmartStopped = ref.read(isSmartStoppedProvider);
      if (!next) {
        if (!isSmartStopped) _clearOverride();
        return;
      }
      if (isSmartStopped) {
        ref.read(isSmartStoppedProvider.notifier).set(false);
        _overridePending = true;
      }
      if (prev != true && ref.read(vpnSettingProvider).smartAutoStop) {
        _debouncedCheckCurrentNetwork();
      }
    });
  }

  void _syncSmartStopped() async {
    if (!system.isAndroid) return;
    try {
      final isStopped = await service?.isSmartStopped() ?? false;
      if (mounted) {
        final wasStopped = ref.read(isSmartStoppedProvider);
        ref.read(isSmartStoppedProvider.notifier).set(isStopped);
        if (isStopped && !wasStopped) {
          globalState.stopUpdateTasks();
          globalState.startTime = null;
          if (ref.read(runTimeProvider) != null) {
            ref.read(runTimeProvider.notifier).value = null;
          }
        }
      }
    } catch (_) {}
  }

  void _initNativeNetworkListener() {
    _nativeEventCallback = (String method, dynamic arguments) async {
      if (method == 'networkChanged') {
        _syncSmartStopped();
      }
    };
    service?.addNativeEventCallback(_nativeEventCallback);
  }

  void _initConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      _onConnectivityChanged(results);
    });
  }

  void _onSettingsChanged() {
    if (system.isAndroid) {
      _requestServiceCheck();
      return;
    }
    final vpnProps = ref.read(vpnSettingProvider);
    if (!vpnProps.smartAutoStop) {
      _debounceTimer?.cancel();
      _checkSequence++;
      unawaited(_handleSmartAutoStopDisabled());
      return;
    }
    unawaited(_checkCurrentNetwork());
  }

  Future<void> _handleSmartAutoStopDisabled() async {
    await _checkLock.synchronized(() async {
      if (!mounted) return;
      if (ref.read(vpnSettingProvider).smartAutoStop) return;
      _clearOverride();
      if (ref.read(isSmartStoppedProvider)) {
        ref.read(isSmartStoppedProvider.notifier).set(false);
        final restarted = await _restartVpn();
        if (!restarted && mounted && ref.read(runTimeProvider) == null) {
          commonPrint.warn(
            'Restart after disabling smart auto-stop did not start proxy',
            module: 'AutoStop',
          );
        }
      }
    });
  }

  Future<void> _requestServiceCheck() async {
    try {
      await globalState.appController.savePreferences();
      await service?.requestSmartAutoStopCheck();
    } catch (e) {
      commonPrint.warn('Request check failed: $e', module: 'AutoStop');
    }
  }

  Future<void> _onConnectivityChanged(List<ConnectivityResult> results) async {
    final vpnProps = ref.read(vpnSettingProvider);
    if (!vpnProps.smartAutoStop) return;

    _debouncedCheckCurrentNetwork();
  }

  void _debouncedCheckCurrentNetwork() {
    final currentSequence = ++_checkSequence;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted || currentSequence != _checkSequence) {
        commonPrint.debug('Outdated check skipped', module: 'AutoStop');
        return;
      }
      unawaited(_checkCurrentNetwork());
    });
  }

  Future<void> _checkCurrentNetwork() async {
    await _checkLock.synchronized(() async {
      if (!mounted) return;
      final vpnProps = ref.read(vpnSettingProvider);
      if (!vpnProps.smartAutoStop) return;

      final networks = vpnProps.smartAutoStopNetworks;

      var shouldStop = false;
      if (networks.isEmpty) {
        _clearOverride();
      } else {
        final ips = await _getDesktopLocalIpAddresses();
        final gateways = await _getDesktopLocalGateways();
        if (!mounted) return;
        final network = NetworkMatcher.networkKey(ips);
        if (_overridePending) {
          _overrideNetwork = network;
          _overridePending = false;
        } else if (_overrideNetwork != network) {
          _overrideNetwork = null;
        }
        if (ips.isEmpty && gateways.isEmpty) {
          commonPrint.debug('No IP or gateway, skipped', module: 'AutoStop');
          return;
        }
        shouldStop =
            _overrideNetwork == null &&
            NetworkMatcher.shouldStop(
              ips: ips,
              gateways: gateways,
              rules: networks,
            );
        commonPrint.debug(
          'IP ${ips.join(',')} gateway ${gateways.join(',')} match $shouldStop',
          module: 'AutoStop',
        );
      }

      final currentVpnProps = ref.read(vpnSettingProvider);
      if (!currentVpnProps.smartAutoStop) return;
      final currentSmartStopped = ref.read(isSmartStoppedProvider);

      if (shouldStop && !currentSmartStopped) {
        final isRunning =
            ref.read(runTimeProvider) != null || globalState.isStart;
        if (isRunning) {
          ref.read(isSmartStoppedProvider.notifier).set(true);
          commonPrint.log('Network matched, stopping', module: 'AutoStop');
          final stopped = await _stopVpn();
          if (!stopped && mounted) {
            ref.read(isSmartStoppedProvider.notifier).set(false);
          }
        }
      } else if (!shouldStop && currentSmartStopped) {
        ref.read(isSmartStoppedProvider.notifier).set(false);
        commonPrint.log('Network unmatched, restarting', module: 'AutoStop');
        final restarted = await _restartVpn();
        if (!restarted && mounted) {
          ref.read(isSmartStoppedProvider.notifier).set(true);
        }
      }
    });
  }

  void _clearOverride() {
    _overrideNetwork = null;
    _overridePending = false;
  }

  Future<List<String>> _getDesktopLocalIpAddresses() async {
    try {
      return await utils.getInterfaceIPv4Addresses();
    } catch (e) {
      commonPrint.warn('Read IP failed: $e', module: 'AutoStop');
      return [];
    }
  }

  Future<List<String>> _getDesktopLocalGateways() async {
    try {
      return await utils.getLocalGateways();
    } catch (e) {
      commonPrint.warn('Read gateway failed: $e', module: 'AutoStop');
      return [];
    }
  }

  Future<bool> _stopVpn() async {
    try {
      await globalState.appController.updateStatus(false);
      return !globalState.isStart &&
          (!mounted || ref.read(runTimeProvider) == null);
    } catch (e) {
      commonPrint.warn('Smart stop failed: $e', module: 'AutoStop');
      return false;
    }
  }

  Future<bool> _restartVpn() async {
    try {
      await globalState.appController.updateStatus(true);
      return globalState.isStart ||
          (mounted && ref.read(runTimeProvider) != null);
    } catch (e) {
      commonPrint.warn('Smart restart failed: $e', module: 'AutoStop');
      return false;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _connectivitySubscription?.cancel();
    service?.removeNativeEventCallback(_nativeEventCallback);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
