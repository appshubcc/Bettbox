import 'package:bett_box/widgets/contributor_honeycomb.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const String _avatarDir = 'assets/images/avatars';

/// 用仓库里真实存在的头像文件，避免测试里出现「资源缺失」的干扰。
const List<String> _avatars = [
  'appshubcc.jpg',
  '1290000.jpg',
  'AIsouler.jpg',
  'AdySnowflake.png',
  'Catapult291.jpg',
  'CyberVacation.jpg',
  'EriDeLee.jpg',
  'HarwoodKinnav.jpg',
  'LancelotRar.jpg',
  'VillagerTom.png',
  'YumeYuka.jpg',
  'ZeonX.jpg',
  'aaANDkk.jpg',
  'argsno.jpg',
  'arue.jpg',
  'dabaozi.jpg',
  'feitianmoo.png',
  'fig0ut.jpg',
  'iuuuuuuuu.jpg',
  'jasonsamtago.jpg',
  'june2.jpg',
  'kouhe3.jpg',
  'soffchen.png',
  'songchenwen.jpg',
  'suplzzz.jpg',
  'uclort.jpg',
  'utafrali.jpg',
  'wfion.png',
  'www.jpg',
  'xiaolou.png',
];

List<Contributor> _contributors({
  int count = 30,
  bool firstHasLink = true,
  bool secondHasLink = false,
}) {
  return List<Contributor>.generate(count, (index) {
    return Contributor(
      avatar: '$_avatarDir/${_avatars[index % _avatars.length]}',
      name: index == 0
          ? 'appshubcc'
          : 'contributor-${index.toString().padLeft(2, '0')}',
      link: index == 0
          ? (firstHasLink ? 'https://github.com/appshubcc' : null)
          : index == 1 && secondHasLink
          ? 'https://github.com/contributor-01'
          : null,
    );
  });
}

Widget _app(List<Contributor> contributors, {double width = 360}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: ContributorHoneycomb(contributors: contributors),
        ),
      ),
    ),
  );
}

/// 蜂窝里的节点头像（胶囊头像带 width = 24，这里排除掉）。
/// `Image.asset` 带 cacheWidth 时 image 会被包成 ResizeImage，需要拆一层。
Finder _nodeImage(String fileName) {
  return find.byWidgetPredicate((widget) {
    if (widget is! Image || widget.width != null) return false;
    final provider = widget.image;
    final inner = provider is ResizeImage ? provider.imageProvider : provider;
    return inner is AssetImage && inner.assetName == '$_avatarDir/$fileName';
  });
}

/// 蜂窝节点的 ClipOval（胶囊里的那个头像不算）。
Finder _nodeClipOvals() {
  return find.byWidgetPredicate((widget) {
    if (widget is! ClipOval) return false;
    final child = widget.child;
    return child is Image && child.width == null;
  });
}

double _returnButtonOpacity(WidgetTester tester) {
  final finder = find.byType(AnimatedOpacity);
  expect(finder, findsOneWidget);
  return tester.widget<AnimatedOpacity>(finder).opacity;
}

// ————————————————————————————————————————————————
// 手势数学（第二批改动）用例的辅助工具
// ————————————————————————————————————————————————

/// 视口中心 = 蜂窝画布中心（默认高度 300，底部 40 是胶囊预留）。
Offset _viewportCenter(WidgetTester tester) {
  final card = tester.getRect(find.byType(ContributorHoneycomb));
  return Offset(card.center.dx, card.top + (card.height - 40) / 2);
}

String _avatarOf(Contributor contributor) => contributor.avatar.split('/').last;

Offset _nodeCenter(WidgetTester tester, String avatar) =>
    tester.getRect(_nodeImage(avatar)).center;

/// 按「渲染 rect 到视口中心的距离」求几何焦点，作为胶囊文本的期望值。
String _nearestName(WidgetTester tester, List<Contributor> contributors) {
  final center = _viewportCenter(tester);
  var nearest = contributors.first;
  var nearestDistance = double.infinity;
  for (final contributor in contributors) {
    final distance = (_nodeCenter(
      tester,
      _avatarOf(contributor),
    ) - center).distance;
    if (distance < nearestDistance) {
      nearestDistance = distance;
      nearest = contributor;
    }
  }
  return nearest.name;
}

/// 完全落在卡片内的节点里，离视口中心最远的那个（点它必然触发居中）。
String _pickTapAvatar(WidgetTester tester, List<Contributor> contributors) {
  final card = tester.getRect(find.byType(ContributorHoneycomb)).deflate(24);
  final center = _viewportCenter(tester);
  late Contributor best;
  var bestDistance = -1.0;
  for (final contributor in contributors) {
    final nodeCenter = _nodeCenter(tester, _avatarOf(contributor));
    if (!card.contains(nodeCenter)) {
      continue;
    }
    final distance = (nodeCenter - center).distance;
    if (distance > bestDistance) {
      bestDistance = distance;
      best = contributor;
    }
  }
  return _avatarOf(best);
}

String _pillText(WidgetTester tester) {
  final finder = find.descendant(
    of: find.byType(AnimatedSwitcher),
    matching: find.byType(Text),
  );
  return tester.widget<Text>(finder).data ?? '';
}

String _assetOf(Image image) {
  final provider = image.image;
  final inner = provider is ResizeImage ? provider.imageProvider : provider;
  return inner is AssetImage ? inner.assetName : '';
}

String _pillAvatar(WidgetTester tester) {
  final finder = find.descendant(
    of: find.byType(AnimatedSwitcher),
    matching: find.byType(Image),
  );
  return _assetOf(tester.widget<Image>(finder)).split('/').last;
}

/// 节点描边宽度：2dp = 高亮（几何焦点），0.8dp = 普通。
double _nodeBorderWidth(WidgetTester tester, String avatar) {
  final boxes = find.ancestor(
    of: _nodeImage(avatar),
    matching: find.byType(DecoratedBox),
  );
  for (final element in boxes.evaluate()) {
    final decoration = (element.widget as DecoratedBox).decoration;
    if (decoration is BoxDecoration && decoration.shape == BoxShape.circle) {
      return decoration.border?.top.width ?? 0;
    }
  }
  return 0;
}

/// 鼠标拖拽。默认在抬手前停顿 300ms，让速度衰减到 0，避免附带惯性。
Future<void> _mouseDrag(
  WidgetTester tester,
  Offset start,
  Offset total, {
  int steps = 6,
  bool pauseBeforeUp = true,
  int buttons = kPrimaryButton,
}) async {
  final gesture = await tester.startGesture(
    start,
    kind: PointerDeviceKind.mouse,
    buttons: buttons,
  );
  final step = total / steps.toDouble();
  var timeStamp = Duration.zero;
  for (var index = 0; index < steps; index++) {
    timeStamp += const Duration(milliseconds: 16);
    await gesture.moveBy(step, timeStamp: timeStamp);
    await tester.pump(const Duration(milliseconds: 16));
  }
  if (pauseBeforeUp) {
    timeStamp += const Duration(milliseconds: 300);
  }
  await gesture.up(timeStamp: timeStamp);
  await tester.pump();
}

/// 双指捏合：以 [focal] 为中点，把两指半径从 [from] 拉到 [to]。
/// 左右手交替小步移动，避免中点（锚点）在事件之间大幅漂移。
Future<void> _pinch(
  WidgetTester tester, {
  required Offset focal,
  required double from,
  required double to,
  int steps = 12,
}) async {
  final left = await tester.startGesture(
    Offset(focal.dx - from, focal.dy),
    pointer: 21,
  );
  final right = await tester.startGesture(
    Offset(focal.dx + from, focal.dy),
    pointer: 22,
  );
  await tester.pump();
  final step = (to - from) / steps;
  for (var index = 0; index < steps; index++) {
    await left.moveBy(Offset(-step, 0));
    await right.moveBy(Offset(step, 0));
  }
  await tester.pump();
  await left.up();
  await right.up();
  await tester.pump();
}

void main() {
  testWidgets('30 条贡献者渲染出 30 个蜂窝头像（胶囊头像另计）', (tester) async {
    await tester.pumpWidget(_app(_contributors()));
    await tester.pumpAndSettle();

    expect(_nodeClipOvals(), findsNWidgets(30));
    // 30 个蜂窝节点 + 1 个胶囊头像
    expect(find.byType(ClipOval), findsNWidgets(31));
    expect(
      find.descendant(
        of: find.byType(AnimatedSwitcher),
        matching: find.byType(ClipOval),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('连续重建 3 次节点位置不变，appshubcc 恒在中心', (tester) async {
    var list = _contributors();
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return ContributorHoneycomb(contributors: list);
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final probes = [
      _avatars[0],
      _avatars[1],
      _avatars[6],
      _avatars[18],
      _avatars[29],
    ];
    final before = {
      for (final avatar in probes) avatar: tester.getRect(_nodeImage(avatar)),
    };

    final honeycombRect = tester.getRect(find.byType(ContributorHoneycomb));
    expect(
      before[_avatars[0]]!.center.dx,
      closeTo(honeycombRect.center.dx, 0.5),
    );
    // 默认高度 300、底部胶囊预留 40，蜂窝画布中心在 top + 130。
    expect(before[_avatars[0]]!.center.dy, closeTo(honeycombRect.top + 130, 1));

    for (var round = 0; round < 3; round++) {
      // 新对象、同内容：模拟关于页重建时的 shuffle 结果
      list = _contributors();
      rebuild(() {});
      await tester.pump();
      for (final avatar in probes) {
        final rect = tester.getRect(_nodeImage(avatar));
        expect(
          rect.center.dx,
          closeTo(before[avatar]!.center.dx, 0.01),
          reason: '第 ${round + 1} 次重建后 $avatar 的 x 漂移',
        );
        expect(
          rect.center.dy,
          closeTo(before[avatar]!.center.dy, 0.01),
          reason: '第 ${round + 1} 次重建后 $avatar 的 y 漂移',
        );
      }
    }
  });

  testWidgets('卡片区域全量接管拖拽：外层 ListView 不滚动，蜂窝跟着平移', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 100),
              ContributorHoneycomb(contributors: _contributors()),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, 0);

    final before = tester.getRect(_nodeImage(_avatars[0]));
    expect(_returnButtonOpacity(tester), 0);

    await tester.dragFrom(
      tester.getCenter(find.byType(ContributorHoneycomb)),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    // 手势全量归蜂窝：页面不动，相机向上平移，回正按钮出现
    expect(controller.offset, 0);
    expect(
      tester.getRect(_nodeImage(_avatars[0])).top,
      lessThan(before.top - 60),
    );
    expect(_returnButtonOpacity(tester), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('点击非中心头像：平移到视口中心并放大，出现回到中心按钮', (tester) async {
    await tester.pumpWidget(_app(_contributors()));
    await tester.pumpAndSettle();

    final canvas = tester.getRect(find.byType(ContributorHoneycomb));
    final target = _nodeImage(_avatars[1]);
    final before = tester.getRect(target);
    expect(_returnButtonOpacity(tester), 0);

    await tester.tapAt(before.center);
    await tester.pumpAndSettle();

    final after = tester.getRect(target);
    // 相机把被点的节点平移到视口中心（x 与画布中心对齐），同时放大
    expect(after.center.dx, closeTo(canvas.center.dx, 2));
    expect(after.width / before.width, greaterThan(1.4));
    expect(_returnButtonOpacity(tester), 1);
    // 胶囊跟着几何焦点：居中后显示的就是被点的节点
    expect(find.text('contributor-01'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pumpAndSettle();

    expect(tester.getRect(target).width, closeTo(before.width, 0.5));
    expect(_returnButtonOpacity(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320/360/412/600 宽度下无异常、节点不被裁切', (tester) async {
    for (final width in [320.0, 360.0, 412.0, 600.0]) {
      await tester.pumpWidget(_app(_contributors(), width: width));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'width=$width 构建异常');

      final canvas = tester.getRect(find.byType(ContributorHoneycomb));
      for (final avatar in _avatars) {
        final rect = tester.getRect(_nodeImage(avatar));
        expect(
          rect.left,
          greaterThanOrEqualTo(canvas.left - 1),
          reason: 'width=$width $avatar 左侧被裁切',
        );
        expect(
          rect.right,
          lessThanOrEqualTo(canvas.right + 1),
          reason: 'width=$width $avatar 右侧被裁切',
        );
        expect(
          rect.top,
          greaterThanOrEqualTo(canvas.top - 1),
          reason: 'width=$width $avatar 顶部被裁切',
        );
        expect(
          rect.bottom,
          lessThanOrEqualTo(canvas.bottom + 1),
          reason: 'width=$width $avatar 底部被裁切',
        );
      }

      // 聚焦最外圈的节点：放大也要留在卡片内
      await tester.tapAt(tester.getCenter(_nodeImage(_avatars[29])));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'width=$width 聚焦异常');
      final focusedRect = tester.getRect(_nodeImage(_avatars[29]));
      expect(
        focusedRect.left,
        greaterThanOrEqualTo(canvas.left - 1),
        reason: 'width=$width 聚焦节点左侧被裁切',
      );
      expect(
        focusedRect.right,
        lessThanOrEqualTo(canvas.right + 1),
        reason: 'width=$width 聚焦节点右侧被裁切',
      );
      expect(
        focusedRect.top,
        greaterThanOrEqualTo(canvas.top - 1),
        reason: 'width=$width 聚焦节点顶部被裁切',
      );
      expect(
        focusedRect.bottom,
        lessThanOrEqualTo(canvas.bottom + 1),
        reason: 'width=$width 聚焦节点底部被裁切',
      );

      await tester.tap(find.byIcon(Icons.my_location));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('胶囊显示当前节点名字，link 决定箭头图标', (tester) async {
    await tester.pumpWidget(_app(_contributors(firstHasLink: false)));
    await tester.pumpAndSettle();
    expect(find.text('appshubcc'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_outward), findsNothing);

    await tester.pumpWidget(_app(_contributors(firstHasLink: true)));
    await tester.pumpAndSettle();
    expect(find.text('appshubcc'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_outward), findsOneWidget);

    // 聚焦到没有 link 的节点：胶囊换成它的名字，箭头消失
    await tester.tapAt(tester.getCenter(_nodeImage(_avatars[2])));
    await tester.pumpAndSettle();
    expect(find.text('contributor-02'), findsOneWidget);
    expect(find.text('appshubcc'), findsNothing);
    expect(find.byIcon(Icons.arrow_outward), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('空列表与单元素不抛异常', (tester) async {
    await tester.pumpWidget(_app(const <Contributor>[]));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ClipOval), findsNothing);
    expect(_nodeClipOvals(), findsNothing);

    await tester.pumpWidget(_app(_contributors(count: 1)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_nodeClipOvals(), findsOneWidget);
    expect(find.text('appshubcc'), findsOneWidget);

    // 本文件最后一个用例：显式卸载并清空 ImageCache，避免缓存里
    // ImageStreamCompleterHandle 的后置帧回调没机会执行、被记成泄漏。
    await tester.pumpWidget(const SizedBox.shrink());
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
    await tester.pump();
  });

  // ——————————————————————————————————————————————
  // 第二批手势数学
  // ——————————————————————————————————————————————

  testWidgets('滚轮穿透：滚轮滚的是外层 ListView，蜂窝相机不动', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 100),
              ContributorHoneycomb(contributors: _contributors()),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = tester.getRect(find.byType(ContributorHoneycomb));
    final localBefore =
        tester.getRect(_nodeImage(_avatars[0])).center - card.topLeft;
    expect(controller.offset, 0);

    final pointer = TestPointer(7, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(card.center));
    await tester.pump();
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
    await tester.pumpAndSettle();

    final cardAfter = tester.getRect(find.byType(ContributorHoneycomb));
    final localAfter =
        tester.getRect(_nodeImage(_avatars[0])).center - cardAfter.topLeft;
    debugPrint(
      '[滚轮] listOffset=${controller.offset.toStringAsFixed(2)} '
      '卡片位移=${(cardAfter.top - card.top).toStringAsFixed(2)} '
      '节点局部位移=${(localAfter - localBefore).distance.toStringAsFixed(3)}',
    );

    expect(controller.offset, greaterThan(0), reason: '滚轮应当滚动外层列表');
    expect(localAfter.dx, closeTo(localBefore.dx, 0.01), reason: '蜂窝 pan 不应变化');
    expect(localAfter.dy, closeTo(localBefore.dy, 0.01), reason: '蜂窝 pan 不应变化');
    expect(cardAfter.top, lessThan(card.top), reason: '滚动的是列表而非相机');
  });

  testWidgets('鼠标左键拖拽：节点跟手平移、外层列表不滚动', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 100),
              ContributorHoneycomb(contributors: _contributors()),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = tester.getRect(find.byType(ContributorHoneycomb));
    final before =
        tester.getRect(_nodeImage(_avatars[0])).center - card.topLeft;
    await _mouseDrag(tester, card.center, const Offset(120, 0));
    final after =
        tester.getRect(_nodeImage(_avatars[0])).center - card.topLeft;
    debugPrint('[主键] 节点位移=${(after - before).distance.toStringAsFixed(2)} '
        'listOffset=${controller.offset.toStringAsFixed(2)}');

    expect((after - before).distance, greaterThan(50));
    expect(controller.offset, 0);
  });

  testWidgets('鼠标次键拖拽：节点完全不动、外层列表也不滚动', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 100),
              ContributorHoneycomb(contributors: _contributors()),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = tester.getRect(find.byType(ContributorHoneycomb));
    final before =
        tester.getRect(_nodeImage(_avatars[0])).center - card.topLeft;
    // 纵向拖，若手势漏到列表就会滚动，能真正检验「次键不参与」
    await _mouseDrag(
      tester,
      card.center,
      const Offset(0, -120),
      buttons: kSecondaryButton,
    );
    final after =
        tester.getRect(_nodeImage(_avatars[0])).center - card.topLeft;
    debugPrint('[次键] 节点位移=${(after - before).distance.toStringAsFixed(3)} '
        'listOffset=${controller.offset.toStringAsFixed(3)}');

    expect((after - before).distance, 0);
    expect(controller.offset, 0);
  });

  testWidgets('胶囊与高亮描边跟随离视口中心最近的节点', (tester) async {
    final contributors = _contributors();
    await tester.pumpWidget(_app(contributors));
    await tester.pumpAndSettle();
    expect(_pillText(tester), 'appshubcc');

    await _mouseDrag(tester, _viewportCenter(tester), const Offset(120, 0));
    await tester.pumpAndSettle();

    final nearest = _nearestName(tester, contributors);
    final pill = _pillText(tester);
    final highlighted = <String>[
      for (final contributor in contributors)
        if (_nodeBorderWidth(tester, _avatarOf(contributor)) == 2)
          _avatarOf(contributor),
    ];
    debugPrint('[胶囊] pill=$pill nearest=$nearest '
        'highlighted=$highlighted border0.8/2=${_nodeBorderWidth(tester, _avatars[16])}');

    expect(pill, isNot('appshubcc'), reason: '拖 120px 之后焦点应已换人');
    expect(pill, nearest, reason: '胶囊必须等于按 rect 算出的最近节点');
    expect(highlighted, hasLength(1), reason: '同一时刻只有一个节点带 2dp 高亮');
    expect(highlighted.single, _pillAvatar(tester), reason: '高亮跟随同一个节点');
  });

  testWidgets('拖拽结束后 80ms 内的抬手不算点击', (tester) async {
    final contributors = _contributors();
    await tester.pumpWidget(_app(contributors));
    await tester.pumpAndSettle();
    final center = _viewportCenter(tester);

    await _mouseDrag(tester, center, const Offset(120, 0));
    final avatar = _pickTapAvatar(tester, contributors);
    final target = _nodeCenter(tester, avatar);
    expect(
      (target - center).distance,
      greaterThan(30),
      reason: '拖完之后被点的节点应当明显偏离视口中心',
    );

    // 立刻抬手：落在 80ms 防抖窗口内，应被丢弃
    await tester.tapAt(target);
    await tester.pumpAndSettle();
    final guarded = _nodeCenter(tester, avatar);
    debugPrint('[防抖] 防抖窗口内点击后偏移='
        '${(guarded - center).distance.toStringAsFixed(2)}');

    expect(
      (guarded - center).distance,
      greaterThan(30),
      reason: '防抖窗口内的点击不应触发居中',
    );

    // DateTime.now 不走 fake clock，这里要真的等过去
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 140)),
    );
    await tester.tapAt(guarded);
    await tester.pumpAndSettle();
    final centered = _nodeCenter(tester, avatar);
    debugPrint('[防抖] 等待后点击的居中误差='
        '${(centered - center).distance.toStringAsFixed(2)}');

    expect(centered.dx, closeTo(center.dx, 2));
    expect(centered.dy, closeTo(center.dy, 2));
  });

  testWidgets('点击未居中节点：280ms 缓动到视口中心（误差 ≤2px）', (tester) async {
    final contributors = _contributors();
    await tester.pumpWidget(_app(contributors));
    await tester.pumpAndSettle();
    final center = _viewportCenter(tester);
    final avatar = _pickTapAvatar(tester, contributors);
    final start = _nodeCenter(tester, avatar);
    expect((start - center).distance, greaterThan(60));

    await tester.tapAt(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final midway = _nodeCenter(tester, avatar);
    await tester.pump(const Duration(milliseconds: 240));
    final settled = _nodeCenter(tester, avatar);
    debugPrint('[居中] start=$start midway=$midway settled=$settled '
        '误差x=${(settled.dx - center.dx).abs().toStringAsFixed(3)} '
        '误差y=${(settled.dy - center.dy).abs().toStringAsFixed(3)}');

    expect(
      (midway - center).distance,
      greaterThan(5),
      reason: '80ms 时应当还在动画途中，不是瞬移',
    );
    expect((settled.dx - center.dx).abs(), lessThanOrEqualTo(2));
    expect((settled.dy - center.dy).abs(), lessThanOrEqualTo(2));
  });

  testWidgets('overview 混合：zoom 1.0 → 0.8 时中心节点缩得比 0.8 更多', (tester) async {
    await tester.pumpWidget(_app(_contributors()));
    await tester.pumpAndSettle();
    final avatar = _avatars[0];
    final center = _viewportCenter(tester);
    final widthAt1 = tester.getRect(_nodeImage(avatar)).width;

    await _pinch(tester, focal: center, from: 60, to: 48);
    await tester.pumpAndSettle();
    final widthAt08 = tester.getRect(_nodeImage(avatar)).width;
    final ratio = widthAt08 / widthAt1;
    debugPrint('[overview] zoom1.0宽=${widthAt1.toStringAsFixed(2)} '
        'zoom0.8宽=${widthAt08.toStringAsFixed(2)} '
        '比值=${ratio.toStringAsFixed(3)}（线性应为 0.800，混合预期约 0.709）');

    expect(widthAt08, lessThan(widthAt1), reason: '捏合应当缩小');
    expect(ratio, lessThan(0.85), reason: 'overview 混合应当让中心节点额外缩小');
    expect(ratio, greaterThan(0.60), reason: '不应缩过头');
  });

  testWidgets('惯性：指数衰减滑行后停在拖拽半径上并静止', (tester) async {
    await tester.pumpWidget(_app(_contributors()));
    await tester.pumpAndSettle();
    final center = _viewportCenter(tester);
    final avatar = _avatars[0];
    // 静止时中心节点 scale = 1.22，用它反推直径
    final diameter = tester.getRect(_nodeImage(avatar)).width / 1.22;

    // 100px / 100ms ≈ 1000px/s
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    var timeStamp = Duration.zero;
    for (var index = 0; index < 5; index++) {
      timeStamp += const Duration(milliseconds: 20);
      await gesture.moveBy(const Offset(20, 0), timeStamp: timeStamp);
      await tester.pump(const Duration(milliseconds: 20));
    }
    await gesture.up(timeStamp: timeStamp);
    await tester.pump();

    final atRelease = _nodeCenter(tester, avatar) - center;
    await tester.pump(const Duration(milliseconds: 120));
    final gliding = _nodeCenter(tester, avatar) - center;
    await tester.pumpAndSettle();
    final settled = _nodeCenter(tester, avatar) - center;
    await tester.pump(const Duration(milliseconds: 500));
    final later = _nodeCenter(tester, avatar) - center;

    // 拖拽半径 = sqrt(7)（30 人时的 clusterMaxUnit）* pitch * 1.05
    final pitch = diameter * 1.3;
    final limit = 2.64575131 * 1.3 * 1.05 * diameter;
    final norm = limit / pitch;
    final focus = 1 / (1 + norm * norm * 0.64);
    final expectedOffset = limit * (1 - 0.26 * (1 - focus));
    debugPrint('[惯性] diameter=${diameter.toStringAsFixed(2)} '
        'limit=${limit.toStringAsFixed(2)} '
        'release=${atRelease.dx.toStringAsFixed(2)} '
        'glide+120ms=${gliding.dx.toStringAsFixed(2)} '
        'settled=${settled.dx.toStringAsFixed(2)} '
        'expected≈${expectedOffset.toStringAsFixed(2)} '
        'later=${later.dx.toStringAsFixed(2)}');

    expect((gliding - atRelease).distance, greaterThan(20), reason: '松手后应继续滑行');
    expect(settled.distance, lessThanOrEqualTo(limit + 1), reason: '|pan| 不应超过拖拽半径');
    expect(settled.dx, closeTo(expectedOffset, 3), reason: '应停在半径上（不是硬停）');
    expect(settled.dy.abs(), lessThan(1));
    expect((later - settled).distance, lessThan(0.01), reason: '动画结束后必须静止');
  });

  testWidgets('捏合锚定：两指中点下的节点中心位移 ≤2px', (tester) async {
    await tester.pumpWidget(_app(_contributors()));
    await tester.pumpAndSettle();
    final avatar = _avatars[1];
    final anchor = _nodeCenter(tester, avatar);
    final widthBefore = tester.getRect(_nodeImage(avatar)).width;

    await _pinch(tester, focal: anchor, from: 40, to: 52);
    await tester.pumpAndSettle();
    final after = _nodeCenter(tester, avatar);
    final drift = (after - anchor).distance;
    final widthAfter = tester.getRect(_nodeImage(avatar)).width;
    debugPrint('[捏合] anchor=$anchor after=$after '
        'drift=${drift.toStringAsFixed(3)} '
        '宽度=${widthBefore.toStringAsFixed(2)}→${widthAfter.toStringAsFixed(2)}');

    expect(drift, lessThanOrEqualTo(2), reason: '锚点下的内容在缩放前后不应移动');
    expect(
      widthAfter / widthBefore,
      greaterThan(1.15),
      reason: '捏合 1.3× 应当真的放大',
    );
  });

  testWidgets('拖拽跨焦点切换触发触觉，程序性居中不触发', (tester) async {
    final haptics = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        haptics.add('${call.arguments}');
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final contributors = _contributors();
    await tester.pumpWidget(_app(contributors));
    await tester.pumpAndSettle();
    final center = _viewportCenter(tester);
    expect(haptics, isEmpty, reason: '静止态不该有触觉反馈');

    // 向右拖 120px 会连续越过 (-1,0)、(-2,0) 两次焦点切换
    await _mouseDrag(tester, center, const Offset(120, 0), steps: 12);
    final duringDrag = List<String>.of(haptics);
    debugPrint('[触觉] 拖拽中调用=${duringDrag.length} $duringDrag');
    expect(duringDrag, isNotEmpty);
    expect(duringDrag.every((type) => type.contains('selectionClick')), isTrue);

    final target = _pickTapAvatar(tester, contributors);
    final targetCenter = _nodeCenter(tester, target);
    haptics.clear();
    // 拖拽有 80ms 点击防抖（DateTime.now，不随 fake clock 走），先真的等过去
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 140)),
    );
    await tester.tapAt(targetCenter);
    await tester.pumpAndSettle();
    debugPrint('[触觉] 程序性居中调用=${haptics.length} '
        '居中误差=${(_nodeCenter(tester, target) - center).distance.toStringAsFixed(2)}');
    expect(
      (_nodeCenter(tester, target) - center).distance,
      lessThanOrEqualTo(2),
      reason: '先确认居中动画真的跑了，否则空列表没有意义',
    );
    expect(haptics, isEmpty, reason: '_dragging=false 时不应有触觉反馈');
  });

  testWidgets('zoom<0.96 时点击节点顺手补到 1.04', (tester) async {
    final contributors = _contributors();
    await tester.pumpWidget(_app(contributors));
    await tester.pumpAndSettle();
    final center = _viewportCenter(tester);
    final centerWidthAtRest = tester.getRect(_nodeImage(_avatars[0])).width;

    await _pinch(tester, focal: center, from: 60, to: 48);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_nodeImage(_avatars[0])).width,
      lessThan(centerWidthAtRest * 0.8),
      reason: '先缩到 0.8',
    );

    final avatar = _pickTapAvatar(tester, contributors);
    final target = _nodeCenter(tester, avatar);
    // 捏合同样算一次拖拽，等过 80ms 防抖再点
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 140)),
    );
    await tester.tapAt(target);
    await tester.pumpAndSettle();

    final settled = _nodeCenter(tester, avatar);
    final width = tester.getRect(_nodeImage(avatar)).width;
    final ratio = width / centerWidthAtRest;
    debugPrint('[补缩放] 居中误差=${(settled - center).distance.toStringAsFixed(2)} '
        '宽=${width.toStringAsFixed(2)} 比值=${ratio.toStringAsFixed(3)}'
        '（预期 1.04*1.45=1.508）');

    expect((settled - center).distance, lessThanOrEqualTo(2));
    expect(ratio, closeTo(1.04 * 1.45, 0.05));
  });

  testWidgets('极限拖拽：1.5× 硬上限保证簇不会整簇出卡，松手后弹回', (tester) async {
    final contributors = _contributors();
    await tester.pumpWidget(_app(contributors));
    await tester.pumpAndSettle();
    final center = _viewportCenter(tester);
    final card = tester.getRect(find.byType(ContributorHoneycomb));
    // 静止时中心节点 scale = 1.22，用它反推直径
    final diameter = tester.getRect(_nodeImage(_avatars[0])).width / 1.22;

    int visibleNodes() => contributors
        .where(
          (contributor) =>
              tester.getRect(_nodeImage(_avatarOf(contributor))).overlaps(card),
        )
        .length;

    final atRest = visibleNodes();

    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    var timeStamp = Duration.zero;
    for (var index = 0; index < 20; index++) {
      timeStamp += const Duration(milliseconds: 16);
      await gesture.moveBy(const Offset(35, 0), timeStamp: timeStamp);
      await tester.pump(const Duration(milliseconds: 16));
    }
    final visibleDuringDrag = visibleNodes();
    final during = _nodeCenter(tester, _avatars[0]) - center;

    // 硬上限 = 1.5 × 拖拽半径，拖动中的可见位移 = R(1.5 × limit)
    final limit = 2.64575131 * 1.3 * 1.05 * diameter;
    final norm = limit * 1.5 / (diameter * 1.3);
    final focus = 1 / (1 + norm * norm * 0.64);
    final expected = limit * 1.5 * (1 - 0.26 * (1 - focus));
    debugPrint(
      '[出界] 拖 700px 后可见节点=$visibleDuringDrag/${contributors.length} '
      '中心节点偏移=${during.dx.toStringAsFixed(1)} '
      '硬上限位移≈${expected.toStringAsFixed(1)}（limit=${limit.toStringAsFixed(1)}）',
    );

    expect(
      visibleDuringDrag,
      greaterThan(0),
      reason: '1.5× 半径硬上限：簇至少要露出一角，不允许整簇出卡',
    );
    expect(
      during.dx,
      closeTo(expected, 3),
      reason: '拖动中的位移应被硬上限截住（再多拖也只是顶在护栏上）',
    );
    expect(during.dy.abs(), lessThan(1));

    timeStamp += const Duration(milliseconds: 300);
    await gesture.up(timeStamp: timeStamp);
    await tester.pump();

    var elapsed = Duration.zero;
    Duration? firstVisible;
    var lastMovingAt = Duration.zero;
    Offset? last;
    for (var frame = 0; frame < 160; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      elapsed += const Duration(milliseconds: 16);
      if (firstVisible == null && visibleNodes() > 0) {
        firstVisible = elapsed;
      }
      final current = _nodeCenter(tester, _avatars[0]);
      if (last != null && (current - last).distance > 0.5) {
        lastMovingAt = elapsed;
      }
      last = current;
    }
    final settledVisible = visibleNodes();
    debugPrint(
      '[出界] 松手后首个可见帧=$firstVisible '
      '最后明显位移帧=$lastMovingAt '
      '静止后可见节点=$settledVisible/${contributors.length}（静止态 $atRest）',
    );

    expect(firstVisible, isNotNull, reason: '弹簧应当把它拉回卡片');
    expect(lastMovingAt, lessThan(const Duration(seconds: 2)));
    expect(
      settledVisible,
      greaterThan(visibleDuringDrag),
      reason: '回弹后应有更多节点回到卡片内',
    );
  });
}
