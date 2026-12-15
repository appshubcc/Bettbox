import 'package:bett_box/common/common.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/manager/kill_switch_manager.dart';
import 'package:bett_box/views/config/kill_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  testWidgets('锁定的断网保护会显示横幅与恢复操作', (tester) async {
    final notifier = ValueNotifier<KillSwitchSnapshot>(
      const KillSwitchSnapshot(
        enabled: true,
        supported: true,
        phase: KillSwitchPhase.armed,
      ),
    );
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: KillSwitchBanner(listenable: notifier)),
        ),
      ),
    );
    expect(find.text(appLocalizations.killSwitchLockdownTitle), findsNothing);

    notifier.value = const KillSwitchSnapshot(
      enabled: true,
      supported: true,
      phase: KillSwitchPhase.lockedDown,
    );
    await tester.pump();

    expect(find.text(appLocalizations.killSwitchLockdownTitle), findsOneWidget);
    expect(find.text(appLocalizations.killSwitchLockdownDesc), findsOneWidget);
    expect(find.text(appLocalizations.killSwitchReconnect), findsOneWidget);
    expect(find.text(appLocalizations.killSwitchDisable), findsOneWidget);
  });
}
