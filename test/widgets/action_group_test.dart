import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/widgets/action_group.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildHost({
  required Widget child,
  TextDirection textDirection = TextDirection.ltr,
  VisualDensity visualDensity = VisualDensity.standard,
}) {
  return ProviderScope(
    overrides: [isMobileViewProvider.overrideWith((ref) => true)],
    child: MaterialApp(
      theme: ThemeData(useMaterial3: true, visualDensity: visualDensity),
      home: Directionality(
        textDirection: textDirection,
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

InkWell _inkWellFor(WidgetTester tester, Key key) {
  return tester.widget<InkWell>(
    find.descendant(of: find.byKey(key), matching: find.byType(InkWell)),
  );
}

Size _materialSizeFor(WidgetTester tester, Key key) {
  return tester.getSize(
    find.descendant(of: find.byKey(key), matching: find.byType(Material)),
  );
}

BorderRadius _resolvedRadius(
  ShapeBorder? shape, {
  TextDirection textDirection = TextDirection.ltr,
}) {
  expect(shape, isA<RoundedSuperellipseBorder>());
  return (shape! as RoundedSuperellipseBorder).borderRadius.resolve(
    textDirection,
  );
}

void main() {
  const outer = Radius.circular(actionGroupHeight / 2);
  const inner = Radius.circular(10);

  testWidgets('ActionStyle.circle applies 40x40 rounded superellipse ripple', (
    tester,
  ) async {
    const firstKey = ValueKey('first');
    const secondKey = ValueKey('second');
    await tester.pumpWidget(
      _buildHost(
        child: ActionGroup(
          style: ActionStyle.circle,
          children: [
            IconButton(
              key: firstKey,
              onPressed: () {},
              icon: const Icon(Icons.search),
            ),
            IconButton(
              key: secondKey,
              onPressed: () {},
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_materialSizeFor(tester, firstKey), const Size(40, 40));
    expect(_materialSizeFor(tester, secondKey), const Size(40, 40));
    expect(
      _resolvedRadius(_inkWellFor(tester, firstKey).customBorder),
      const BorderRadius.all(outer),
    );
    expect(
      _resolvedRadius(_inkWellFor(tester, secondKey).customBorder),
      const BorderRadius.all(outer),
    );
  });

  testWidgets('ActionStyle.group matches per-segment corners and 44x40 size', (
    tester,
  ) async {
    const firstKey = ValueKey('first');
    const middleKey = ValueKey('middle');
    const lastKey = ValueKey('last');
    await tester.pumpWidget(
      _buildHost(
        visualDensity: VisualDensity.compact,
        child: ActionGroup(
          style: ActionStyle.group,
          children: [
            IconButton(
              key: firstKey,
              onPressed: () {},
              icon: const Icon(Icons.search),
            ),
            IconButton(
              key: middleKey,
              onPressed: () {},
              icon: const Icon(Icons.tune),
            ),
            IconButton(
              key: lastKey,
              onPressed: () {},
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_materialSizeFor(tester, firstKey), const Size(44, 40));
    expect(_materialSizeFor(tester, middleKey), const Size(44, 40));
    expect(_materialSizeFor(tester, lastKey), const Size(44, 40));

    expect(
      _resolvedRadius(_inkWellFor(tester, firstKey).customBorder),
      const BorderRadius.horizontal(left: outer, right: inner),
    );
    expect(
      _resolvedRadius(_inkWellFor(tester, middleKey).customBorder),
      const BorderRadius.all(inner),
    );
    expect(
      _resolvedRadius(_inkWellFor(tester, lastKey).customBorder),
      const BorderRadius.horizontal(left: inner, right: outer),
    );
  });

  testWidgets('ActionStyle.group mirrors corners in RTL', (tester) async {
    const firstKey = ValueKey('first');
    const lastKey = ValueKey('last');
    await tester.pumpWidget(
      _buildHost(
        textDirection: TextDirection.rtl,
        child: ActionGroup(
          style: ActionStyle.group,
          children: [
            IconButton(
              key: firstKey,
              onPressed: () {},
              icon: const Icon(Icons.search),
            ),
            IconButton(
              key: lastKey,
              onPressed: () {},
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      _resolvedRadius(
        _inkWellFor(tester, firstKey).customBorder,
        textDirection: TextDirection.rtl,
      ),
      const BorderRadius.horizontal(left: inner, right: outer),
    );
    expect(
      _resolvedRadius(
        _inkWellFor(tester, lastKey).customBorder,
        textDirection: TextDirection.rtl,
      ),
      const BorderRadius.horizontal(left: outer, right: inner),
    );
  });

  testWidgets('ActionStyle.capsule uses 44x40 inner pill ripple', (
    tester,
  ) async {
    const firstKey = ValueKey('first');
    const secondKey = ValueKey('second');
    await tester.pumpWidget(
      _buildHost(
        child: ActionGroup(
          style: ActionStyle.capsule,
          children: [
            IconButton(
              key: firstKey,
              onPressed: () {},
              icon: const Icon(Icons.search),
            ),
            IconButton(
              key: secondKey,
              onPressed: () {},
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_materialSizeFor(tester, firstKey), const Size(44, 40));
    expect(_materialSizeFor(tester, secondKey), const Size(44, 40));
    expect(
      _resolvedRadius(_inkWellFor(tester, firstKey).customBorder),
      const BorderRadius.all(outer),
    );
    expect(
      _resolvedRadius(_inkWellFor(tester, secondKey).customBorder),
      const BorderRadius.all(outer),
    );
  });

  testWidgets(
    'ActionStyle.group updates slot shape when dynamic sibling visibility changes',
    (tester) async {
      final showExtra = ValueNotifier<bool>(false);
      const extraKey = ValueKey('extra');
      const mainKey = ValueKey('main');
      addTearDown(showExtra.dispose);

      await tester.pumpWidget(
        _buildHost(
          child: ActionGroup(
            style: ActionStyle.group,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: showExtra,
                builder: (_, visible, _) => visible
                    ? IconButton(
                        key: extraKey,
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                      )
                    : const SizedBox.shrink(),
              ),
              IconButton(
                key: mainKey,
                onPressed: () {},
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_materialSizeFor(tester, mainKey), const Size(40, 40));
      expect(
        _resolvedRadius(_inkWellFor(tester, mainKey).customBorder),
        const BorderRadius.all(outer),
      );

      showExtra.value = true;
      await tester.pumpAndSettle();

      expect(_materialSizeFor(tester, extraKey), const Size(44, 40));
      expect(_materialSizeFor(tester, mainKey), const Size(44, 40));
      expect(
        _resolvedRadius(_inkWellFor(tester, extraKey).customBorder),
        const BorderRadius.horizontal(left: outer, right: inner),
      );
      expect(
        _resolvedRadius(_inkWellFor(tester, mainKey).customBorder),
        const BorderRadius.horizontal(left: inner, right: outer),
      );
    },
  );

  testWidgets('ActionGroup.shapeOf exposes slot shape to wide child buttons', (
    tester,
  ) async {
    OutlinedBorder? capturedInside;
    OutlinedBorder? capturedOutside;

    await tester.pumpWidget(
      _buildHost(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (context) {
                capturedOutside = ActionGroup.shapeOf(context);
                return const SizedBox.shrink();
              },
            ),
            ActionGroup(
              style: ActionStyle.group,
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
                Builder(
                  builder: (context) {
                    capturedInside = ActionGroup.shapeOf(context);
                    return const SizedBox(width: 80, height: 40);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedOutside, isNull);
    expect(
      _resolvedRadius(capturedInside),
      const BorderRadius.horizontal(left: inner, right: outer),
    );
  });
}
