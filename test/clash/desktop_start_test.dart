import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/clash/interface.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Handler extends Fake implements ClashHandlerInterface {
  bool ready = false;

  @override
  Future<bool> startListener() async => ready;

  @override
  Future<bool> stopListener() async => true;
}

void main() {
  testWidgets('桌面端监听失败时不启动系统代理，释放端口后可重试', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => '.',
    );
    SharedPreferences.setMockInitialValues({
      'is_vpn_running': true,
      'is_tun_running': true,
    });
    final prefs = (await preferences.sharedPreferencesCompleter.future)!;
    final handler = _Handler();
    clashCore.clashInterface = handler;
    addTearDown(() {
      clashCore.clashInterface = null;
      globalState.stopUpdateTasks();
      globalState.startTime = null;
    });

    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final starts = <bool>[];
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              ref.listen(
                proxyStateProvider,
                (_, next) => starts.add(next.isStart),
              );
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    final controller = globalState.appController;
    final ref = controller.ref;
    expect(ref.read(proxyStateProvider).systemProxy, isTrue);
    final firstStart = globalState.handleStart([controller.updateRunTime]);
    expect(globalState.startTime, isNull);
    await firstStart;
    await tester.pump(const Duration(seconds: 1));
    expect(starts, isNot(contains(true)));
    expect(globalState.isStart, isFalse);
    expect(globalState.timer, isNull);
    expect(ref.read(runTimeProvider), isNull);
    expect(ref.read(proxyStateProvider).isStart, isFalse);
    expect(prefs.getBool('is_vpn_running'), isFalse);
    expect(prefs.getBool('is_tun_running'), isFalse);

    handler.ready = true;
    await globalState.handleStart([controller.updateRunTime]);
    await tester.pump();
    expect(ref.read(proxyStateProvider).isStart, isTrue);
    expect(prefs.getBool('is_vpn_running'), isTrue);
    // A failed restart must also clear an existing runtime and update timer.
    handler.ready = false;
    await globalState.handleStart([controller.updateRunTime]);
    await tester.pump(const Duration(seconds: 1));
    expect(globalState.timer, isNull);
    expect(ref.read(proxyStateProvider).isStart, isFalse);
    expect(prefs.getBool('is_vpn_running'), isFalse);
  });
}
