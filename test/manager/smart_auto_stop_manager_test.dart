import 'dart:async';

import 'package:bett_box/manager/smart_auto_stop_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synchronized/synchronized.dart';

void main() {
  const delay = Duration(seconds: 1);

  testWidgets('a delayed stop can acquire the released startup lock', (
    tester,
  ) async {
    final lifecycle = Lock(reentrant: true);
    final debouncer = SmartAutoStopDebouncer();
    var stops = 0;

    await lifecycle.synchronized(() {
      debouncer.schedule(
        () => lifecycle.synchronized(() {
          stops++;
        }),
      );
    });

    await tester.pump(delay);
    expect(stops, 1);
  });

  testWidgets('a delayed check waits for another lifecycle operation', (
    tester,
  ) async {
    final lifecycle = Lock(reentrant: true);
    final debouncer = SmartAutoStopDebouncer();
    final release = Completer<void>();
    final events = <String>[];

    await lifecycle.synchronized(() {
      debouncer.schedule(() async {
        events.add('check');
        await lifecycle.synchronized(() => events.add('stop'));
      });
    });

    final busy = lifecycle.synchronized(() => release.future);
    await tester.pump(delay);
    expect(events, ['check']);
    release.complete();
    await busy;
    await tester.pump();
    expect(events, ['check', 'stop']);
  });

  testWidgets('only the latest check runs and cancel clears pending work', (
    tester,
  ) async {
    final debouncer = SmartAutoStopDebouncer();
    final checks = <int>[];
    debouncer.schedule(() async => checks.add(1));
    await tester.pump(const Duration(milliseconds: 500));
    debouncer.schedule(() async => checks.add(2));
    await tester.pump(const Duration(milliseconds: 500));
    expect(checks, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    expect(checks, [2]);

    debouncer.schedule(() async => checks.add(3));
    debouncer.cancel();
    await tester.pump(delay);
    expect(checks, [2]);
  });
}
