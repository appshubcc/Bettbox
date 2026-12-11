import 'package:bett_box/widgets/contributor_honeycomb.dart';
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
}
