import 'dart:async';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/helper/helper.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:synchronized/synchronized.dart';

const _module = 'KillSwitch';

/// What the Kill Switch is currently doing.
enum KillSwitchPhase {
  /// No WFP filters are installed.
  inactive,

  /// Filters are installed and traffic outside the tunnel is blocked.
  armed,

  /// The upstream proxy was confirmed dead: application traffic is cut off
  /// completely until the proxy is verified healthy again.
  lockedDown,
}

/// Immutable view of the Kill Switch for the UI.
class KillSwitchSnapshot {
  const KillSwitchSnapshot({
    required this.enabled,
    required this.supported,
    required this.phase,
    this.status = KillSwitchStatus.unsupported,
    this.busy = false,
    this.error,
    this.failures = 0,
  });

  /// The user setting is on.
  final bool enabled;

  /// The helper-based Kill Switch can be used on this build.
  final bool supported;

  final KillSwitchPhase phase;
  final KillSwitchStatus status;
  final bool busy;
  final String? error;

  /// Consecutive failed connectivity probes.
  final int failures;

  bool get isLockedDown => phase == KillSwitchPhase.lockedDown;
}

/// Everything the manager needs to know about the outside world.
///
/// Reading it through a function keeps the manager free of widget/provider
/// dependencies, so the state machine can be unit-tested.
class KillSwitchEnvironment {
  const KillSwitchEnvironment({
    required this.isSupported,
    required this.settings,
    required this.isProxyRunning,
    required this.isTunConfigured,
    required this.isTunEnabled,
    required this.isCoreRestarting,
    required this.isExiting,
    required this.mode,
    required this.mixedPort,
    required this.tunDevice,
    required this.testUrl,
    required this.corePath,
    required this.guiPath,
    required this.proxyPorts,
  });

  /// Windows with the helper service available.
  final bool isSupported;

  final VpnProps settings;

  /// The proxy listeners are started.
  final bool isProxyRunning;

  /// TUN mode is turned on in the configuration.
  final bool isTunConfigured;

  /// TUN mode is actually running.
  final bool isTunEnabled;

  final bool isCoreRestarting;
  final bool isExiting;
  final Mode mode;
  final int mixedPort;
  final String tunDevice;
  final String testUrl;
  final String corePath;
  final String guiPath;
  final List<int> proxyPorts;
}

/// Transport used to talk to the helper service.
abstract class KillSwitchBackend {
  Future<KillSwitchStatus> enable({
    required String corePath,
    required String? tunInterface,
    required bool allowLan,
    required bool strictMode,
    required String guiPath,
    required List<int> proxyPorts,
    required bool lockdown,
  });

  Future<KillSwitchStatus> disable();

  Future<KillSwitchStatus> setLockdown(bool enabled);

  Future<KillSwitchStatus> updateTun(String? tunInterface);

  Future<KillSwitchStatus> status();

  Future<KillSwitchStatus> reset();
}

class HelperKillSwitchBackend implements KillSwitchBackend {
  const HelperKillSwitchBackend();

  @override
  Future<KillSwitchStatus> enable({
    required String corePath,
    required String? tunInterface,
    required bool allowLan,
    required bool strictMode,
    required String guiPath,
    required List<int> proxyPorts,
    required bool lockdown,
  }) {
    return helperClient.enableKillSwitch(
      corePath: corePath,
      tunInterface: tunInterface,
      allowLan: allowLan,
      strictMode: strictMode,
      guiPath: guiPath,
      proxyPorts: proxyPorts,
      lockdown: lockdown,
    );
  }

  @override
  Future<KillSwitchStatus> disable() => helperClient.disableKillSwitch();

  @override
  Future<KillSwitchStatus> setLockdown(bool enabled) =>
      helperClient.setKillSwitchLockdown(enabled);

  @override
  Future<KillSwitchStatus> updateTun(String? tunInterface) =>
      helperClient.updateKillSwitchTun(tunInterface);

  @override
  Future<KillSwitchStatus> status() => helperClient.getKillSwitchStatus();

  @override
  Future<KillSwitchStatus> reset() => helperClient.resetKillSwitch();
}

/// Default environment: the live app state.
KillSwitchEnvironment readKillSwitchEnvironment() {
  final config = globalState.config;
  final patch = config.patchClashConfig;
  bool readFlag(bool Function() reader) {
    try {
      return reader();
    } catch (_) {
      return false;
    }
  }

  final ref = globalState.appController.ref;
  return KillSwitchEnvironment(
    isSupported: system.isWindows && (windows?.usesHelper ?? false),
    settings: config.vpnProps,
    isProxyRunning: globalState.isStart,
    isTunConfigured: patch.tun.enable,
    isTunEnabled: readFlag(() => ref.read(realTunEnableProvider)),
    isCoreRestarting: readFlag(() => ref.read(isRestartingCoreProvider)),
    isExiting: globalState.isExiting,
    mode: patch.mode,
    mixedPort: patch.mixedPort,
    tunDevice: patch.tun.device,
    testUrl: config.appSetting.testUrl,
    corePath: appPath.corePath,
    guiPath: Platform.resolvedExecutable,
    proxyPorts: [
      patch.mixedPort,
      patch.socksPort,
      patch.port,
      patch.redirPort,
      patch.tproxyPort,
    ].where((port) => port > 0).toList(growable: false),
  );
}

/// Send a request through the local Mihomo proxy port and report whether the
/// upstream answered.
///
/// Any transport error, timeout or 4xx/5xx answer counts as a failure: the
/// probe must fail when the proxy cannot reach the internet, whatever the
/// reason.
Future<bool> probeThroughProxy({
  required int port,
  required String url,
  required Duration timeout,
}) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme || port <= 0) {
    // Nothing to probe against: never cut the connection on a guess.
    return true;
  }
  final client = HttpClient()..connectionTimeout = timeout;
  client.findProxy = (_) => 'PROXY 127.0.0.1:$port';
  HttpClientRequest? request;
  try {
    request = await client.getUrl(uri).timeout(timeout);
    request.followRedirects = false;
    final response = await request.close().timeout(timeout);
    // A proxy (or upstream) can send response headers and then stall the body.
    // Bound the drain as well and abort the request on timeout so the socket
    // cannot keep this probe (and the watchdog's `_probing` flag) busy.
    await response.drain<void>().timeout(timeout);
    return response.statusCode >= 200 && response.statusCode < 400;
  } catch (e, stackTrace) {
    request?.abort(e, stackTrace);
    return false;
  } finally {
    client.close(force: true);
  }
}

/// Owns the Kill Switch lifecycle and the upstream connectivity watchdog.
///
/// Guarantees:
/// * the guard is armed before the proxy/TUN starts, so there is no startup
///   leak window;
/// * it stays armed across core restarts, config reloads and node switches
///   (the TUN adapter is simply re-bound afterwards);
/// * an intentional disconnect or app exit disarms it cleanly, unless Strict
///   Mode keeps the persistent rules in place;
/// * when the upstream proxy is confirmed dead, lockdown cuts application
///   traffic off and releases automatically once the proxy is healthy again.
class KillSwitchManager {
  KillSwitchManager({
    KillSwitchBackend? backend,
    KillSwitchEnvironment Function()? environment,
    this.probe,
    Future<bool> Function()? ensureHelper,
    Future<bool> Function()? helperHealthy,
    this.watchdogInterval = defaultWatchdogInterval,
    this.healthCheckInterval = defaultHealthCheckInterval,
    this.failureThreshold = defaultFailureThreshold,
    this.recoveryThreshold = defaultRecoveryThreshold,
    this.probeTimeout = defaultProbeTimeout,
    this.startGrace = defaultStartGrace,
    List<Duration>? tunBindDelays,
  }) : _backend = backend ?? const HelperKillSwitchBackend(),
       _environment = environment ?? readKillSwitchEnvironment,
       _ensureHelper = ensureHelper ?? _registerHelperService,
       _helperHealthy = helperHealthy ?? _isHelperHealthy,
       _tunBindDelays = tunBindDelays ?? defaultTunBindDelays;

  /// How often the watchdog checks the upstream proxy.
  static const defaultWatchdogInterval = Duration(seconds: 5);

  /// Consecutive failed probes before lockdown engages.
  static const defaultFailureThreshold = 3;

  /// Consecutive successful probes before lockdown is released.
  static const defaultRecoveryThreshold = 2;

  static const defaultProbeTimeout = Duration(seconds: 5);

  /// Quiet period after (re)arming or a network change before probing.
  static const defaultStartGrace = Duration(seconds: 8);

  /// How often the installed rules are verified against the helper.
  ///
  /// In standard mode a helper crash makes the kernel purge the dynamic
  /// filters; this check notices the loss and silently re-arms.
  static const defaultHealthCheckInterval = Duration(seconds: 30);

  /// The Wintun adapter can appear a little after the core reports TUN as
  /// enabled, so the re-bind is retried with a growing delay.
  static const defaultTunBindDelays = [
    Duration.zero,
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  final KillSwitchBackend _backend;
  final KillSwitchEnvironment Function() _environment;

  /// Connectivity probe; defaults to a request through the local proxy port.
  final Future<bool> Function()? probe;
  final Future<bool> Function() _ensureHelper;
  final Future<bool> Function() _helperHealthy;

  final Duration watchdogInterval;
  final Duration healthCheckInterval;
  final int failureThreshold;
  final int recoveryThreshold;
  final Duration probeTimeout;
  final Duration startGrace;
  final List<Duration> _tunBindDelays;

  final ValueNotifier<KillSwitchSnapshot> snapshot = ValueNotifier(
    const KillSwitchSnapshot(
      enabled: false,
      supported: false,
      phase: KillSwitchPhase.inactive,
    ),
  );

  final Lock _lock = Lock(reentrant: true);

  /// Standard mode only: the guard is armed while the proxy is (about to be)
  /// running, and disarmed after an intentional disconnect or app exit.
  bool _suspended = true;

  bool _armed = false;
  bool _lockdown = false;

  /// The guard should still be installed, but the helper was unavailable on
  /// the last non-interactive attempt. Keeps the watchdog retrying without
  /// prompting for elevation.
  bool _retry = false;

  bool _busy = false;
  String? _error;
  int _failures = 0;
  int _successes = 0;
  DateTime? _graceUntil;
  DateTime _nextHealthCheck = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _watchdog;
  bool _probing = false;
  KillSwitchStatus _status = KillSwitchStatus.unsupported;

  bool get isSupported => _environment().isSupported;

  /// Bring the manager in line with the settings and the app state.
  Future<void> sync() => _lock.synchronized(() => _syncInner());

  /// Called once at app start, before the proxy is started.
  Future<void> initialize() async {
    final env = _environment();
    _publish();
    if (!env.isSupported) {
      return;
    }
    await _reconcileStaleRules(env);
    // Strict Mode keeps its persistent rules across restarts, so refresh them
    // with the current configuration right away. In standard mode the guard
    // waits for the proxy: `beforeStart` arms it before the core starts.
    if (env.settings.killSwitchEnabled &&
        (env.settings.killSwitchStrictMode || env.isProxyRunning)) {
      _suspended = false;
      await sync();
    }
  }

  /// User-facing preflight for turning the Kill Switch on.
  ///
  /// Returns `false` when the toggle must stay off: the helper service is not
  /// available, its installation was declined, or TUN mode is off and the user
  /// chose not to enable it.
  Future<bool> prepareEnable() async {
    final env = _environment();
    if (!env.isSupported) {
      _notify(appLocalizations.killSwitchHelperUnavailable);
      return false;
    }
    if (!await _ensureHelper()) {
      _notify(appLocalizations.killSwitchHelperInstallFailed);
      return false;
    }
    if (!env.isTunConfigured) {
      final confirmed = await globalState.showMessage(
        title: appLocalizations.killSwitchRequireTun,
        message: TextSpan(text: appLocalizations.killSwitchRequireTunDesc),
      );
      if (confirmed != true) {
        return false;
      }
      globalState.appController.updateTun();
    }
    _suspended = false;
    return true;
  }

  /// Called before the proxy/TUN is started: arm first, start second.
  Future<void> beforeStart() async {
    _suspended = false;
    await sync();
  }

  /// Called when the user intentionally disconnects.
  Future<void> onIntentionalStop() async {
    final env = _environment();
    if (!env.settings.killSwitchEnabled) {
      return;
    }
    if (env.settings.killSwitchStrictMode) {
      if (_armed) {
        _notify(appLocalizations.killSwitchStrictActiveTip);
      }
      return;
    }
    _suspended = true;
    await sync();
  }

  /// Warn before a user-initiated exit that Strict Mode keeps blocking the
  /// network afterwards. Returns `false` when the user cancels the exit.
  Future<bool> confirmExit() async {
    final env = _environment();
    if (!env.isSupported ||
        !_armed ||
        !env.settings.killSwitchEnabled ||
        !env.settings.killSwitchStrictMode) {
      return true;
    }
    final confirmed = await globalState.showMessage(
      title: appLocalizations.killSwitchStrictExitTitle,
      message: TextSpan(text: appLocalizations.killSwitchStrictExitDesc),
    );
    return confirmed == true;
  }

  /// Called while the app is exiting.
  Future<void> onExit() async {
    _stopWatchdog();
    final env = _environment();
    if (!env.isSupported || !_armed) {
      return;
    }
    if (env.settings.killSwitchStrictMode) {
      // Persistent rules stay: that is the point of Strict Mode.
      return;
    }
    try {
      _status = await _backend.disable().timeout(const Duration(seconds: 2));
      _error = null;
    } catch (e) {
      commonPrint.warn('Kill Switch teardown failed: $e', module: _module);
    }
    _armed = false;
    _lockdown = false;
    _retry = false;
    _failures = 0;
    _successes = 0;
    _publish();
  }

  /// Called after the core came back (restart, TUN enable): the Wintun
  /// adapter is recreated with a new interface LUID, so the permit has to be
  /// re-bound. Retries a few times because the adapter can appear a little
  /// after the core reports TUN as enabled.
  Future<void> onCoreRestarted() async {
    final env = _environment();
    if (!env.isSupported || !_armed) {
      return;
    }
    await _lock.synchronized(() async {
      for (final delay in _tunBindDelays) {
        if (delay > Duration.zero) {
          await Future.delayed(delay);
        }
        if (!_armed || _environment().isExiting) {
          return;
        }
        try {
          _status = await _backend.updateTun(_environment().tunDevice);
          _error = null;
        } catch (e) {
          _error = _describe(e);
          commonPrint.warn('TUN rebind failed: $e', module: _module);
        }
        if (_status.tunBound) {
          break;
        }
      }
      _failures = 0;
      _successes = 0;
      _graceUntil = DateTime.now().add(startGrace);
      _updateWatchdog(_environment());
      _publish();
    });
  }

  /// A network change gives the proxy a moment to re-establish itself.
  void onNetworkChanged() {
    _failures = 0;
    _successes = 0;
    _graceUntil = DateTime.now().add(startGrace);
  }

  /// Emergency recovery: remove every Bettbox WFP rule.
  ///
  /// Returns `true` only when the helper confirmed that no Bettbox rules
  /// remain. On failure the previous armed/lockdown state is preserved so the
  /// UI cannot report success and the next sync/watchdog can retry.
  Future<bool> reset() async {
    return _lock.synchronized(() async {
      _stopWatchdog();
      final env = _environment();
      if (!env.isSupported) {
        return false;
      }
      _busy = true;
      _publish();
      try {
        _status = await _backend.reset();
        _error = null;
        _armed = false;
        _lockdown = false;
        _retry = false;
        _failures = 0;
        _successes = 0;
        _suspended = true;
        commonPrint.log('Kill Switch reset', module: _module);
        return true;
      } catch (e) {
        _error = _describe(e);
        _retry = true;
        commonPrint.error('Kill Switch reset failed: $e', module: _module);
        _updateWatchdog(env);
        return false;
      } finally {
        _busy = false;
        _publish();
      }
    });
  }

  /// Lift the auto-cutoff lockdown while keeping the guard armed.
  ///
  /// Lockdown revokes the core's unrestricted outbound permit, so the core
  /// cannot open new upstream connections while it is in force. The Reconnect
  /// action releases the lockdown first so the core can retry; the watchdog
  /// locks down again if the upstream is still dead.
  Future<void> releaseLockdown() async {
    await _lock.synchronized(() async {
      if (!_armed || !_lockdown) {
        return;
      }
      await _setLockdown(false, report: false);
      if (!_lockdown) {
        _failures = 0;
        _successes = 0;
        _graceUntil = DateTime.now().add(startGrace);
      }
      _publish();
    });
  }

  /// Run the watchdog once. Exposed for tests; the periodic timer calls it.
  Future<void> runWatchdogTick() async {
    if (_probing) {
      return;
    }
    final env = _environment();
    final now = DateTime.now();
    final verifyDue =
        !now.isBefore(_nextHealthCheck) &&
        _guardWanted(env) &&
        !env.isExiting &&
        (_armed || _retry);
    if (!_shouldProbe(env) && !verifyDue) {
      return;
    }
    _probing = true;
    try {
      if (_shouldProbe(env)) {
        final healthy =
            await (probe?.call() ??
                probeThroughProxy(
                  port: env.mixedPort,
                  url: env.testUrl,
                  timeout: probeTimeout,
                ));
        if (healthy) {
          await _onProbeSuccess();
        } else {
          await _onProbeFailure();
        }
      }
      final checkNow = DateTime.now();
      if (!checkNow.isBefore(_nextHealthCheck) &&
          _guardWanted(env) &&
          !env.isExiting &&
          (_armed || _retry)) {
        _nextHealthCheck = checkNow.add(healthCheckInterval);
        await _verifyStillArmed();
      }
    } catch (e) {
      commonPrint.debug('Watchdog tick failed: $e', module: _module);
    } finally {
      _probing = false;
      _publish();
    }
  }

  void dispose() {
    _stopWatchdog();
    snapshot.dispose();
  }

  // ---- internals ----------------------------------------------------------

  Future<void> _syncInner({bool interactive = true}) async {
    final env = _environment();
    if (!env.isSupported) {
      _armed = false;
      _lockdown = false;
      _retry = false;
      _stopWatchdog();
      _publish();
      return;
    }

    final settings = env.settings;
    final desired =
        settings.killSwitchEnabled &&
        (settings.killSwitchStrictMode || (env.isTunConfigured && !_suspended));
    if (!desired) {
      await _disarmInner();
      return;
    }

    final helperReady = interactive
        ? await _ensureHelper()
        : await _helperHealthy();
    if (!helperReady) {
      if (interactive) {
        _error = appLocalizations.killSwitchHelperInstallFailed;
        if (settings.killSwitchStrictMode) {
          // Strict Mode rules are persistent and may still be active in the
          // kernel even though the helper cannot be reached. Keep the uncertain
          // state (and `_retry`) so a later disable() removes them once the
          // helper is back, instead of skipping it as inactive.
          _retry = true;
          _updateWatchdog(env);
        } else {
          _armed = false;
          _lockdown = false;
          _retry = false;
          _stopWatchdog();
        }
        _publish();
        _notify(_error!);
        return;
      }
      // A periodic check must not cancel the watchdog while the helper is
      // restarting. Standard-mode filters are dynamic and vanish with the
      // service; Strict Mode filters are persistent and may still be active,
      // so keep the uncertain armed/lockdown state (and `_retry`) so a later
      // disable() actually removes them instead of being skipped as inactive.
      if (!settings.killSwitchStrictMode) {
        _armed = false;
        _lockdown = false;
      }
      _retry = true;
      _error = appLocalizations.killSwitchRulesLost;
      _updateWatchdog(env);
      _publish();
      return;
    }
    await _armInner(env);
    if (!interactive && !_armed) {
      _retry = true;
      _updateWatchdog(env);
      _publish();
    }
  }

  Future<void> _armInner(KillSwitchEnvironment env) async {
    final settings = env.settings;
    _busy = true;
    _publish();
    try {
      _status = await _backend.enable(
        corePath: env.corePath,
        tunInterface: env.tunDevice,
        allowLan: settings.killSwitchAllowLan,
        strictMode: settings.killSwitchStrictMode,
        guiPath: env.guiPath,
        proxyPorts: env.proxyPorts,
        // A re-arm (core restart) must not silently lift an active lockdown.
        lockdown: _lockdown && settings.killSwitchAutoCutoff,
      );
      _armed = _status.active;
      _lockdown = _status.lockdown;
      _retry = false;
      _error = null;
      _failures = 0;
      _successes = 0;
      _graceUntil = DateTime.now().add(startGrace);
      commonPrint.log(
        'Kill Switch armed (${_status.mode}, ${_status.filterCount} filters, '
        'tun bound: ${_status.tunBound})',
        module: _module,
      );
    } catch (e) {
      _error = _describe(e);
      commonPrint.error('Kill Switch arm failed: $e', module: _module);
      // The helper applies policies atomically, so a failed re-arm leaves the
      // previous one in place: report what is really installed.
      await _reconcileWithHelper();
      _notify('${appLocalizations.killSwitchArmFailed} $_error');
    } finally {
      _busy = false;
      _updateWatchdog(_environment());
      _publish();
    }
  }

  Future<void> _disarmInner() async {
    _stopWatchdog();
    if (!_armed && !_retry) {
      _lockdown = false;
      _failures = 0;
      _successes = 0;
      _publish();
      return;
    }
    _busy = true;
    _publish();
    try {
      _status = await _backend.disable();
      _armed = false;
      _lockdown = false;
      _retry = false;
      _failures = 0;
      _successes = 0;
      _error = null;
      commonPrint.log('Kill Switch disarmed', module: _module);
    } catch (e) {
      _error = _describe(e);
      commonPrint.error('Kill Switch disarm failed: $e', module: _module);
      // The helper may have removed the filters before the reply was lost, or
      // may still have them installed. Only clear the pending/mounted state
      // once the helper confirms what is really in the kernel; otherwise keep
      // `_armed`/`_retry` so the next sync retries disable() instead of
      // skipping it as inactive.
      if (await _reconcileWithHelper()) {
        _retry = false;
        if (!_armed) {
          _lockdown = false;
          _failures = 0;
          _successes = 0;
          _error = null;
        }
      }
    } finally {
      _busy = false;
      _publish();
    }
  }

  /// Adopt the helper's view of the kernel as the truth.
  Future<bool> _reconcileWithHelper() async {
    try {
      _status = await _backend.status();
      _armed = _status.active;
      _lockdown = _status.lockdown;
      return true;
    } catch (e) {
      // The helper is unreachable: keep the previous view instead of assuming
      // the guard is gone, and report that the status could not be confirmed.
      commonPrint.debug('Kill Switch status unavailable: $e', module: _module);
      return false;
    }
  }

  Future<void> _reconcileStaleRules(KillSwitchEnvironment env) async {
    try {
      _status = await _backend.status();
      if (!env.settings.killSwitchEnabled && _status.filterCount > 0) {
        commonPrint.log(
          'Removing ${_status.filterCount} stale Kill Switch filter(s)',
          module: _module,
        );
        _status = await _backend.reset();
      }
    } catch (e) {
      commonPrint.debug('Kill Switch status unavailable: $e', module: _module);
    }
  }

  /// Detect rules that vanished behind the manager's back (helper restart in
  /// standard mode) and restore them without prompting for elevation.
  Future<void> _verifyStillArmed() async {
    final wasArmed = _armed;
    if (!_armed && !_retry) {
      return;
    }
    final env = _environment();
    if (!_guardWanted(env) || env.isExiting) {
      return;
    }
    if (_armed) {
      if (!await _reconcileWithHelper()) {
        // The helper is restarting or unreachable. Standard-mode filters are
        // dynamic and vanish with it, but keep the watchdog alive so a later
        // tick re-arms as soon as the service answers again. Strict Mode
        // filters are persistent: keep the uncertain armed/lockdown state so
        // a later disable() still removes them once the helper returns.
        if (!env.settings.killSwitchStrictMode) {
          _armed = false;
          _lockdown = false;
        }
        _retry = true;
        _error = appLocalizations.killSwitchRulesLost;
        _updateWatchdog(env);
        return;
      }
      if (_armed) {
        _retry = false;
        _error = null;
        return;
      }
    }
    commonPrint.warn(
      'Kill Switch rules are gone, attempting to re-arm',
      module: _module,
    );
    _suspended = false;
    _retry = true;
    await _syncInner(interactive: false);
    if (!_armed && wasArmed) {
      _notify(appLocalizations.killSwitchRulesLost);
    }
  }

  bool _shouldProbe(KillSwitchEnvironment env) {
    if (!_armed || !env.settings.killSwitchAutoCutoff) {
      return false;
    }
    if (!env.isProxyRunning ||
        !env.isTunEnabled ||
        env.isCoreRestarting ||
        env.isExiting) {
      return false;
    }
    // In direct mode there is no upstream proxy that could die.
    if (env.mode == Mode.direct || env.mixedPort <= 0) {
      return false;
    }
    final graceUntil = _graceUntil;
    return graceUntil == null || !DateTime.now().isBefore(graceUntil);
  }

  Future<void> _onProbeSuccess() async {
    _failures = 0;
    _successes++;
    if (_lockdown && _successes >= recoveryThreshold) {
      await _setLockdown(false);
    }
  }

  Future<void> _onProbeFailure() async {
    _successes = 0;
    _failures++;
    if (!_lockdown && _failures >= failureThreshold) {
      await _setLockdown(true);
    }
  }

  Future<void> _setLockdown(bool enabled, {bool report = true}) async {
    try {
      _status = await _backend.setLockdown(enabled);
      _lockdown = _status.lockdown;
      _error = null;
    } catch (e) {
      _error = _describe(e);
      commonPrint.error('Lockdown change failed: $e', module: _module);
      return;
    }
    if (!report) {
      return;
    }
    if (_lockdown) {
      commonPrint.warn(
        'Upstream proxy unreachable, Kill Switch lockdown engaged',
        module: _module,
      );
      _notify(
        appLocalizations.killSwitchLockdownDesc,
        actionLabel: appLocalizations.killSwitchReconnect,
        onAction: killSwitchReconnect,
      );
    } else {
      commonPrint.log(
        'Proxy healthy again, lockdown released',
        module: _module,
      );
      _notify(appLocalizations.killSwitchLockdownReleased);
    }
  }

  /// Whether the settings and app state call for the guard to be active.
  bool _guardWanted(KillSwitchEnvironment env) {
    return env.isSupported &&
        env.settings.killSwitchEnabled &&
        (env.settings.killSwitchStrictMode ||
            (env.isTunConfigured && !_suspended));
  }

  void _updateWatchdog(KillSwitchEnvironment env) {
    // The timer runs while the guard is armed, or while a failed re-arm is
    // waiting for the helper to come back. Every tick re-checks whether
    // probing makes sense (proxy started, TUN up, not restarting) and
    // periodically verifies that the rules are still installed.
    final shouldRun = !env.isExiting && _guardWanted(env) && (_armed || _retry);
    if (!shouldRun) {
      _stopWatchdog();
      return;
    }
    _watchdog ??= Timer.periodic(
      watchdogInterval,
      (_) => unawaited(runWatchdogTick()),
    );
  }

  @visibleForTesting
  bool get watchdogRunning => _watchdog != null;

  void _stopWatchdog() {
    _watchdog?.cancel();
    _watchdog = null;
  }

  void _notify(String text, {String? actionLabel, VoidCallback? onAction}) {
    if (globalState.isExiting) {
      return;
    }
    try {
      globalState.showNotifier(
        text,
        actionLabel: actionLabel,
        onAction: onAction,
      );
    } catch (_) {
      // The UI is not ready yet; the banner still shows the state.
    }
  }

  KillSwitchPhase get _phase {
    if (!_armed) {
      return KillSwitchPhase.inactive;
    }
    return _lockdown ? KillSwitchPhase.lockedDown : KillSwitchPhase.armed;
  }

  void _publish() {
    final env = _environment();
    snapshot.value = KillSwitchSnapshot(
      enabled: env.settings.killSwitchEnabled,
      supported: env.isSupported,
      phase: _phase,
      status: _status,
      busy: _busy,
      error: _error,
      failures: _failures,
    );
  }

  static String _describe(Object error) {
    if (error is HelperRpcException) {
      return error.message;
    }
    return error.toString();
  }

  static Future<bool> _isHelperHealthy() async {
    try {
      return await windows?.isHelperHealthy() ?? false;
    } catch (e) {
      commonPrint.debug('Helper health check failed: $e', module: _module);
      return false;
    }
  }

  static Future<bool> _registerHelperService() async {
    try {
      if (await _isHelperHealthy()) {
        return true;
      }
      // Existing installation flow: UAC prompt that registers and starts the
      // helper service.
      final code = await system.authorizeCore();
      return code == AuthorizeCode.success || code == AuthorizeCode.none;
    } catch (e) {
      commonPrint.warn('Helper service unavailable: $e', module: _module);
      return false;
    }
  }
}

/// One-click recovery from lockdown: restart the core so it re-establishes
/// the upstream tunnel. The lockdown is released first because it removes the
/// core's outbound permit; the watchdog re-engages it if the upstream is still
/// unreachable.
Future<void> killSwitchReconnect() async {
  await killSwitchManager.releaseLockdown();
  try {
    await globalState.appController.restartCore();
  } catch (e) {
    commonPrint.error('Reconnect failed: $e', module: _module);
  }
}

final killSwitchManager = KillSwitchManager();
