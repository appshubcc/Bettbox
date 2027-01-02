import 'package:bett_box/common/common.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void _dispatchWheel(
  WidgetTester tester, {
  required Offset position,
  required Offset scrollDelta,
  Duration timeStamp = const Duration(milliseconds: 500),
  PointerDeviceKind kind = PointerDeviceKind.mouse,
}) {
  final event = PointerScrollEvent(
    position: position,
    scrollDelta: scrollDelta,
    timeStamp: timeStamp,
    kind: kind,
  );
  if (DesktopSmoothScroll.shouldIntercept(event)) {
    final routed = DesktopSmoothScroll.beginDispatch(
      tester.hitTestOnBinding(position),
    );
    try {
      tester.binding.dispatchEvent(event, routed);
    } finally {
      DesktopSmoothScroll.endDispatch();
    }
    return;
  }
  tester.binding.handlePointerEvent(event);
}

void main() {
  setUp(() {
    DesktopSmoothScroll.resetState();
    DesktopSmoothScroll.debugForceDesktop = true;
  });

  tearDown(() {
    DesktopSmoothScroll.resetState();
    DesktopSmoothScroll.debugForceDesktop = null;
  });

  test(
    'shouldIntercept filters non-mouse, native precise, and high-freq streams',
    () {
      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 100),
            timeStamp: Duration(milliseconds: 200),
            kind: PointerDeviceKind.mouse,
          ),
        ),
        isTrue,
      );

      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 100),
            timeStamp: Duration(milliseconds: 400),
            kind: PointerDeviceKind.trackpad,
          ),
        ),
        isFalse,
      );

      DesktopSmoothScroll.setNativePreciseScroll(true);
      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 100),
            timeStamp: Duration(milliseconds: 600),
            kind: PointerDeviceKind.mouse,
          ),
        ),
        isFalse,
      );
      DesktopSmoothScroll.setNativePreciseScroll(false);

      DesktopSmoothScroll.resetState();
      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 4),
            timeStamp: Duration(milliseconds: 100),
            kind: PointerDeviceKind.mouse,
          ),
        ),
        isTrue,
      );
      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 4),
            timeStamp: Duration(milliseconds: 112),
            kind: PointerDeviceKind.mouse,
          ),
        ),
        isFalse,
      );
      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 100),
            timeStamp: Duration(milliseconds: 300),
            kind: PointerDeviceKind.mouse,
          ),
        ),
        isTrue,
      );
    },
  );

  testWidgets('Ctrl/Meta held bypasses interception for shortcuts like zoom', (
    tester,
  ) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    try {
      expect(
        DesktopSmoothScroll.shouldIntercept(
          const PointerScrollEvent(
            scrollDelta: Offset(0, 100),
            timeStamp: Duration(milliseconds: 500),
            kind: PointerDeviceKind.mouse,
          ),
        ),
        isFalse,
      );
    } finally {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    }
  });

  testWidgets(
    'smooth wheel animates progressively to exact target with single start/end and user direction',
    (tester) async {
      final controller = ShiftableScrollController();
      addTearDown(controller.dispose);

      var startCount = 0;
      var endCount = 0;
      final userDirections = <ScrollDirection>[];

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: BaseScrollBehavior(),
          home: Scaffold(
            body: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollStartNotification) startCount++;
                if (n is ScrollEndNotification) endCount++;
                if (n is UserScrollNotification) {
                  userDirections.add(n.direction);
                }
                return false;
              },
              child: ListView.builder(
                controller: controller,
                physics: const NextClampingScrollPhysics(),
                itemCount: 80,
                itemExtent: 50,
                itemBuilder: (_, index) =>
                    SizedBox(height: 50, child: Text('Row $index')),
              ),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ListView));
      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, 120),
        timeStamp: const Duration(milliseconds: 200),
      );

      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.offset, greaterThan(0));
      expect(controller.offset, lessThan(120));
      expect(startCount, 1);
      expect(endCount, 0);
      expect(userDirections, contains(ScrollDirection.reverse));

      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(120.0, 0.001));
      expect(startCount, 1);
      expect(endCount, 1);
    },
  );

  testWidgets(
    'tap during smooth scroll triggers immediately without swallowed click and stops inertia',
    (tester) async {
      final controller = ShiftableScrollController();
      addTearDown(controller.dispose);

      var tapped = false;
      var endCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: BaseScrollBehavior(),
          home: Scaffold(
            body: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollEndNotification) endCount++;
                return false;
              },
              child: ListView.builder(
                controller: controller,
                physics: const NextClampingScrollPhysics(),
                itemCount: 80,
                itemExtent: 50,
                itemBuilder: (_, index) => GestureDetector(
                  onTap: () => tapped = true,
                  child: SizedBox(height: 50, child: Text('Row $index')),
                ),
              ),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ListView));
      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, 120),
        timeStamp: const Duration(milliseconds: 200),
      );

      await tester.pump(const Duration(milliseconds: 16));
      final offsetBeforeTap = controller.offset;
      expect(offsetBeforeTap, greaterThan(0));
      expect(offsetBeforeTap, lessThan(120));

      await tester.tap(find.text('Row 3'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
      expect(controller.offset, closeTo(offsetBeforeTap, 0.5));
      expect(endCount, greaterThanOrEqualTo(1));
    },
  );

  testWidgets(
    'continuous scroll accumulates and reverse wheel turns immediately without lag',
    (tester) async {
      final controller = ShiftableScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: BaseScrollBehavior(),
          home: Scaffold(
            body: ListView.builder(
              controller: controller,
              physics: const NextClampingScrollPhysics(),
              itemCount: 100,
              itemExtent: 50,
              itemBuilder: (_, index) =>
                  SizedBox(height: 50, child: Text('$index')),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ListView));
      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 200),
      );
      await tester.pump(const Duration(milliseconds: 32));
      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 280),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(200.0, 0.001));

      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, 120),
        timeStamp: const Duration(milliseconds: 600),
      );
      await tester.pump(const Duration(milliseconds: 16));
      final offsetAtReverse = controller.offset;

      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, -80),
        timeStamp: const Duration(milliseconds: 660),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(offsetAtReverse - 80.0, 0.5));
    },
  );

  testWidgets(
    'ShiftableScrollController.shiftBy shifts active smooth animation without cancelling it',
    (tester) async {
      final controller = ShiftableScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: BaseScrollBehavior(),
          home: Scaffold(
            body: ListView.builder(
              controller: controller,
              physics: const NextClampingScrollPhysics(),
              itemCount: 100,
              itemExtent: 50,
              itemBuilder: (_, index) =>
                  SizedBox(height: 50, child: Text('$index')),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ListView));
      _dispatchWheel(
        tester,
        position: center,
        scrollDelta: const Offset(0, 120),
        timeStamp: const Duration(milliseconds: 200),
      );
      await tester.pump(const Duration(milliseconds: 24));
      expect(
        DesktopSmoothScroll.activeActivityOf(controller.position),
        isNotNull,
      );

      controller.shiftBy(60);
      expect(
        DesktopSmoothScroll.activeActivityOf(controller.position),
        isNotNull,
      );

      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(180.0, 0.001));
    },
  );

  testWidgets('scrolling back to top snaps cleanly to exact 0.0', (
    tester,
  ) async {
    final controller = ShiftableScrollController(initialScrollOffset: 120);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: BaseScrollBehavior(),
        home: Scaffold(
          body: ListView.builder(
            controller: controller,
            physics: const NextClampingScrollPhysics(),
            itemCount: 80,
            itemExtent: 50,
            itemBuilder: (_, index) =>
                SizedBox(height: 50, child: Text('$index')),
          ),
        ),
      ),
    );

    final center = tester.getCenter(find.byType(ListView));
    _dispatchWheel(
      tester,
      position: center,
      scrollDelta: const Offset(0, -200),
      timeStamp: const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, equals(0.0));
  });

  testWidgets(
    'nested scrollable bubbles wheel to parent when inner reaches bottom',
    (tester) async {
      final outer = ScrollController();
      final inner = ScrollController();
      addTearDown(outer.dispose);
      addTearDown(inner.dispose);

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: BaseScrollBehavior(),
          home: Scaffold(
            body: ListView(
              controller: outer,
              children: [
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    controller: inner,
                    itemCount: 6,
                    itemExtent: 50,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 50, child: Text('Inner $i')),
                  ),
                ),
                const SizedBox(height: 1200),
              ],
            ),
          ),
        ),
      );

      inner.jumpTo(inner.position.maxScrollExtent);
      await tester.pump();

      final innerCenter = tester.getCenter(find.text('Inner 4'));
      _dispatchWheel(
        tester,
        position: innerCenter,
        scrollDelta: const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
      expect(outer.offset, closeTo(100.0, 0.001));
    },
  );
}
