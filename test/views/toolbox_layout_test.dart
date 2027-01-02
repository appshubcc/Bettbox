import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/toolbox.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, List<String> tiles) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  globalState.appState = AppState(
    brightness: Brightness.light,
    version: 0,
    viewSize: const Size(400, 900),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    appSetting: AppSettingProps(toolboxTiles: tiles),
    proxiesStyle: const ProxiesStyle(layout: ProxiesLayout.standard),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [viewWidthProvider.overrideWithValue(400)],
      child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Builder(
          builder: (context) {
            globalState.measure = Measure.of(context, 1);
            return const ToolboxView();
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  Finder card(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(CommonCard));

  testWidgets('默认布局：合并后的查询卡横跨两列，探测卡占两行', (tester) async {
    await _pump(tester, const []);
    Rect rect(String title) => tester.getRect(card(title));
    final speed = rect(appLocalizations.speedTest);
    final lookup = rect(appLocalizations.networkLookup);
    final ping = rect(appLocalizations.pingTrace);
    final unlock = rect(appLocalizations.mediaUnlock);
    final nat = rect(appLocalizations.natTest);
    final traffic = rect(appLocalizations.trafficUsage);
    final iperf = rect(appLocalizations.iperfTest);
    final age = rect(appLocalizations.ageTool);
    expect(find.byType(CommonCard), findsNWidgets(8));
    expect(speed.width, greaterThan(nat.width * 1.9));
    expect(lookup.size, speed.size);
    expect(lookup.top, greaterThan(speed.bottom));
    expect(ping.height, greaterThan(nat.height * 1.9));
    expect(ping.top, greaterThan(lookup.bottom));
    expect(unlock.top, ping.top);
    expect(unlock.left, greaterThan(ping.right));
    expect(nat.left, unlock.left);
    expect(nat.bottom, ping.bottom);
    expect(traffic.width, speed.width);
    expect(iperf.top, age.top);
    for (final label in [appLocalizations.infoRules, 'DNS', 'MRS', 'IP']) {
      expect(
        find.descendant(
          of: card(appLocalizations.networkLookup),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    for (final label in ['Ping', appLocalizations.traceroute]) {
      expect(
        find.descendant(
          of: card(appLocalizations.pingTrace),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('沿用旧布局中的位置和尺寸，忽略已并入的工具', (tester) async {
    await _pump(tester, [
      'dnsQuery:wide',
      'routeTrace:tall',
      'ipLookup:small',
      'localPing:small',
      'traceroute:small',
      'speedTest:wide',
    ]);
    final lookup = tester.getRect(card(appLocalizations.networkLookup));
    final ping = tester.getRect(card(appLocalizations.pingTrace));
    final speed = tester.getRect(card(appLocalizations.speedTest));
    expect(find.byType(CommonCard), findsNWidgets(8));
    expect(lookup.height, greaterThan(ping.height * 1.9));
    expect(ping.top, lookup.top);
    expect(speed.top, greaterThan(lookup.bottom));
    expect(find.text('MRS'), findsOneWidget);
    expect(find.text('Ping'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('按保存的布局排列并恢复尺寸', (tester) async {
    await _pump(tester, ['natTest:wide', 'speedTest:tall', 'unknown:wide']);
    final nat = tester.getSize(
      find.ancestor(
        of: find.text(appLocalizations.natTest),
        matching: find.byType(CommonCard),
      ),
    );
    final speed = tester.getSize(
      find.ancestor(
        of: find.text(appLocalizations.speedTest),
        matching: find.byType(CommonCard),
      ),
    );
    final age = tester.getSize(
      find.ancestor(
        of: find.text(appLocalizations.ageTool),
        matching: find.byType(CommonCard),
      ),
    );
    expect(nat.width, greaterThan(age.width * 1.9));
    expect(speed.height, greaterThan(age.height * 1.9));
    expect(
      tester.getTopLeft(find.text(appLocalizations.natTest)).dy,
      lessThan(tester.getTopLeft(find.text(appLocalizations.speedTest)).dy),
    );
  });

  testWidgets('编辑模式下点按卡片依次切换尺寸并保存', (tester) async {
    await _pump(tester, const []);
    final tip = system.isDesktop
        ? appLocalizations.toolboxEditTipDesktop
        : appLocalizations.toolboxEditTip;
    await tester.tap(find.byIcon(Icons.dashboard_customize_outlined));
    await tester.pump(const Duration(milliseconds: 500));
    tester.takeException();
    expect(find.text(tip), findsOneWidget);

    await tester.tap(find.text(appLocalizations.natTest));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      globalState.config.appSetting.toolboxTiles,
      contains('natTest:wide'),
    );
    await tester.tap(find.text(appLocalizations.natTest));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      globalState.config.appSetting.toolboxTiles,
      contains('natTest:tall'),
    );

    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    tester.takeException();
    expect(find.text(tip), findsNothing);
  });
}
