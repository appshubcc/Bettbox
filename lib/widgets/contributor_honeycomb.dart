// 蜂窝式贡献者墙。
//
// 几何算法（轴向坐标、环生成、末环镜像填充、pitch、缩放/透明度曲线、
// 直径自适应）移植自 BiliPai：
// https://github.com/jay3-yy/BiliPai/blob/main/app/src/main/java/com/android/purebilibili/feature/settings/ui/AboutDevelopersHoneycomb.kt
// BiliPai 与 Bettbox 同为 GPL-3.0。这里只保留「蜂窝」形态，去掉了列表切换与
// 全屏卡片；交互按「内嵌在设置卡片里、不能吃掉页面滚动」的场景重写。

import 'dart:math' as math;
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';
import 'package:flutter/gestures.dart';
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
/// 静止态整个蜂窝完整可见，且不参与手势竞技场（关于页可以正常上下滚动）；
/// 点击头像进入聚焦态：只把该节点放大到 1.45x（不移动整簇，避免被卡片裁切），
/// 可拖拽平移、双指捏合缩放，右上角按钮回到静止态。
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

/// 聚焦时节点相对自身静止尺寸的目标倍率（1.45x）。
/// 只放大这一个节点、不动相机，整簇才不会被卡片边界裁切。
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
const double _overscrollDamping = 0.32;
const double _flingFactor = 0.12; // 惯性位移 = 速度 * 该系数
const double _flingMinVelocity = 40;
const double _returnButtonSize = 34;
const Duration _focusDuration = Duration(milliseconds: 280);
const Duration _settleDuration = Duration(milliseconds: 300);
const Duration _flingDuration = Duration(milliseconds: 420);
const Duration _pillDuration = Duration(milliseconds: 200);
const Duration _returnButtonDuration = Duration(milliseconds: 220);
const double _haloAlpha = 0.08;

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
  final Offset panLimit;
  final Size size;

  const _Metrics({
    required this.center,
    required this.diameter,
    required this.pitch,
    required this.panLimit,
    required this.size,
  });
}

class _ContributorHoneycombState extends State<ContributorHoneycomb>
    with TickerProviderStateMixin {
  late List<_HexNode> _nodes;
  final ValueNotifier<_Camera> _camera = ValueNotifier(_Camera.rest);
  late final AnimationController _motion = AnimationController(vsync: this);

  /// 聚焦节点的放大进度（0~1），由 [_heroMotion] 驱动；
  /// 只放大这一个节点、不动相机，避免整簇被卡片边界裁切。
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

  _HexNode? _focused;
  _HexNode? _hovered;
  bool _reduceMotion = false;

  List<_NodeEntry> _entries = const [];
  _Metrics? _metrics;

  // 手势状态
  final Set<int> _downPointers = <int>{};
  int? _tapPointer;
  Offset? _tapOrigin;
  Offset _gestureFocal = Offset.zero;
  double _gestureStartZoom = 1;

  @override
  void initState() {
    super.initState();
    _nodes = _buildNodes(widget.contributors);
    _motion.addListener(_handleMotionTick);
    _heroMotion.addListener(_handleHeroTick);
  }

  @override
  void didUpdateWidget(covariant ContributorHoneycomb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_sameContributors(oldWidget.contributors, widget.contributors)) return;
    // 贡献者集合变化时重建骨架并复位：旧的聚焦目标可能已经不存在。
    _nodes = _buildNodes(widget.contributors);
    _focused = null;
    _hovered = null;
    _heroMotion.stop();
    _heroBoost.value = 0;
    _camera.value = _Camera.rest;
  }

  @override
  void dispose() {
    _motion.removeListener(_handleMotionTick);
    _motion.dispose();
    _heroMotion.removeListener(_handleHeroTick);
    _heroMotion.dispose();
    _heroBoost.dispose();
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

  _NodeFrame _resolveFrame(_HexNode node, _Camera camera, double pitch) {
    final raw = node.unit * pitch * camera.zoom + camera.pan;
    final norm = pitch <= 0 ? 0.0 : raw.distance / pitch;
    final focus = 1 / (1 + norm * norm * _curveFalloff);
    final scale =
        (_edgeFloorScale + (_centerBoostScale - _edgeFloorScale) * focus) *
        camera.zoom;
    final pull = 1 - _pullInStrength * (1 - focus);
    final alpha = norm <= _edgeFadeStart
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

  /// 拖拽边界：簇整体可以拖出一点，但不会被拖到完全看不见。
  Offset _resolvePanLimit(
    ({double x, double y}) half,
    double diameter,
    Size size,
  ) {
    return Offset(
      half.x * diameter + size.width * 0.2,
      half.y * diameter + size.height * 0.2,
    );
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
    final hit = _hitTest(position);
    if (hit == null) {
      // 空白处点击：聚焦态下退出聚焦
      if (_focused != null) _resetToRest();
      return;
    }
    _activateNode(hit.node);
  }

  /// 点头像：未聚焦时只做放大聚焦；已经聚焦（且 link 不为空）才打开主页。
  void _activateNode(_HexNode node) {
    final link = node.contributor.link;
    if (link != null && identical(node, _focused)) {
      globalState.openUrl(link);
      return;
    }
    _focusNode(node);
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _motion.stop();
    _gestureFocal = details.localFocalPoint;
    _gestureStartZoom = _camera.value.zoom;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final metrics = _metrics;
    if (metrics == null) return;
    final current = _camera.value;
    final focalDelta = details.localFocalPoint - _gestureFocal;
    var zoom = current.zoom;
    if (details.pointerCount > 1) {
      zoom = clampDouble(_gestureStartZoom * details.scale, _minZoom, _maxZoom);
    }
    var pan = current.pan + focalDelta;
    if (zoom != current.zoom) {
      // 以捏合中心为锚点缩放，保证两指之间的头像不漂移
      final focal = details.localFocalPoint - metrics.center;
      pan = focal - (focal - pan) * (zoom / current.zoom);
    }
    _gestureFocal = details.localFocalPoint;
    _camera.value = _Camera(pan: _clampPan(pan, metrics), zoom: zoom);
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    final metrics = _metrics;
    if (metrics == null) return;
    final current = _camera.value;
    var target = current.pan;
    final velocity = details.velocity.pixelsPerSecond;
    if (velocity.distance > _flingMinVelocity) {
      target += velocity * _flingFactor;
    }
    _animateTo(
      _Camera(
        pan: Offset(
          clampDouble(target.dx, -metrics.panLimit.dx, metrics.panLimit.dx),
          clampDouble(target.dy, -metrics.panLimit.dy, metrics.panLimit.dy),
        ),
        zoom: current.zoom,
      ),
      duration: _flingDuration,
      curve: Curves.decelerate,
    );
  }

  /// 越界时按阻尼外扩，松手再弹回，避免拖拽生硬卡住。
  Offset _clampPan(Offset pan, _Metrics metrics) {
    return Offset(
      _clampAxis(pan.dx, metrics.panLimit.dx),
      _clampAxis(pan.dy, metrics.panLimit.dy),
    );
  }

  double _clampAxis(double value, double limit) {
    final magnitude = value.abs();
    if (magnitude <= limit) return value;
    return value.sign * (limit + (magnitude - limit) * _overscrollDamping);
  }

  // —— 状态切换 ——

  void _focusNode(_HexNode node) {
    if (identical(_focused, node)) {
      // 重复聚焦同一节点：把放大动画走完即可
      if (_heroMotion.value < 1) _heroMotion.forward();
      return;
    }
    // 只放大被点的节点，不动相机：整簇始终留在卡片内，不会被边缘裁掉半截
    setState(() => _focused = node);
    _heroMotion.stop();
    if (_reduceMotion) {
      _heroBoost.value = 1;
      return;
    }
    _heroMotion.forward(from: 0);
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
        final metrics = _Metrics(
          center: Offset(width / 2, contentHeight / 2),
          diameter: diameter,
          pitch: pitch,
          panLimit: _resolvePanLimit(half, diameter, Size(width, height)),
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
      if (frame.offset.distance < nearestDistance) {
        nearestDistance = frame.offset.distance;
        nearest = node;
      }
    }
    _entries = entries;
    // 胶囊与高亮跟着「聚焦节点」走，未聚焦时显示正中心的那个
    final display = focused ?? nearest;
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
              // 高亮当前聚焦/居中的节点，与底部胶囊显示的名字保持一致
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
              // 静止态不挂缩放手势：不参与竞技场，关于页照常上下滚动
              child: focused == null
                  ? const SizedBox.expand()
                  : RawGestureDetector(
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
    if (_focused != null) return SystemMouseCursors.grab;
    if (_hovered != null) return SystemMouseCursors.click;
    return SystemMouseCursors.basic;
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
    return Opacity(
      opacity: entry.frame.alpha,
      child: Semantics(
        label: contributor.link == null
            ? contributor.name
            : '${contributor.name}，点击查看 GitHub 主页',
        button: true,
        onTap: () => _activateNode(entry.node),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: highlighted
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.6),
              width: highlighted ? 2 : 0.5,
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
    final visible = _focused != null;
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

/// 聚焦态专用：指针按下即赢得手势竞技场。
///
/// 默认的 ScaleGestureRecognizer 要等移动超过 kPanSlop 才接受，
/// 会被外层 ListView 的纵向拖拽（kTouchSlop 更小）抢先，导致卡片内
/// 纵向拖拽变成滚动页面。静止态不会挂载这个识别器，页面滚动不受影响。
class _HoneycombScaleGestureRecognizer extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
