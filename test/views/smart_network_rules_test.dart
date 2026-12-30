import 'package:bett_box/common/common.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/other_setting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  testWidgets('edit a LAN rule and add cellular without entering an IP', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: tester.view.physicalSize,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    var value = 'Gateway:192.168.50.1';
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SmartNetworkRules(
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('添加规则'));
    await tap(find.text('网络'));
    await tap(find.text('蜂窝数据'));
    expect(find.byType(TextField), findsNothing);
    await tap(find.text('保存'));
    expect(value, 'Gateway:192.168.50.1,Cellular');

    await tap(find.byTooltip('添加规则'));
    await tap(find.text('操作'));
    await tap(find.text('连接'));
    final duplicate = appLocalizations.existsTip(appLocalizations.networkMatch);
    await tester.enterText(find.byType(TextField), 'gateway: 192.168.50.1/32');
    await tap(find.text('保存'));
    expect(find.text(duplicate), findsOneWidget);
    expect(value, 'Gateway:192.168.50.1,Cellular');
    await tester.enterText(find.byType(TextField), 'Gateway:192.168.1.1');
    await tap(find.text('保存'));
    expect(value, 'Gateway:192.168.50.1,Cellular,Connect:Gateway:192.168.1.1');

    await tap(find.text('蜂窝数据'));
    await tap(find.text('网络'));
    await tap(find.text('Wi-Fi / LAN').last);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await tap(find.text('取消'));

    await tap(find.textContaining('192.168.50.1'));
    await tester.enterText(find.byType(TextField), 'invalid');
    await tap(find.text('保存'));
    expect(find.text(appLocalizations.invalidIpFormat), findsOneWidget);
    await tap(find.text('取消'));
    await tap(find.byTooltip('删除').last);
    expect(value, 'Gateway:192.168.50.1,Cellular');

    await tap(find.byTooltip(appLocalizations.edit));
    await tester.enterText(
      find.byType(TextFormField),
      'Gateway:192.168.50.1,Connect:Gateway: 192.168.50.1',
    );
    await tap(find.text(appLocalizations.submit));
    expect(find.text(duplicate), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Connect:Cellular');
    await tap(find.text(appLocalizations.submit));
    expect(value, 'Connect:Cellular');
    expect(find.text('连接'), findsOneWidget);
  });
}
