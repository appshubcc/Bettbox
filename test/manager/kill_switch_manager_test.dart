import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/helper/helper.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/manager/kill_switch_manager.dart';
import 'package:bett_box/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeBackend implements KillSwitchBackend {
  final List<String> calls = [];
  final List<Map<String, Object?>> enableArgs = [];

  bool active = false;
  bool lockdown = false;
  bool tunBound = true;
  String mode = 'none';

  /// Fails every call (helper unreachable).
  Object? error;

  /// Fails only `enable`, like a WFP error inside the helper.
  Object? enableError;

  /// Fails only `disable`.
  Object? disableError;

  /// When true, a failing `disable` still removed the rules first, like a
  /// reply lost after the helper applied the removal.
  bool disableApplied = false;

  int get enableCount => calls.where((call) => call == 'enable').length;
  int get disableCount => calls.where((call) => call == 'disable').length;
  int get resetCount => calls.where((call) => call == 'reset').length;
  int get lockdownCount => calls.where((call) => call == 'lockdown').length;
  int get updateTunCount => calls.where((call) => call == 'updateTun').length;

  KillSwitchStatus get current => KillSwitchStatus(
    supported: true,
    active: active,
    mode: mode,
    lockdown: lockdown,
    filterCount: active ? 48 : 0,
    tunBound: tunBound,
  );

  Future<KillSwitchStatus> _run(
    String name,
    KillSwitchStatus Function() next,
  ) async {
    calls.add(name);
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return next();
  }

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
    enableArgs.add({
      'corePath': corePath,
      'tunInterface': tunInterface,
      'allowLan': allowLan,
      'strictMode': strictMode,
      'guiPath': guiPath,
      'proxyPorts': proxyPorts,
      'lockdown': lockdown,
    });
    final failure = enableError;
    if (failure != null) {
      calls.add('enable');
      throw failure;
    }
    return _run('enable', () {
      active = true;
      this.lockdown = lockdown;
      mode = strictMode ? 'strict' : 'standard';
      return current;
    });
  }

  @override
  Future<KillSwitchStatus> disable() async {
    final failure = disableError;
    if (failure != null) {
      calls.add('disable');
      if (disableApplied) {
        active = false;
        lockdown = false;
        mode = 'none';
      }
      throw failure;
    }
    return _run('disable', () {
      active = false;
      lockdown = false;
      mode = 'none';
      return current;
    });
  }

  @override
  Future<KillSwitchStatus> setLockdown(bool enabled) => _run('lockdown', () {
    lockdown = enabled;
    return current;
  });

  @override
  Future<KillSwitchStatus> updateTun(String? tunInterface) =>
      _run('updateTun', () => current);

  @override
  Future<KillSwitchStatus> status() => _run('status', () => current);

  @override
  Future<KillSwitchStatus> reset() => _run('reset', () {
    active = false;
    lockdown = false;
    mode = 'none';
    return current;
  });
}

class FakeEnvironment {
  VpnProps settings = const VpnProps(killSwitchEnabled: true);
  bool supported = true;
  bool proxyRunning = true;
  bool tunConfigured = true;
  bool tunEnabled = true;
  bool coreRestarting = false;
  bool exiting = false;
  Mode mode = Mode.rule;
  int mixedPort = 7890;
  String tunDevice = 'Bettbox';

  KillSwitchEnvironment read() => KillSwitchEnvironment(
    isSupported: supported,
    settings: settings,
    isProxyRunning: proxyRunning,
    isTunConfigured: tunConfigured,
    isTunEnabled: tunEnabled,
    isCoreRestarting: coreRestarting,
    isExiting: exiting,
    mode: mode,
    mixedPort: mixedPort,
    tunDevice: tunDevice,
    testUrl: 'http://example.com/generate_204',
    corePath: r'C:\Bettbox\BettboxCore.exe',
    guiPath: r'C:\Bettbox\Bettbox.exe',
    proxyPorts: const [7890, 7891],
  );
}

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  late FakeBackend backend;
  late FakeEnvironment env;
  late bool healthy;
  late bool helperHealthy;
  late KillSwitchManager manager;

  KillSwitchManager build({
    int failureThreshold = 3,
    int recoveryThreshold = 2,
    bool helperReady = true,
    Duration healthCheckInterval = KillSwitchManager.defaultHealthCheckInterval,
  }) {
    return KillSwitchManager(
      backend: backend,
      environment: env.read,
      probe: () async => healthy,
      ensureHelper: () async => helperReady,
      helperHealthy: () async => helperHealthy,
      failureThreshold: failureThreshold,
      recoveryThreshold: recoveryThreshold,
      healthCheckInterval: healthCheckInterval,
      startGrace: Duration.zero,
      tunBindDelays: const [Duration.zero],
    );
  }

  setUp(() {
    backend = FakeBackend();
    env = FakeEnvironment();
    healthy = true;
    helperHealthy = true;
    manager = build();
  });

  tearDown(() => manager.dispose());

  group('lifecycle', () {
    test(
      'arms before the proxy starts and forwards the configuration',
      () async {
        env.settings = const VpnProps(
          killSwitchEnabled: true,
          killSwitchAllowLan: false,
          killSwitchStrictMode: false,
        );

        await manager.beforeStart();

        expect(backend.enableCount, 1);
        expect(backend.active, isTrue);
        expect(backend.enableArgs.single, {
          'corePath': r'C:\Bettbox\BettboxCore.exe',
          'tunInterface': 'Bettbox',
          'allowLan': false,
          'strictMode': false,
          'guiPath': r'C:\Bettbox\Bettbox.exe',
          'proxyPorts': [7890, 7891],
          'lockdown': false,
        });
        final snapshot = manager.snapshot.value;
        expect(snapshot.phase, KillSwitchPhase.armed);
        expect(snapshot.enabled, isTrue);
        expect(snapshot.supported, isTrue);
        expect(snapshot.error, isNull);
      },
    );

    test('standard mode waits for the proxy before arming', () async {
      env.proxyRunning = false;

      await manager.initialize();

      expect(backend.enableCount, 0);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
    });

    test('strict mode arms at startup and survives stop and exit', () async {
      env.settings = const VpnProps(
        killSwitchEnabled: true,
        killSwitchStrictMode: true,
      );
      env.proxyRunning = false;

      await manager.initialize();
      expect(backend.active, isTrue);
      expect(backend.mode, 'strict');

      await manager.onIntentionalStop();
      await manager.onExit();

      expect(backend.active, isTrue);
      expect(backend.disableCount, 0);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
    });

    test('intentional stop and exit disarm in standard mode', () async {
      await manager.beforeStart();
      expect(backend.active, isTrue);

      await manager.onIntentionalStop();
      expect(backend.active, isFalse);
      expect(backend.disableCount, 1);

      await manager.beforeStart();
      expect(backend.active, isTrue);

      await manager.onExit();
      expect(backend.active, isFalse);
      expect(backend.disableCount, 2);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
    });

    test('turning the setting off removes the rules', () async {
      await manager.beforeStart();

      env.settings = const VpnProps();
      await manager.sync();

      expect(backend.active, isFalse);
      expect(manager.snapshot.value.enabled, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
    });

    test('TUN turned off disarms in standard mode', () async {
      await manager.beforeStart();

      env.tunConfigured = false;
      await manager.sync();

      expect(backend.active, isFalse);
    });

    test('unsupported builds stay inert', () async {
      env.supported = false;

      await manager.initialize();
      await manager.beforeStart();
      await manager.sync();
      await manager.runWatchdogTick();
      await manager.onCoreRestarted();
      expect(await manager.reset(), isFalse);

      expect(backend.calls, isEmpty);
      expect(manager.snapshot.value.supported, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
    });

    test(
      'a helper that cannot be started leaves the guard off with an error',
      () async {
        manager = build(helperReady: false);

        await manager.beforeStart();

        expect(backend.enableCount, 0);
        expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
        expect(manager.snapshot.value.error, isNotNull);
      },
    );

    test(
      'a failed re-arm reports the policy that is really installed',
      () async {
        await manager.beforeStart();
        backend.enableError = const HelperRpcException(
          'KILLSWITCH_ENABLE_FAILED',
          'FwpmFilterAdd0 failed',
        );

        await manager.sync();

        // The helper applies policies atomically: the previous one is still in
        // the kernel, and the manager says so instead of pretending to be off.
        expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
        expect(manager.snapshot.value.error, 'FwpmFilterAdd0 failed');

        backend.enableError = null;
        await manager.sync();
        expect(manager.snapshot.value.error, isNull);
      },
    );

    test(
      'an arm failure with an unreachable helper leaves the guard off',
      () async {
        backend.error = const HelperRpcException(
          'KILLSWITCH_ENABLE_FAILED',
          'FwpmEngineOpen0 failed',
        );

        await manager.beforeStart();

        expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
        expect(manager.snapshot.value.error, 'FwpmEngineOpen0 failed');
      },
    );

    test(
      'startup removes rules left behind while the setting was off',
      () async {
        backend.active = true;
        env.settings = const VpnProps();

        await manager.initialize();

        expect(backend.resetCount, 1);
        expect(backend.active, isFalse);
      },
    );

    test('lost rules are re-armed silently when the helper is back', () async {
      await manager.beforeStart();
      expect(backend.active, isTrue);

      // The helper restarted: the kernel purged its dynamic filters.
      backend.active = false;
      helperHealthy = true;
      await manager.runWatchdogTick();

      expect(backend.enableCount, 2);
      expect(backend.active, isTrue);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
      expect(manager.snapshot.value.error, isNull);
    });

    test('lost rules are reported when the helper is gone', () async {
      await manager.beforeStart();

      backend.active = false;
      helperHealthy = false;
      await manager.runWatchdogTick();

      expect(
        backend.enableCount,
        1,
        reason: 'no elevation prompt from a timer',
      );
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
      expect(
        manager.snapshot.value.error,
        appLocalizations.killSwitchRulesLost,
      );
      expect(manager.watchdogRunning, isTrue);
    });

    test(
      'keeps retrying after a periodic check finds the helper down',
      () async {
        manager = build(healthCheckInterval: Duration.zero);
        await manager.beforeStart();
        expect(manager.watchdogRunning, isTrue);

        // The helper restarts: both its status RPC and health check fail, and
        // the kernel purged the standard-mode dynamic filters.
        backend.active = false;
        helperHealthy = false;
        backend.error = const HelperRpcException(
          'KILLSWITCH_STATUS_FAILED',
          'helper unavailable',
        );
        await manager.runWatchdogTick();

        expect(
          backend.enableCount,
          1,
          reason: 'no elevation prompt from a timer',
        );
        expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
        expect(
          manager.snapshot.value.error,
          appLocalizations.killSwitchRulesLost,
        );
        expect(manager.watchdogRunning, isTrue);

        // Still down: the retry stays alive without prompting.
        await manager.runWatchdogTick();
        expect(backend.enableCount, 1);
        expect(manager.watchdogRunning, isTrue);

        // The service answers again: the next periodic check re-arms.
        backend.error = null;
        helperHealthy = true;
        await manager.runWatchdogTick();

        expect(backend.enableCount, 2);
        expect(backend.active, isTrue);
        expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
        expect(manager.snapshot.value.error, isNull);
      },
    );

    test('core restart rebinds the TUN adapter', () async {
      await manager.beforeStart();

      await manager.onCoreRestarted();

      expect(backend.updateTunCount, 1);
    });

    test('core restart retries until the adapter exists', () async {
      final retrying = KillSwitchManager(
        backend: backend,
        environment: env.read,
        probe: () async => healthy,
        ensureHelper: () async => true,
        helperHealthy: () async => true,
        startGrace: Duration.zero,
        tunBindDelays: const [Duration.zero, Duration.zero, Duration.zero],
      );
      addTearDown(retrying.dispose);
      await retrying.beforeStart();
      backend.tunBound = false;

      await retrying.onCoreRestarted();
      expect(backend.updateTunCount, 3);

      // The adapter shows up: the next re-bind succeeds on the first try.
      backend.tunBound = true;
      await retrying.onCoreRestarted();
      expect(backend.updateTunCount, 4);
    });

    test('emergency reset removes the rules and clears the state', () async {
      await manager.beforeStart();
      await manager.runWatchdogTick();

      expect(await manager.reset(), isTrue);

      expect(backend.resetCount, 1);
      expect(backend.active, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);

      // Nothing re-arms it until the proxy is started again.
      await manager.sync();
      expect(backend.enableCount, 1);
    });

    test('a failed reset reports failure and keeps the armed state', () async {
      await manager.beforeStart();
      backend.error = const HelperRpcException(
        'KILLSWITCH_RESET_FAILED',
        '2 filters remain',
      );

      expect(await manager.reset(), isFalse);

      expect(backend.resetCount, 1);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
      expect(manager.snapshot.value.error, '2 filters remain');
      expect(manager.watchdogRunning, isTrue);

      // With the setting off, a later sync retries removal once the helper
      // answers again instead of treating the guard as already disarmed.
      env.settings = const VpnProps();
      backend.error = null;
      await manager.sync();
      expect(backend.disableCount, 1);
      expect(backend.active, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
      expect(manager.snapshot.value.error, isNull);
    });

    test(
      'strict mode keeps persistent rules disarming after a helper outage',
      () async {
        env.settings = const VpnProps(
          killSwitchEnabled: true,
          killSwitchStrictMode: true,
        );
        await manager.beforeStart();
        expect(backend.active, isTrue);

        // The periodic health check cannot reach the helper while the
        // persistent strict-mode rules may still be installed in the kernel.
        backend.error = const HelperRpcException(
          'KILLSWITCH_STATUS_FAILED',
          'helper unavailable',
        );
        helperHealthy = false;
        await manager.runWatchdogTick();

        expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
        expect(
          manager.snapshot.value.error,
          appLocalizations.killSwitchRulesLost,
        );

        // Turning the setting off while the helper is still down must attempt
        // disable() and keep the state retryable instead of skipping it.
        env.settings = const VpnProps(killSwitchStrictMode: true);
        await manager.sync();
        expect(backend.disableCount, 1);
        expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
        expect(manager.snapshot.value.error, 'helper unavailable');

        // Once the helper answers again, the next sync removes the rules.
        backend.error = null;
        helperHealthy = true;
        await manager.sync();
        expect(backend.disableCount, 2);
        expect(backend.active, isFalse);
        expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
        expect(manager.snapshot.value.error, isNull);
      },
    );

    test(
      'strict mode stays retryable when the helper cannot be started',
      () async {
        env.settings = const VpnProps(
          killSwitchEnabled: true,
          killSwitchStrictMode: true,
        );
        manager = build(helperReady: false);
        backend.error = const HelperRpcException(
          'KILLSWITCH_STATUS_FAILED',
          'helper unavailable',
        );

        await manager.beforeStart();
        expect(backend.enableCount, 0);
        expect(manager.watchdogRunning, isTrue);
        expect(
          manager.snapshot.value.error,
          appLocalizations.killSwitchHelperInstallFailed,
        );

        // Turning the setting off while the helper is unreachable still tries
        // disable() and keeps retrying instead of skipping removal.
        env.settings = const VpnProps(killSwitchStrictMode: true);
        await manager.sync();
        expect(backend.disableCount, 1);
        expect(manager.snapshot.value.error, 'helper unavailable');

        backend.error = null;
        await manager.sync();
        expect(backend.disableCount, 2);
        expect(backend.active, isFalse);
        expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
        expect(manager.snapshot.value.error, isNull);
      },
    );

    test(
      'a pending disable retries after a standard-mode helper outage',
      () async {
        await manager.beforeStart();
        backend.active = false;
        backend.error = const HelperRpcException(
          'KILLSWITCH_STATUS_FAILED',
          'helper unavailable',
        );
        helperHealthy = false;
        await manager.runWatchdogTick();
        expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
        expect(manager.watchdogRunning, isTrue);

        env.settings = const VpnProps();
        backend.error = null;
        helperHealthy = true;
        await manager.sync();

        expect(backend.disableCount, 1);
        expect(manager.snapshot.value.error, isNull);
      },
    );

    test('keeps the armed state until disable succeeds', () async {
      env.settings = const VpnProps(
        killSwitchEnabled: true,
        killSwitchStrictMode: true,
      );
      await manager.beforeStart();
      expect(backend.active, isTrue);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);

      // Turning the setting off fails while the helper is unreachable.
      env.settings = const VpnProps();
      backend.error = const HelperRpcException(
        'KILLSWITCH_DISABLE_FAILED',
        'helper unavailable',
      );
      await manager.sync();

      expect(backend.disableCount, 1);
      expect(manager.snapshot.value.enabled, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
      expect(manager.snapshot.value.error, 'helper unavailable');

      // The next sync retries disable() instead of skipping it as !wasArmed.
      backend.error = null;
      await manager.sync();

      expect(backend.disableCount, 2);
      expect(backend.active, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
      expect(manager.snapshot.value.error, isNull);
    });

    test('adopts the helper status when a disable reply is lost', () async {
      await manager.beforeStart();
      env.settings = const VpnProps();
      backend.disableError = const HelperRpcException(
        'KILLSWITCH_DISABLE_FAILED',
        'connection reset',
      );
      backend.disableApplied = true;

      await manager.sync();

      expect(backend.disableCount, 1);
      expect(backend.active, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.inactive);
      expect(manager.snapshot.value.error, isNull);
    });
  });

  group('watchdog', () {
    test('locks down after consecutive failures and recovers', () async {
      healthy = false;
      await manager.beforeStart();

      await manager.runWatchdogTick();
      await manager.runWatchdogTick();
      expect(backend.lockdown, isFalse);
      expect(manager.snapshot.value.failures, 2);

      await manager.runWatchdogTick();
      expect(backend.lockdown, isTrue);
      expect(manager.snapshot.value.phase, KillSwitchPhase.lockedDown);

      healthy = true;
      await manager.runWatchdogTick();
      expect(backend.lockdown, isTrue, reason: 'one probe is not enough');

      await manager.runWatchdogTick();
      expect(backend.lockdown, isFalse);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
    });

    test('a successful probe resets the failure streak', () async {
      await manager.beforeStart();
      healthy = false;
      await manager.runWatchdogTick();
      await manager.runWatchdogTick();
      healthy = true;
      await manager.runWatchdogTick();
      healthy = false;
      await manager.runWatchdogTick();
      await manager.runWatchdogTick();

      expect(backend.lockdown, isFalse);
      expect(manager.snapshot.value.failures, 2);
    });

    test('does not probe when it cannot judge the upstream', () async {
      await manager.beforeStart();
      healthy = false;

      for (final mutate in [
        () => env.tunEnabled = false,
        () => env.proxyRunning = false,
        () => env.coreRestarting = true,
        () => env.exiting = true,
        () => env.mode = Mode.direct,
        () => env.mixedPort = 0,
        () => env.settings = const VpnProps(
          killSwitchEnabled: true,
          killSwitchAutoCutoff: false,
        ),
      ]) {
        mutate();
        await manager.runWatchdogTick();
      }

      expect(backend.lockdownCount, 0);
      expect(manager.snapshot.value.failures, 0);
    });

    test('re-arming keeps an active lockdown', () async {
      healthy = false;
      await manager.beforeStart();
      await manager.runWatchdogTick();
      await manager.runWatchdogTick();
      await manager.runWatchdogTick();
      expect(backend.lockdown, isTrue);

      // Core restart while locked down.
      await manager.beforeStart();

      expect(backend.enableCount, 2);
      expect(backend.enableArgs.last['lockdown'], isTrue);
      expect(backend.lockdown, isTrue);
      expect(backend.lockdownCount, 1, reason: 'no extra lockdown round trip');
    });

    test('turning auto-cutoff off releases the lockdown', () async {
      healthy = false;
      await manager.beforeStart();
      for (var i = 0; i < 3; i++) {
        await manager.runWatchdogTick();
      }
      expect(backend.lockdown, isTrue);

      env.settings = const VpnProps(
        killSwitchEnabled: true,
        killSwitchAutoCutoff: false,
      );
      await manager.sync();

      expect(backend.enableArgs.last['lockdown'], isFalse);
      expect(backend.lockdown, isFalse);
    });

    test('reconnect releases lockdown while keeping the guard armed', () async {
      healthy = false;
      await manager.beforeStart();
      for (var i = 0; i < 3; i++) {
        await manager.runWatchdogTick();
      }
      expect(backend.lockdown, isTrue);
      expect(manager.snapshot.value.isLockedDown, isTrue);
      expect(backend.lockdownCount, 1);

      await manager.releaseLockdown();

      expect(backend.lockdown, isFalse);
      expect(backend.lockdownCount, 2);
      expect(backend.disableCount, 0);
      expect(manager.snapshot.value.phase, KillSwitchPhase.armed);
      expect(manager.snapshot.value.error, isNull);

      // Releasing when not locked down is a no-op.
      await manager.releaseLockdown();
      expect(backend.lockdownCount, 2);
    });

    test('disarming stops the watchdog', () async {
      healthy = false;
      await manager.beforeStart();
      await manager.onIntentionalStop();

      await manager.runWatchdogTick();
      await manager.runWatchdogTick();
      await manager.runWatchdogTick();

      expect(backend.lockdownCount, 0);
    });
  });

  group('probeThroughProxy', () {
    test(
      'goes through the local proxy port and treats errors as failures',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        var statusCode = 204;
        server.listen((request) {
          request.response.statusCode = statusCode;
          request.response.close();
        });
        const timeout = Duration(seconds: 5);

        expect(
          await probeThroughProxy(
            port: server.port,
            url: 'http://example.com/generate_204',
            timeout: timeout,
          ),
          isTrue,
        );

        statusCode = 502;
        expect(
          await probeThroughProxy(
            port: server.port,
            url: 'http://example.com/generate_204',
            timeout: timeout,
          ),
          isFalse,
        );

        final port = server.port;
        await server.close();
        expect(
          await probeThroughProxy(
            port: port,
            url: 'http://example.com/generate_204',
            timeout: timeout,
          ),
          isFalse,
        );
      },
    );

    test('gives up when the response body stalls after headers', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.contentLength = 100;
        request.response.write('partial');
        await request.response.flush();
        // Never finish the body.
      });

      final result = await probeThroughProxy(
        port: server.port,
        url: 'http://example.com/generate_204',
        timeout: const Duration(milliseconds: 200),
      ).timeout(const Duration(seconds: 3));

      expect(result, isFalse);
    });

    test('the watchdog finishes a tick when a probe stalls', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.contentLength = 100;
        request.response.write('partial');
        await request.response.flush();
        // Never finish the body.
      });
      env.mixedPort = server.port;
      final real = KillSwitchManager(
        backend: backend,
        environment: env.read,
        ensureHelper: () async => true,
        helperHealthy: () async => true,
        probeTimeout: const Duration(milliseconds: 150),
        startGrace: Duration.zero,
        tunBindDelays: const [Duration.zero],
      );
      addTearDown(real.dispose);
      await real.beforeStart();

      await real.runWatchdogTick().timeout(const Duration(seconds: 3));
      expect(real.snapshot.value.failures, 1);

      // A second tick runs, proving `_probing` was not left stuck true.
      await real.runWatchdogTick().timeout(const Duration(seconds: 3));
      expect(real.snapshot.value.failures, 2);
    });

    test('never cuts on an unusable configuration', () async {
      expect(
        await probeThroughProxy(
          port: 0,
          url: 'http://example.com',
          timeout: const Duration(seconds: 1),
        ),
        isTrue,
      );
      expect(
        await probeThroughProxy(
          port: 7890,
          url: 'not a url',
          timeout: const Duration(seconds: 1),
        ),
        isTrue,
      );
    });
  });
}
