// 蜂窝式贡献者墙。
//
// 几何算法（轴向坐标、环生成、末环镜像填充、pitch、缩放/透明度曲线、
// 直径自适应）移植自 BiliPai：
// https://github.com/jay3-yy/BiliPai/blob/main/app/src/main/java/com/android/purebilibili/feature/settings/ui/AboutDevelopersHoneycomb.kt
// BiliPai 与 Bettbox 同为 GPL-3.0。这里只保留「蜂窝」形态，去掉了列表切换与
// 全屏卡片；交互按「卡片区域内全量接管拖拽」的场景重写：无论是否聚焦、是否
// 缩放，卡片内的任何拖拽都用于平移蜂窝，页面滚动必须挪到卡片外进行。

import 'dart:math' as math;
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 贡献者信息（头像资源路径 + 昵称 + 可选主页）。
@immutable
class Contributor {
  final String avatar;
  final String name;

  /// GitHub 主页；null 表示没有可跳转的主页。
  final String? link;

  const Contributor({required this.avatar, required this.name, this.link});
}

/// 蜂窝贡献者墙。
///
/// 卡片区域全量接管拖拽：卡片内任何拖拽（鼠标只认左键，滚轮不拦）都用来
/// 平移蜂窝，外层列表不再抢走纵向手势（页面滚动需在卡片外进行）。
/// 点击头像 → 该节点放大到 1.45x 并平移到视口中心（不改 zoom）；一旦开始拖拽
/// 就撤销放大；双指捏合缩放 0.72x~1.65x；相机离开静止态或仍有聚焦节点时，
/// 右上角出现回正按钮。
///
/// 跟随关系：底部胶囊与描边跟「几何焦点」——离视口中心最近的节点，拖拽、
/// 缩放、惯性中每帧重算；1.45x 放大只跟「点击目标」[_focused]，拖拽即清空。
class ContributorHoneycomb extends StatefulWidget {
  final List<Contributor> contributors;
  final double? height;

  const ContributorHoneycomb({
    super.key,
    required this.contributors,
    this.height,
  });

  @override
  State<ContributorHoneycomb> createState() => _ContributorHoneycombState();
}

// —— 蜂窝几何参数（数值与 BiliPai 保持一致）——
const double _pitchRatio = 1.30; // 相邻头像中心距 = 头像直径 * 1.30
const double _rowYRatio = 0.86602540378; // sqrt(3) / 2
const double _centerBoostScale = 1.22; // 正中心节点的最大倍率
const double _edgeFloorScale = 0.55; // 边缘节点的最小倍率
const double _pullInStrength = 0.26; // 远离中心时的向心收拢强度
const double _curveFalloff = 0.64; // focus 曲线的衰减系数
const double _edgeFadeStart = 2.75; // 开始淡出的 norm
const double _edgeFadeEnd = 4.25; // 淡出结束的 norm
const double _edgeMinAlpha = 0.80;

// —— 相机 ——
const double _minZoom = 0.72;
const double _maxZoom = 1.65;

/// 点击目标在自身当前倍率上的额外放大（1.45x）。
/// 胶囊/高亮不看它，只有「点了但还没拖走」的那个节点吃这个倍率。
const double _heroScale = 1.45;

// —— 尺寸策略 ——
const double _maxDiameter = 54;
const double _edgePadding = 8;
const double _pillReserve = 40; // 底部胶囊预留高度
const double _heightCompact = 272; // 宽度 < 340
const double _heightDefault = 300;
const double _heightWide = 332; // 宽度 >= 600

// —— 交互 ——
const double _tapSlop = 12;
const double _minTapRadius = 18; // 最小点击半径，保证小头像的触控热区不小于 36dp
const double _returnButtonSize = 34;
const Duration _focusDuration = Duration(milliseconds: 280);
const Duration _settleDuration = Duration(milliseconds: 300);
const Duration _pillDuration = Duration(milliseconds: 200);
const Duration _returnButtonDuration = Duration(milliseconds: 220);
const double _haloAlpha = 0.08;

// —— 惯性 / 径向阻尼 / 橡皮筋（对齐 BiliPai）——
const double _flingMinVelocity = 40;
const double _flingMaxVelocity = 4200;
const double _flingStopVelocity = 20; // 衰减到该速度即静止
/// 指数衰减系数（1/s）。标定：v0/k = 1000/3.2 = 312.5px，
/// 即 1000px/s 的甩动滑行约 312px（目标 250~350px）。
const double _flingDecayK = 3.2;
const double _panDampingBase = 140;
const double _panDampingSlope = 1.35;

/// 拖拽半径 = 簇最远节点半径 * 该系数（1.05 保证最外圈节点也能拖到正中）。
const double _panRadiusFactor = 1.05;

/// 出界硬上限：最多拖到半径的 1.5 倍，之后手指再动也不再位移。
/// 渐近阻尼只保证「越拖越沉」，没有上界时可以把簇整簇拖出卡片。
const double _panHardMaxFactor = 1.5;

/// 捏合橡皮筋区间：0.72-0.12 = 0.60 ~ 1.65+0.20 = 1.85。
const double _rubberMinZoom = 0.60;
const double _rubberMaxZoom = 1.85;

/// 已越界时的增量折减系数。
const double _rubberZoomFactor = 0.35;
const double _springStiffness = 420;
const double _springDampingRatio = 0.86;

/// 位移超过该值时鼠标光标从 grab 切成 grabbing（点击不触发）。
const double _dragCursorSlop = 6;

/// 点击防抖：拖拽结束后这段时间内的点击一律丢弃，避免甩动松手后
/// 手指擦过屏幕误触发聚焦。
const Duration _clickGuard = Duration(milliseconds: 80);

/// 「已居中」判定：到视口中心的距离不超过 pitch 的这个比例。
const double _centeredRatio = 0.34;

/// 缩小态（zoom < 1）的 overview 混合：中心不再过度放大、暗角不再过重。
const double _overviewCenterScale = 0.92;
const double _overviewScaleWeight = 0.65;
const double _overviewAlphaWeight = 0.85;

/// 点击居中时若缩得太小，顺手补一点缩放（BiliPai: zoom < 0.96 → 1.04）。
const double _clickZoomFloor = 0.96;
const double _clickZoomTarget = 1.04;

/// 六边形环的 6 个方向，从 (0, -ring) 出发绕一圈。
const List<(int, int)> _ringDirections = [
  (1, 0),
  (0, 1),
  (-1, 1),
  (-1, 0),
  (0, -1),
  (1, -1),
];

/// 轴向坐标转单位偏移，pitch = 1 时即为蜂窝骨架。
Offset _axialToUnit(int q, int r) {
  return Offset(q + r * 0.5, r * _rowYRatio);
}

/// 生成第 [ring] 环的全部轴向坐标（6 * ring 个）。
List<(int, int)> _buildRing(int ring) {
  if (ring <= 0) return const [(0, 0)];
  final result = <(int, int)>[];
  var q = 0;
  var r = -ring;
  for (final direction in _ringDirections) {
    for (var step = 0; step < ring; step++) {
      result.add((q, r));
      q += direction.$1;
      r += direction.$2;
    }
  }
  return result;
}

/// 末环不满时的取点策略：按 (|2q+r|, |r|) 分组做横纵镜像，
/// 组按到中心的距离升序取整组，组内只取一部分时按极角均匀抽样，
/// 这样蜂窝始终居中、并向上下两端收窄。
List<(int, int)> _pickPartialRing(List<(int, int)> slots, int count) {
  final groups = <(int, int), List<(int, int)>>{};
  for (final slot in slots) {
    final key = ((2 * slot.$1 + slot.$2).abs(), slot.$2.abs());
    groups.putIfAbsent(key, () => <(int, int)>[]).add(slot);
  }
  final keys = groups.keys.toList()
    ..sort((a, b) {
      final distanceA = a.$1 * a.$1 + 3 * a.$2 * a.$2;
      final distanceB = b.$1 * b.$1 + 3 * b.$2 * b.$2;
      if (distanceA != distanceB) return distanceA.compareTo(distanceB);
      return a.$1.compareTo(b.$1);
    });

  final picked = <(int, int)>[];
  for (final key in keys) {
    final remaining = count - picked.length;
    if (remaining <= 0) break;
    final group = groups[key]!;
    if (remaining >= group.length) {
      picked.addAll(group);
      continue;
    }
    final ordered = group.toList()
      ..sort((a, b) {
        final unitA = _axialToUnit(a.$1, a.$2);
        final unitB = _axialToUnit(b.$1, b.$2);
        return math
            .atan2(unitA.dy, unitA.dx)
            .compareTo(math.atan2(unitB.dy, unitB.dx));
      });
    for (var index = 0; index < remaining; index++) {
      picked.add(ordered[index * ordered.length ~/ remaining]);
    }
  }
  return picked;
}

/// 蜂窝中的一个节点（贡献者 + 骨架坐标）。
@immutable
class _HexNode {
  final Contributor contributor;
  final Offset unit;
  final int ring;

  const _HexNode({
    required this.contributor,
    required this.unit,
    this.ring = 0,
  });
}

/// 某一帧里节点的画面参数（单位：像素 / 倍率）。
@immutable
class _NodeFrame {
  final Offset offset;
  final double scale;
  final double alpha;

  const _NodeFrame({
    required this.offset,
    required this.scale,
    required this.alpha,
  });
}

/// 节点的一帧布局结果，含命中测试需要的中心与半径。
@immutable
class _NodeEntry {
  final _HexNode node;
  final _NodeFrame frame;
  final Offset center;
  final double radius;

  const _NodeEntry({
    required this.node,
    required this.frame,
    required this.center,
    required this.radius,
  });
}

/// 相机：平移（像素）+ 缩放。
@immutable
class _Camera {
  final Offset pan;
  final double zoom;

  const _Camera({this.pan = Offset.zero, this.zoom = 1});

  static const _Camera rest = _Camera();

  static _Camera lerp(_Camera a, _Camera b, double t) {
    return _Camera(
      pan: Offset.lerp(a.pan, b.pan, t) ?? b.pan,
      zoom: lerpDouble(a.zoom, b.zoom, t) ?? b.zoom,
    );
  }

  bool equals(_Camera other) => pan == other.pan && zoom == other.zoom;
}

/// 当前布局的几何缓存，供手势回调复用（避免在回调里重新推导）。
@immutable
class _Metrics {
  final Offset center;
  final double diameter;
  final double pitch;

  /// 所有节点 `|unit|` 的最大值（pitch 的倍数），决定可拖拽半径。
  final double clusterMaxUnit;
  final Size size;

  const _Metrics({
    required this.center,
    required this.diameter,
    required this.pitch,
    required this.clusterMaxUnit,
    required this.size,
  });
}

/// 指针松手后的物理动画阶段。
enum _PhysicsPhase { idle, fling, spring }

class _ContributorHoneycombState extends State<ContributorHoneycomb>
    with TickerProviderStateMixin {
  late List<_HexNode> _nodes;
  final ValueNotifier<_Camera> _camera = ValueNotifier(_Camera.rest);
  late final AnimationController _motion = AnimationController(vsync: this);

  /// 点击目标的放大进度（0~1），由 [_heroMotion] 驱动；
  /// 只作用在这一个节点上，拖拽开始即归零。
  final ValueNotifier<double> _heroBoost = ValueNotifier(0);
  late final AnimationController _heroMotion = AnimationController(
    vsync: this,
    duration: _focusDuration,
  );
  late final Map<Type, GestureRecognizerFactory> _gestures = {
    _HoneycombScaleGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<_HoneycombScaleGestureRecognizer>(
          _HoneycombScaleGestureRecognizer.new,
          (instance) {
            instance
              ..onStart = _handleScaleStart
              ..onUpdate = _handleScaleUpdate
              ..onEnd = _handleScaleEnd;
          },
        ),
  };

  _Camera _motionFrom = _Camera.rest;
  _Camera _motionTo = _Camera.rest;
  Curve _motionCurve = Curves.easeOutCubic;

  // —— 惯性 / 回弹（松手后的物理动画）——
  /// 值域 0~1，映射到 [_physicsSpan] 秒；每帧在 [_handlePhysicsTick] 里解析求值。
  late final AnimationController _physics = AnimationController(vsync: this);
  _PhysicsPhase _physicsPhase = _PhysicsPhase.idle;
  double _physicsSpan = 0;
  Offset _flingFrom = Offset.zero;
  Offset _flingVelocity = Offset.zero;
  double _flingZoom = 1;
  SpringSimulation? _springX;
  SpringSimulation? _springY;
  SpringSimulation? _springZoom;

  /// 点击目标：只负责 1.45x 放大和「把它移到视口中心」，
  /// 不参与胶囊/高亮的归属（那两者跟几何焦点）；拖拽开始即清空。
  _HexNode? _focused;

  /// 上一帧的几何焦点，用于拖拽中切换时给一次触觉反馈。
  _HexNode? _nearest;

  /// 上一次相机变化时的几何焦点下标（触觉去重用）。
  int? _nearestIndex;

  /// 上一次拖拽结束的时刻，点击防抖用。
  DateTime _lastDragEndedAt = DateTime.fromMillisecondsSinceEpoch(0);
  _HexNode? _hovered;
  bool _reduceMotion = false;

  List<_NodeEntry> _entries = const [];
  _Metrics? _metrics;

  // 手势状态
  final Set<int> _downPointers = <int>{};
  int? _tapPointer;
  Offset? _tapOrigin;
  Offset _gestureFocal = Offset.zero;
  Offset _gestureStartFocal = Offset.zero;
  double _gestureStartZoom = 1;

  /// 本次手势的最大位移，用来区分「点击」和「拖拽」：点击不触发惯性。
  double _gestureTravel = 0;

  /// 本次手势是否出现过多指（多指松手不产生惯性）。
  bool _gestureHadMultiplePointers = false;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _nodes = _buildNodes(widget.contributors);
    _motion.addListener(_handleMotionTick);
    _heroMotion.addListener(_handleHeroTick);
    _physics.addListener(_handlePhysicsTick);
    _camera.addListener(_handleCameraTick);
  }

  @override
  void didUpdateWidget(covariant ContributorHoneycomb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_sameContributors(oldWidget.contributors, widget.contributors)) return;
    // 贡献者集合变化时重建骨架并复位：旧的聚焦目标可能已经不存在。
    _nodes = _buildNodes(widget.contributors);
    _focused = null;
    _hovered = null;
    _nearest = null;
    _nearestIndex = null;
    _motion.stop();
    _stopPhysics();
    _heroMotion.stop();
    _heroBoost.value = 0;
    _camera.value = _Camera.rest;
  }

  @override
  void dispose() {
    _motion.removeListener(_handleMotionTick);
    _motion.dispose();
    _physics.removeListener(_handlePhysicsTick);
    _physics.dispose();
    _heroMotion.removeListener(_handleHeroTick);
    _heroMotion.dispose();
    _heroBoost.dispose();
    _camera.removeListener(_handleCameraTick);
    _camera.dispose();
    super.dispose();
  }

  void _handleHeroTick() {
    _heroBoost.value = _heroMotion.value;
  }

  static List<_HexNode> _buildNodes(List<Contributor> contributors) {
    if (contributors.isEmpty) return const [];
    final nodes = <_HexNode>[
      _HexNode(contributor: contributors.first, unit: Offset.zero),
    ];
    var index = 1;
    var ring = 1;
    while (index < contributors.length) {
      final slots = _buildRing(ring);
      final remaining = contributors.length - index;
      final picked = remaining >= slots.length
          ? slots
          : _pickPartialRing(slots, remaining);
      for (final coord in picked) {
        nodes.add(
          _HexNode(
            contributor: contributors[index],
            unit: _axialToUnit(coord.$1, coord.$2),
            ring: ring,
          ),
        );
        index++;
      }
      ring++;
    }
    // 骨架必须一人一格：漏人/重复都会让头像和名字错位
    assert(nodes.length == contributors.length);
    assert(nodes.map((node) => node.unit).toSet().length == nodes.length);
    return nodes;
  }

  /// 关于页每次重建都会 shuffle 出新对象，因此按内容比较，避免无谓复位。
  static bool _sameContributors(List<Contributor> a, List<Contributor> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].avatar != b[i].avatar ||
          a[i].name != b[i].name ||
          a[i].link != b[i].link) {
        return false;
      }
    }
    return true;
  }

  void _handleMotionTick() {
    final t = _motionCurve.transform(_motion.value);
    _camera.value = _Camera.lerp(_motionFrom, _motionTo, t);
  }

  /// 当前相机下离视口中心最近的节点下标（没有布局信息时返回 null）。
  int? _nearestIndexAt(_Camera camera) {
    final metrics = _metrics;
    if (metrics == null || _nodes.isEmpty) return null;
    var index = 0;
    var best = double.infinity;
    for (var i = 0; i < _nodes.length; i++) {
      final distance = _resolveFrame(
        _nodes[i],
        camera,
        metrics.pitch,
      ).offset.distance;
      if (distance < best) {
        best = distance;
        index = i;
      }
    }
    return index;
  }

  /// 相机变化（拖拽 / 缩放 / 惯性）：几何焦点换人时给一次轻反馈。
  ///
  /// 放在监听回调里而不是 build 里：build 是纯计算，主题切换、
  /// 胶囊 AnimatedSwitcher 之类的无关重建不该重复触发震动。
  void _handleCameraTick() {
    final index = _nearestIndexAt(_camera.value);
    if (index == null) return;
    final changed = _nearestIndex != null && index != _nearestIndex;
    // 只有用户主动拖拽才反馈；程序性居中/回弹动画（_dragging=false）不震
    if (changed && _dragging) HapticFeedback.selectionClick();
    _nearestIndex = index;
  }

  /// 缩小态（zoom < 1）的 overview 混合量：zoom = 1 时为 0。
  double _overviewBlend(double zoom) =>
      clampDouble((1 - zoom) / (1 - _minZoom), 0, 1);

  /// 焦距权重：距离视口中心越近越大，1 表示正中心。
  double _focusWeight(double norm) => 1 / (1 + norm * norm * _curveFalloff);

  /// pull 收拢系数；缩到 overview 时收拢减弱。
  double _pullStrength(double zoom) =>
      _pullInStrength * (1 - _overviewBlend(zoom));

  _NodeFrame _resolveFrame(_HexNode node, _Camera camera, double pitch) {
    final raw = node.unit * pitch * camera.zoom + camera.pan;
    final norm = pitch <= 0 ? 0.0 : raw.distance / pitch;
    final focus = _focusWeight(norm);
    final overviewBlend = _overviewBlend(camera.zoom);
    // 缩小态把中心节点的倍率往 0.92 拉，避免 overview 下中心头像胖得离谱
    final positionScale =
        _edgeFloorScale + (_centerBoostScale - _edgeFloorScale) * focus;
    final scale =
        (lerpDouble(
              positionScale,
              _overviewCenterScale,
              overviewBlend * _overviewScaleWeight,
            ) ??
            positionScale) *
        camera.zoom;
    final pull = 1 - _pullStrength(camera.zoom) * (1 - focus);
    final baseAlpha = norm <= _edgeFadeStart
        ? 1.0
        : lerpDouble(
                1,
                _edgeMinAlpha,
                clampDouble(
                  (norm - _edgeFadeStart) / (_edgeFadeEnd - _edgeFadeStart),
                  0,
                  1,
                ),
              ) ??
              _edgeMinAlpha;
    // overview 下暗角也回一点，别把边缘节点压得太暗
    final alpha =
        lerpDouble(baseAlpha, 1, overviewBlend * _overviewAlphaWeight) ??
        baseAlpha;
    return _NodeFrame(offset: raw * pull, scale: scale, alpha: alpha);
  }

  /// 静止态（pan=0 / zoom=1 / pitch=1.30）下所有节点的最大半跨度，
  /// 单位为「头像直径」。
  ({double x, double y}) _restingHalfExtents() {
    var halfX = 0.0;
    var halfY = 0.0;
    for (final node in _nodes) {
      final frame = _resolveFrame(node, _Camera.rest, _pitchRatio);
      final radius = frame.scale / 2;
      halfX = math.max(halfX, frame.offset.dx.abs() + radius);
      halfY = math.max(halfY, frame.offset.dy.abs() + radius);
    }
    return (x: halfX, y: halfY);
  }

  double _resolveDiameter(
    double width,
    double contentHeight,
    ({double x, double y}) half,
  ) {
    final byWidth = (width / 2 - _edgePadding) / math.max(half.x, 0.0001);
    final byHeight =
        (contentHeight / 2 - _edgePadding) / math.max(half.y, 0.0001);
    return clampDouble(
      math.min(_maxDiameter, math.min(byWidth, byHeight)),
      1,
      _maxDiameter,
    );
  }

  double _resolveHeight(double width) {
    final explicit = widget.height;
    if (explicit != null) return explicit;
    if (width >= 600) return _heightWide;
    if (width < 340) return _heightCompact;
    return _heightDefault;
  }

  /// 簇最外圈节点的半径（pitch 的倍数）：拖拽半径就是它再乘 1.05。
  double _clusterMaxUnit() {
    var maxUnit = 0.0;
    for (final node in _nodes) {
      maxUnit = math.max(maxUnit, node.unit.distance);
    }
    return maxUnit;
  }

  /// 拖拽半径：簇最远节点到中心的距离再留 5% 余量，
  /// 保证最外圈节点也能被拖到视口正中心（居中误差为 0）。
  double _maxPanRadius(_Metrics metrics, double zoom) =>
      metrics.clusterMaxUnit * metrics.pitch * zoom * _panRadiusFactor;

  /// 把屏幕位移还原成「未经 pull 收拢」的原始位移：
  /// 二分求解 r，使 `r * pull(r / pitch) == screen.distance`。
  /// 两指中点下的内容在缩放前后保持不动，靠的就是这个反解。
  Offset _unprojectOffset(Offset screen, double zoom, double pitch) {
    final distance = screen.distance;
    if (distance == 0 || pitch <= 0) return screen;
    final strength = _pullStrength(zoom);
    if (strength <= 0) return screen;
    var low = distance;
    var high = distance / (1 - strength);
    for (var i = 0; i < 10; i++) {
      final mid = (low + high) / 2;
      final projected = mid * (1 - strength * (1 - _focusWeight(mid / pitch)));
      if (projected < distance) {
        low = mid;
      } else {
        high = mid;
      }
    }
    final raw = (low + high) / 2;
    return screen * (raw / distance);
  }

  /// 聚焦放大不能顶出卡片：按节点中心到四条边的最小距离反推最大倍率。
  double _maxBoostFor(Offset center, double radius, Size size) {
    if (radius <= 0) return 1;
    final space = math.min(
      math.min(center.dx, size.width - center.dx),
      math.min(center.dy, size.height - center.dy),
    );
    return math.max(1, (space - 2) / radius);
  }

  // —— 手势 ——

  void _handlePointerDown(PointerDownEvent event) {
    // 鼠标只认左键：右键/中键既不拖拽也不触发点击
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons != kPrimaryButton) {
      return;
    }
    _downPointers.add(event.pointer);
    if (_downPointers.length > 1) {
      // 多指落下时取消待判定的点击，交给缩放手势
      _tapPointer = null;
      _tapOrigin = null;
      return;
    }
    _tapPointer = event.pointer;
    _tapOrigin = event.localPosition;
  }

  void _handlePointerUp(PointerUpEvent event) {
    _downPointers.remove(event.pointer);
    if (_tapPointer != event.pointer) return;
    final origin = _tapOrigin;
    _tapPointer = null;
    _tapOrigin = null;
    if (origin == null) return;
    if ((event.localPosition - origin).distance > _tapSlop) return;
    _handleTap(event.localPosition);
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _downPointers.remove(event.pointer);
    _setDragging(false);
    if (_tapPointer != event.pointer) return;
    _tapPointer = null;
    _tapOrigin = null;
  }

  void _handleHover(PointerHoverEvent event) {
    if (_focused != null) return;
    final hit = _hitTest(event.localPosition);
    if (identical(hit, _hovered)) return;
    setState(() => _hovered = hit?.node);
  }

  _NodeEntry? _hitTest(Offset position) {
    _NodeEntry? hit;
    for (final entry in _entries) {
      // 小头像的视觉直径可能不到 36dp，热区至少撑到这个大小
      final radius = math.max(entry.radius, _minTapRadius);
      if ((position - entry.center).distance > radius) continue;
      // 取绘制顺序最上层的节点
      if (hit == null || entry.frame.scale > hit.frame.scale) hit = entry;
    }
    return hit;
  }

  void _handleTap(Offset position) {
    // 甩动松手后的擦屏不算点击（BiliPai 的 80ms 防抖）
    if (_dragging) return;
    if (DateTime.now().difference(_lastDragEndedAt) < _clickGuard) return;
    final hit = _hitTest(position);
    if (hit == null) {
      // 空白处点击：聚焦态下退出聚焦
      if (_focused != null) _resetToRest();
      return;
    }
    _activateNode(hit);
  }

  /// 点头像：已经居中（几何判定）才开链接；否则放大并把它送到视口中心。
  void _activateNode(_NodeEntry entry) {
    final node = entry.node;
    final pitch = _metrics?.pitch ?? 0;
    final alreadyCentered =
        identical(node, _nearest) &&
        entry.frame.offset.distance <= pitch * _centeredRatio;
    if (alreadyCentered) {
      final link = node.contributor.link;
      // 已居中的节点再点才打开主页；没有主页就保持原样，不再重放动画
      if (link != null) globalState.openUrl(link);
      return;
    }
    _focusNode(node);
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _motion.stop();
    _stopPhysics();
    _gestureFocal = details.localFocalPoint;
    _gestureStartFocal = details.localFocalPoint;
    _gestureStartZoom = _camera.value.zoom;
    _gestureTravel = 0;
    _gestureHadMultiplePointers = false;
    // 手势开始时先对齐一次焦点下标，避免第一帧误判为「换人」
    _nearestIndex = _nearestIndexAt(_camera.value);
    _setDragging(false);
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final metrics = _metrics;
    if (metrics == null) return;
    _gestureTravel = math.max(
      _gestureTravel,
      (details.localFocalPoint - _gestureStartFocal).distance,
    );
    // 只有真正拖起来才切 grabbing 光标，点击（位移很小）保持 grab
    if (!_dragging &&
        (details.pointerCount > 1 ||
            (details.localFocalPoint - _gestureStartFocal).distance >
                _dragCursorSlop)) {
      _setDragging(true);
      // 真的拖起来了：撤销点击放大，胶囊完全交还给几何焦点
      _clearPicked();
    }
    final current = _camera.value;
    final focalDelta = details.localFocalPoint - _gestureFocal;
    var zoom = current.zoom;
    if (details.pointerCount > 1) {
      _gestureHadMultiplePointers = true;
      zoom = _resolveGestureZoom(current.zoom, details.scale);
    }
    var pan = current.pan;
    if (zoom != current.zoom) {
      // 捏合锚定：两指中点下的内容缩放前后不动。先把该点反解成
      // 「未收拢位移」，再按新 zoom 重新投影，pull 变形被抵消掉
      final focal = details.localFocalPoint - metrics.center;
      final oldAnchor = _unprojectOffset(focal, current.zoom, metrics.pitch);
      final newAnchor = _unprojectOffset(focal, zoom, metrics.pitch);
      pan = (current.pan - oldAnchor) * (zoom / current.zoom) + newAnchor;
    } else {
      // 径向渐近阻尼：越界后增量按 140/(140+excess*1.35) 打折，越拖越沉
      final limit = _maxPanRadius(metrics, zoom);
      final excess = math.max(0.0, current.pan.distance - limit);
      final damping =
          _panDampingBase / (_panDampingBase + excess * _panDampingSlope);
      pan = current.pan + focalDelta * damping;
      // 硬上限：最多到半径的 1.5 倍，保留橡皮筋手感但不让簇整簇离开卡片
      final hardMax = limit * _panHardMaxFactor;
      if (pan.distance > hardMax) {
        pan = pan * (hardMax / pan.distance);
      }
    }
    _gestureFocal = details.localFocalPoint;
    _camera.value = _Camera(pan: pan, zoom: zoom);
  }

  /// 捏合缩放：区间内 1:1 跟手；已越界后增量只走 0.35 折（橡皮筋），
  /// 整体限制在 [_rubberMinZoom] ~ [_rubberMaxZoom]。
  double _resolveGestureZoom(double current, double scale) {
    final raw = _gestureStartZoom * scale;
    var next = raw;
    if (current < _minZoom || current > _maxZoom) {
      final change = current == 0 ? 1.0 : raw / current;
      next = current * (1 + (change - 1) * _rubberZoomFactor);
    }
    return clampDouble(next, _rubberMinZoom, _rubberMaxZoom);
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _setDragging(false);
    final metrics = _metrics;
    if (metrics == null) return;
    final current = _camera.value;
    final velocity = details.velocity.pixelsPerSecond;

    // 越界不瞬移：缩放弹簧回 0.72~1.65，平移弹簧回半径内
    final zoomTarget = clampDouble(current.zoom, _minZoom, _maxZoom);
    final limit = _maxPanRadius(metrics, current.zoom);
    final panTarget = current.pan.distance > limit
        ? current.pan * (limit / current.pan.distance)
        : current.pan;
    if (zoomTarget != current.zoom || panTarget != current.pan) {
      _startSpring(
        pan: current.pan,
        velocity: velocity,
        panTarget: panTarget,
        zoom: current.zoom,
        zoomTarget: zoomTarget,
      );
      return;
    }
    // 多指松手、位移没超过点击阈值都不做惯性（点击抖动不能顶掉居中动画）
    if (_gestureHadMultiplePointers ||
        _gestureTravel <= _tapSlop ||
        velocity.distance <= _flingMinVelocity) {
      return;
    }
    _startFling(velocity, current.zoom);
  }

  // —— 惯性 / 弹簧 ——

  void _handlePhysicsTick() {
    final metrics = _metrics;
    if (metrics == null) {
      _stopPhysics();
      return;
    }
    final t = _physics.value * _physicsSpan;
    switch (_physicsPhase) {
      case _PhysicsPhase.idle:
        break;
      case _PhysicsPhase.fling:
        // 二维指数衰减积分：位置增量 = -v0/k·(e^(-kt)-1)
        final decay = (1 - math.exp(-_flingDecayK * t)) / _flingDecayK;
        final pan = _flingFrom + _flingVelocity * decay;
        final limit = _maxPanRadius(metrics, _flingZoom);
        if (pan.distance > limit) {
          // 滑出半径：带着当前速度切弹簧收敛到半径上，不硬停
          _startSpring(
            pan: pan,
            velocity: _flingVelocity * math.exp(-_flingDecayK * t),
            panTarget: pan * (limit / pan.distance),
            zoom: _flingZoom,
            zoomTarget: _flingZoom,
          );
          return;
        }
        _camera.value = _Camera(pan: pan, zoom: _flingZoom);
      case _PhysicsPhase.spring:
        _camera.value = _Camera(
          pan: Offset(_springX!.x(t), _springY!.x(t)),
          zoom: clampDouble(_springZoom!.x(t), _rubberMinZoom, _rubberMaxZoom),
        );
        if (_springX!.isDone(t) &&
            _springY!.isDone(t) &&
            _springZoom!.isDone(t)) {
          _stopPhysics();
        }
    }
  }

  /// 指数衰减惯性：v(t) = v0·e^(-kt)，x/y 各自独立积分。
  void _startFling(Offset velocity, double zoom) {
    final clamped = Offset(
      clampDouble(velocity.dx, -_flingMaxVelocity, _flingMaxVelocity),
      clampDouble(velocity.dy, -_flingMaxVelocity, _flingMaxVelocity),
    );
    final speed = clamped.distance;
    if (speed < _flingMinVelocity) return;
    _motion.stop();
    _flingFrom = _camera.value.pan;
    _flingVelocity = clamped;
    _flingZoom = zoom;
    _physicsPhase = _PhysicsPhase.fling;
    // 衰减到 _flingStopVelocity 即视为静止
    _physicsSpan = math.max(
      0.05,
      math.log(speed / _flingStopVelocity) / _flingDecayK,
    );
    _runPhysics();
  }

  /// 弹簧收敛到合法位置 / 缩放（0.86 阻尼、420 刚度）。
  void _startSpring({
    required Offset pan,
    required Offset velocity,
    required Offset panTarget,
    required double zoom,
    required double zoomTarget,
  }) {
    final spring = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: _springStiffness,
      ratio: _springDampingRatio,
    );
    _springX = SpringSimulation(spring, pan.dx, panTarget.dx, velocity.dx);
    _springY = SpringSimulation(spring, pan.dy, panTarget.dy, velocity.dy);
    _springZoom = SpringSimulation(spring, zoom, zoomTarget, 0);
    _physicsPhase = _PhysicsPhase.spring;
    _physicsSpan = _springSpan(_springX!, _springY!, _springZoom!);
    _runPhysics();
  }

  /// 弹簧时长：按 1/120s 步进，找到三条曲线都收敛的时刻。
  double _springSpan(Simulation a, Simulation b, Simulation c) {
    var t = 0.0;
    while (t < 2) {
      t += 1 / 120;
      if (a.isDone(t) && b.isDone(t) && c.isDone(t)) return t;
    }
    return t;
  }

  void _runPhysics() {
    _physics.stop();
    _physics.duration = Duration(
      microseconds: math.max(1, (_physicsSpan * 1000000).round()),
    );
    _physics.forward(from: 0);
  }

  void _stopPhysics() {
    _physicsPhase = _PhysicsPhase.idle;
    _physics.stop();
  }

  /// 光标状态：真正拖起来时切 grabbing，点击不闪；结束时刻用于点击防抖。
  void _setDragging(bool value) {
    if (_dragging == value) return;
    if (!value) _lastDragEndedAt = DateTime.now();
    setState(() => _dragging = value);
  }

  // —— 状态切换 ——

  /// 点节点：放大到 1.45x，并把该节点平移到视口中心（不改 zoom）。
  /// 居中后几何焦点正好落在它身上，底部胶囊自然显示它的名字。
  void _focusNode(_HexNode node) {
    if (!identical(_focused, node)) {
      setState(() => _focused = node);
      _heroMotion.stop();
      if (_reduceMotion) {
        _heroBoost.value = 1;
      } else {
        _heroMotion.forward(from: 0);
      }
    } else if (_heroMotion.value < 1) {
      // 重复聚焦同一节点：把放大动画走完即可
      _heroMotion.forward();
    }
    final metrics = _metrics;
    if (metrics == null) return;
    final zoom = _camera.value.zoom;
    // 缩得太小的话顺手补一点，避免点完还是「一片小点」
    final targetZoom = zoom < _clickZoomFloor ? _clickZoomTarget : zoom;
    // 节点偏移 = unit * pitch * zoom + pan，pan 取反即可把它移到视口中心；
    // 偏移归零时 pull 收拢系数乘的是零向量，所以这个解是精确的
    final target = Offset(
      -node.unit.dx * metrics.pitch * targetZoom,
      -node.unit.dy * metrics.pitch * targetZoom,
    );
    // 1.05 的拖拽半径天然覆盖最外圈节点，这里只是兜底，不改变居中精度
    final limit = _maxPanRadius(metrics, targetZoom);
    final pan = target.distance > limit
        ? target * (limit / target.distance)
        : target;
    _animateTo(
      _Camera(pan: pan, zoom: targetZoom),
      duration: _focusDuration,
      curve: Curves.easeOutCubic,
    );
  }

  /// 拖拽开始：清掉点击放大（boost），胶囊/描边交还给几何焦点。
  void _clearPicked() {
    if (_focused == null) return;
    setState(() => _focused = null);
    _heroMotion.stop();
    _heroBoost.value = 0;
  }

  void _resetToRest() {
    if (_focused != null) setState(() => _focused = null);
    _heroMotion.stop();
    _heroBoost.value = 0;
    _animateTo(
      _Camera.rest,
      duration: _settleDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _animateTo(
    _Camera target, {
    required Duration duration,
    required Curve curve,
  }) {
    final current = _camera.value;
    if (current.equals(target)) return;
    _motion.stop();
    _stopPhysics();
    if (_reduceMotion) {
      _camera.value = target;
      return;
    }
    _motionFrom = current;
    _motionTo = target;
    _motionCurve = curve;
    _motion.duration = duration;
    _motion.forward(from: 0);
  }

  // —— 绘制 ——

  @override
  Widget build(BuildContext context) {
    _reduceMotion = context.reduceMotion;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : _heightDefault;
        final height = _resolveHeight(width);
        if (_nodes.isEmpty) {
          return SizedBox(height: height, width: double.infinity);
        }
        final contentHeight = math.max(height - _pillReserve, height * 0.6);
        final half = _restingHalfExtents();
        final diameter = _resolveDiameter(width, contentHeight, half);
        final pitch = diameter * _pitchRatio;
        // 视口中心 = 蜂窝内容区中心（底部胶囊预留之上），几何焦点与点击居中都用它
        final center = Offset(width / 2, contentHeight / 2);
        final metrics = _Metrics(
          center: center,
          diameter: diameter,
          pitch: pitch,
          clusterMaxUnit: _clusterMaxUnit(),
          size: Size(width, height),
        );
        // 手势回调读取的派生数据，构建期写入、不触发重建
        _metrics = metrics;
        return SizedBox(
          height: height,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: Listenable.merge([_camera, _heroBoost]),
            builder: (context, _) => _buildCanvas(context, metrics),
          ),
        );
      },
    );
  }

  Widget _buildCanvas(BuildContext context, _Metrics metrics) {
    final camera = _camera.value;
    final focused = _focused;
    final boostProgress = _heroBoost.value;
    final entries = <_NodeEntry>[];
    var nearest = _nodes.first;
    var nearestDistance = double.infinity;
    for (final node in _nodes) {
      final frame = _resolveFrame(node, camera, metrics.pitch);
      final center = metrics.center + frame.offset;
      var scale = frame.scale;
      if (identical(node, focused) && boostProgress > 0) {
        // 只放大聚焦节点，并按到卡片四边的最小距离限幅，保证不出界
        final restRadius = frame.scale * metrics.diameter / 2;
        scale *= math.min(
          1 + (_heroScale - 1) * boostProgress,
          _maxBoostFor(center, restRadius, metrics.size),
        );
      }
      final radius = scale * metrics.diameter / 2;
      entries.add(
        _NodeEntry(
          node: node,
          frame: _NodeFrame(
            offset: frame.offset,
            scale: scale,
            alpha: frame.alpha,
          ),
          center: center,
          radius: radius,
        ),
      );
      // 几何焦点：节点中心到视口中心（metrics.center）的距离最小者
      if (frame.offset.distance < nearestDistance) {
        nearestDistance = frame.offset.distance;
        nearest = node;
      }
    }
    _entries = entries;
    // 胶囊与高亮只跟「几何焦点」：离视口中心最近的节点（拖拽/缩放每帧重算），
    // 1.45x 放大则只跟点击目标。触觉不在这里发，见 [_handleCameraTick]。
    final display = nearest;
    _nearest = nearest;
    // 小节点先画、大节点后画；聚焦节点始终压在最上层
    final paintOrder = entries.toList()
      ..sort((a, b) {
        final focusedA = identical(a.node, focused);
        final focusedB = identical(b.node, focused);
        if (focusedA != focusedB) return focusedA ? 1 : -1;
        return a.frame.scale.compareTo(b.frame.scale);
      });

    return Stack(
      children: [
        Positioned.fill(child: _buildHalo(context)),
        for (final entry in paintOrder)
          Positioned(
            left: entry.center.dx - entry.radius,
            top: entry.center.dy - entry.radius,
            width: entry.radius * 2,
            height: entry.radius * 2,
            child: _buildAvatar(
              context,
              entry,
              diameter: metrics.diameter,
              // 高亮当前几何焦点，与底部胶囊显示的名字保持一致
              highlighted: identical(entry.node, display),
            ),
          ),
        Positioned.fill(
          child: MouseRegion(
            cursor: _resolveCursor(),
            onHover: _handleHover,
            onExit: (_) {
              if (_hovered == null) return;
              setState(() => _hovered = null);
            },
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _handlePointerDown,
              onPointerUp: _handlePointerUp,
              onPointerCancel: _handlePointerCancel,
              // 全量接管拖拽：卡片内任何拖拽都用来平移蜂窝，外层列表不再滚动
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: _gestures,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 6,
          height: 34,
          child: Center(child: _buildPill(context, display)),
        ),
        Positioned(top: 4, right: 4, child: _buildReturnButton(context)),
      ],
    );
  }

  MouseCursor _resolveCursor() {
    // 卡片内始终可拖拽，默认就是 grab；拖动中切 grabbing
    if (_dragging) return SystemMouseCursors.grabbing;
    if (_hovered != null) return SystemMouseCursors.click;
    return SystemMouseCursors.grab;
  }

  Widget _buildHalo(BuildContext context) {
    final colorScheme = context.colorScheme;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.13),
            radius: 0.72,
            colors: [
              colorScheme.primary.withValues(alpha: _haloAlpha),
              colorScheme.primary.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(
    BuildContext context,
    _NodeEntry entry, {
    required double diameter,
    required bool highlighted,
  }) {
    final colorScheme = context.colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (diameter * _centerBoostScale * dpr).ceil();
    final iconSize = math.max(12.0, entry.radius * 0.9);
    final contributor = entry.node.contributor;
    // 有壁纸时描边用壁纸约定的亮/暗自适应色，否则维持 Bettbox 的 outlineVariant
    final borderColor = highlighted
        ? colorScheme.primary
        : WallpaperScope.translucencyOf(context) == null
        ? colorScheme.outlineVariant.withValues(alpha: 0.6)
        : WallpaperScope.borderSideOf(colorScheme).color;
    return Opacity(
      opacity: entry.frame.alpha,
      child: Semantics(
        label: contributor.link == null
            ? contributor.name
            : '${contributor.name}，点击查看 GitHub 主页',
        button: true,
        onTap: () => _activateNode(entry),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor,
              // 中心节点保持 2dp primary；其余 0.8dp，比原来的 0.5 更立得住
              width: highlighted ? 2 : 0.8,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              entry.node.contributor.avatar,
              fit: BoxFit.cover,
              cacheWidth: cacheWidth,
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(
                  color: colorScheme.surfaceContainerHighest,
                  child: Center(
                    child: Icon(
                      Icons.person_rounded,
                      size: iconSize,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(BuildContext context, _HexNode node) {
    final colorScheme = context.colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    const avatarSize = 24.0;
    final link = node.contributor.link;
    final content = Container(
      height: 32,
      padding: EdgeInsets.fromLTRB(4, 4, link == null ? 12 : 8, 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Image.asset(
              node.contributor.avatar,
              width: avatarSize,
              height: avatarSize,
              fit: BoxFit.cover,
              cacheWidth: (avatarSize * dpr).ceil(),
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(
                  color: colorScheme.surfaceContainerHighest,
                  child: SizedBox(
                    width: avatarSize,
                    height: avatarSize,
                    child: Icon(
                      Icons.person_rounded,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 168),
            child: Text(
              node.contributor.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (link != null) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_outward,
              size: 14,
              color: colorScheme.primary.opacity80,
            ),
          ],
        ],
      ),
    );
    // 没有主页时胶囊只是标签，不参与命中测试，避免挡住蜂窝拖拽
    final pill = link == null
        ? IgnorePointer(child: content)
        : InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => globalState.openUrl(link),
            child: content,
          );
    return AnimatedSwitcher(
      duration: _pillDuration,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: MouseRegion(
        key: ValueKey('honeycomb-pill-${node.contributor.name}'),
        cursor: link == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: pill,
      ),
    );
  }

  Widget _buildReturnButton(BuildContext context) {
    final colorScheme = context.colorScheme;
    // 相机离开静止态（拖过/缩放过）或有聚焦节点时都可一键回正
    final visible = _focused != null || !_camera.value.equals(_Camera.rest);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        duration: _returnButtonDuration,
        opacity: visible ? 1 : 0,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Semantics(
            button: true,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            child: GestureDetector(
              onTap: _resetToRest,
              child: Container(
                width: _returnButtonSize,
                height: _returnButtonSize,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                    width: 0.5,
                  ),
                ),
                child: Icon(
                  Icons.my_location,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 指针按下即赢得手势竞技场（静止态与聚焦态都挂）。
///
/// 默认的 ScaleGestureRecognizer 要等移动超过 kPanSlop 才接受，
/// 会被外层 ListView 的纵向拖拽（kTouchSlop 更小）抢先，导致卡片内
/// 纵向拖拽变成滚动页面。这里始终挂着它，卡片区域全量接管拖拽。
///
/// 只接管「拖动」：滚轮/触控板双指滚动不拦（照常滚页面），鼠标只有左键
/// 才认，右键/中键既不拖拽也不触发点击。
class _HoneycombScaleGestureRecognizer extends ScaleGestureRecognizer {
  _HoneycombScaleGestureRecognizer()
    : super(allowedButtonsFilter: _acceptPrimaryButton);

  static bool _acceptPrimaryButton(int buttons) => buttons == kPrimaryButton;

  @override
  bool isPointerPanZoomAllowed(PointerPanZoomStartEvent event) => false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
