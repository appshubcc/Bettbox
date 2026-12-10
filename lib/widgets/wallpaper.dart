import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/common/theme.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// 「预模糊壁纸纹理」全局开关（编译期注入）。**默认为 texture 路径。**
///
/// * 默认构建（不带 `--dart-define`）→ `true`：`CommonCard` / `CardSurface` /
///   `CardBlurViewport` 都用 [WallpaperBlurPatch]（一次生成纹理、按位置采样，
///   零 `BackdropFilter`），卡片侧实时 filter 数从 O(卡片数) 降到 0。
/// * 应急回退：`flutter build apk --dart-define=BLUR_TEXTURE=false` → 三个组件
///   回到原有的 `ClipRSuperellipse + BackdropFilter.grouped` 实时模糊。
///
/// 单个调用点仍可显式覆盖（`useBlurTexture: false/true`）做 A/B。
const bool kUseBlurTextureDefault = bool.fromEnvironment(
  'BLUR_TEXTURE',
  // 默认走 texture；`--dart-define=BLUR_TEXTURE=false` 仅作应急回退。
  defaultValue: true,
);

class WallpaperScope extends ConsumerWidget {
  final bool isEnabled;
  final Widget child;

  const WallpaperScope({super.key, this.isEnabled = true, required this.child});

  static double? opacityOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WallpaperOpacity>()?.opacity;

  static double? translucencyOf(BuildContext context) {
    final opacity = opacityOf(context);
    return opacity == 1 ? null : opacity;
  }

  static double cardBlurOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_WallpaperOpacity>()
          ?.cardBlur ??
      0;

  // 卡片/底栏实际使用的模糊 sigma（仅在有壁纸、且卡片非全不透明时生效）。
  static double barBlurOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_WallpaperOpacity>()
          ?.barBlur ??
      0;

  static double cardBlurSigmaOf(BuildContext context) {
    if (translucencyOf(context) == null) return 0;
    return (cardBlurOf(context) * maxCardBlur).clamp(0, maxCardBlur);
  }

  static double barBlurSigmaOf(BuildContext context) {
    if (translucencyOf(context) == null) return 0;
    return (barBlurOf(context) * maxBarBlur).clamp(0, maxBarBlur);
  }

  static BorderSide borderSideOf(ColorScheme colorScheme) => BorderSide(
    color: colorScheme.brightness == Brightness.light
        ? colorScheme.surfaceContainerLowest.withValues(alpha: 0.55)
        : colorScheme.onSurface.withValues(alpha: 0.10),
    width: 0.8,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opacity = ref.watch(
      wallpaperProvider.select((state) => isEnabled ? state?.opacity : null),
    );
    final cardBlur = ref.watch(
      themeSettingProvider.select(
        (state) => isEnabled ? state.wallpaper.cardBlurValue : 0.0,
      ),
    );
    final barBlur = ref.watch(
      themeSettingProvider.select(
        (state) => isEnabled ? state.wallpaper.barBlurValue : 0.0,
      ),
    );
    final colorScheme = context.colorScheme;
    final fabTheme = Theme.of(context).floatingActionButtonTheme;
    return _WallpaperOpacity(
      opacity: opacity,
      cardBlur: cardBlur,
      barBlur: barBlur,
      child: FloatingActionButtonTheme(
        data: opacity == null || opacity == 1
            ? fabTheme
            : fabTheme.copyWith(
                backgroundColor: colorScheme.cardColor.withValues(
                  alpha: opacity,
                ),
                foregroundColor: colorScheme.primary,
                elevation: 0,
                focusElevation: 0,
                hoverElevation: 0,
                highlightElevation: 0,
                disabledElevation: 0,
                shape: tvFabShape(
                  RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(wallpaperFabRadius),
                    side: borderSideOf(colorScheme),
                  ),
                  colorScheme,
                ),
              ),
        child: child,
      ),
    );
  }
}

class _WallpaperOpacity extends InheritedWidget {
  final double? opacity;
  final double cardBlur;
  final double barBlur;

  const _WallpaperOpacity({
    required this.opacity,
    required this.cardBlur,
    required this.barBlur,
    required super.child,
  });

  @override
  bool updateShouldNotify(_WallpaperOpacity oldWidget) =>
      oldWidget.opacity != opacity ||
      oldWidget.cardBlur != cardBlur ||
      oldWidget.barBlur != barBlur;
}

class _WallpaperSurface extends InheritedWidget {
  final WallpaperFrame? frame;
  final ValueGetter<RenderBox?> box;

  const _WallpaperSurface({
    required this.frame,
    required this.box,
    required super.child,
  });

  static _WallpaperSurface? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WallpaperSurface>();

  @override
  bool updateShouldNotify(_WallpaperSurface oldWidget) =>
      oldWidget.frame != frame;
}

class WallpaperBackdrop extends ConsumerStatefulWidget {
  final bool isEnabled;
  final Widget child;

  const WallpaperBackdrop({
    super.key,
    this.isEnabled = true,
    required this.child,
  });

  static double? navBarOpacityOf(BuildContext context) =>
      _WallpaperSurface.of(context)?.frame?.navBar;

  @override
  ConsumerState<WallpaperBackdrop> createState() => _WallpaperBackdropState();
}

class _WallpaperBackdropState extends ConsumerState<WallpaperBackdrop> {
  WallpaperFrame? _frame;

  /// 预模糊纹理控制器（见 [WallpaperBlurTexture]）。
  ///
  /// 只有子树里真的出现 [WallpaperBlurPatch]（它会在 `didChangeDependencies`
  /// 里 `retain()`）时才生成纹理；默认路径（`BackdropFilter.grouped`）不产生
  /// 任何 `ui.Image` 与额外 GPU pass，因此对现有观感/内存零影响。
  final WallpaperBlurTexture _blur = WallpaperBlurTexture();

  /// 首帧拿不到 backdrop 尺寸时的补帧配置状态（最多重试 3 次，避免自激）。
  bool _sizeSyncScheduled = false;
  int _sizeSyncRetries = 0;

  /// 本组 BackdropGroup 的稳定 key：**必须**在 State 生命周期内保持不变。
  ///
  /// `BackdropGroup` 构造器在未传 backdropKey 时会 `backdropKey ?? BackdropKey()`
  /// 新建一个 —— 若这里不显式传入，每次本 State rebuild（壁纸帧/透明度/窗口尺寸等
  /// 变化都会触发）就会换 key，`updateShouldNotify` 变为 true，整页所有
  /// `BackdropFilter.grouped` 的 backdrop 捕获全部失效一帧 → 全页模糊闪一下。
  final BackdropKey _backdropKey = BackdropKey();

  @override
  void initState() {
    super.initState();
    _blur.addListener(_handleBlurChanged);
    _apply(ref.read(wallpaperProvider));
    ref.listenManual(wallpaperProvider, (_, next) {
      setState(() => _apply(next));
    });
  }

  @override
  void didUpdateWidget(WallpaperBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isEnabled == widget.isEnabled) return;
    _apply(ref.read(wallpaperProvider));
  }

  void _apply(WallpaperFrame? next) {
    final image = _frame?.image;
    if (next == null || !widget.isEnabled) {
      image?.dispose();
      _frame = null;
      return;
    }
    final isSame = image != null && image.isCloneOf(next.image);
    if (!isSame) image?.dispose();
    _frame = (
      image: isSame ? image : next.image.clone(),
      focus: next.focus,
      page: next.page,
      stops: next.stops,
      title: next.title,
      opacity: next.opacity,
      sidebar: next.sidebar,
      navBar: next.navBar,
      veil: next.veil,
      floors: next.floors,
      cacheKey: next.cacheKey,
      source: next.source,
    );
  }

  RenderBox? _findBox() {
    final box = mounted ? context.findRenderObject() : null;
    return box is RenderBox ? box : null;
  }

  /// 纹理生成完成（异步）：重建一次，让 [WallpaperBlurScope] 把新纹理下发。
  void _handleBlurChanged() {
    if (mounted) setState(() {});
  }

  /// 把「壁纸帧 + backdrop 尺寸 + 卡片 sigma」同步给纹理控制器。
  ///
  /// 只做轻量的 key 比较，真正的 `ui.Image` 生成由 [WallpaperBlurTexture] 在
  /// 有消费者（`retain()` 过）时异步完成，不会阻塞首帧。
  void _syncBlurTexture({
    required WallpaperFrame? frame,
    required ValueGetter<RenderBox?> box,
    required double sigma,
  }) {
    // 依赖窗口尺寸/像素比：旋转、窗口缩放、跨屏拖动时重建并重新配置纹理。
    final windowSize = MediaQuery.sizeOf(context);
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final renderBox = box();
    final hasLayout =
        renderBox != null && renderBox.hasSize && !renderBox.size.isEmpty;
    if (hasLayout) {
      _sizeSyncRetries = 0;
    } else if (!windowSize.isEmpty) {
      // 首帧 backdrop 还没 layout：先不生成（宁可用一帧实时模糊兜底，也不用
      // 猜测尺寸生成一张会错位的纹理），帧尾补一次重建再配置。
      _scheduleSizeSync();
    }
    _blur.request(
      source: sigma > 0 && hasLayout ? frame?.image : null,
      focus: frame?.focus ?? Offset.zero,
      page: frame?.page ?? const Color(0x00000000),
      stops: frame?.stops ?? const <WallpaperStop>[],
      size: hasLayout ? renderBox.size : Size.zero,
      sigma: sigma,
      devicePixelRatio: devicePixelRatio,
      cacheKey: frame?.cacheKey ?? '',
      sourceInfo: frame?.source ?? emptyWallpaperSource,
    );
  }

  void _scheduleSizeSync() {
    if (_sizeSyncScheduled || _sizeSyncRetries >= 3) return;
    _sizeSyncScheduled = true;
    _sizeSyncRetries++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sizeSyncScheduled = false;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _blur.removeListener(_handleBlurChanged);
    _blur.dispose();
    _frame?.image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame;
    final parent = widget.isEnabled ? null : _WallpaperSurface.of(context);
    final box = parent?.box ?? _findBox;
    // 纹理只按「卡片模糊 sigma」预模糊一次；底栏/按钮的 sigma 差异由各自的
    // 半透底色吸收（POC 先覆盖卡片，见 CardSurface/CardBlurViewport）。
    final cardBlur = ref.watch(
      themeSettingProvider.select((state) => state.wallpaper.cardBlurValue),
    );
    final opacity = frame?.opacity;
    final sigma = opacity == null || opacity == 1
        ? 0.0
        : (cardBlur * maxCardBlur).clamp(0.0, maxCardBlur);
    _syncBlurTexture(frame: frame, box: box, sigma: sigma);
    return WallpaperBlurScope(
      source: _blur,
      texture: _blur.image,
      backdropRect: _blur.backdropRect,
      scale: _blur.scale,
      generation: _blur.generation,
      box: box,
      child: _WallpaperSurface(
        frame: frame ?? parent?.frame,
        box: box,
        // 壁纸 + 内容共享同一 BackdropGroup：壁纸在本组子树内、先于卡片/按钮绘制，
        // 卡片/按钮/底栏的 BackdropFilter.grouped 便以真实壁纸为 backdrop 实时模糊
        // （Flutter 官方对 Haze 的等价方案）。
        // backdropKey 用 State 内恒定值，避免每次 rebuild 换 key 导致全页模糊闪一帧。
        child: BackdropGroup(
          backdropKey: _backdropKey,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (frame == null)
                const SizedBox.shrink()
              else
                CustomPaint(painter: WallpaperPainter(frame)),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}

class WallpaperGate extends StatelessWidget {
  final bool isEnabled;
  final Widget child;

  const WallpaperGate({
    super.key,
    required this.isEnabled,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final surface = _WallpaperSurface.of(context);
    return _WallpaperSurface(
      frame: isEnabled ? surface?.frame : null,
      box: surface?.box ?? () => null,
      child: child,
    );
  }
}

class WallpaperFab extends ConsumerWidget {
  static const _radius = 28.0;

  final Widget child;

  const WallpaperFab({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlain = ref.watch(
      themeSettingProvider.select(
        (state) =>
            state.actionStyle == ActionStyle.plain ||
            state.actionStyle == ActionStyle.group,
      ),
    );
    final theme = FloatingActionButtonTheme.of(context);
    final side = switch (theme.shape) {
      final OutlinedBorder shape => shape.side,
      _ => BorderSide.none,
    };
    final radius = isPlain ? wallpaperFabRadius : _radius;
    final sigma = WallpaperScope.barBlurSigmaOf(context);
    Widget content = isPlain
        ? child
        : FloatingActionButtonTheme(
            data: theme.copyWith(
              shape: tvFabShape(
                RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(_radius),
                  side: side,
                ),
                context.colorScheme,
              ),
            ),
            child: child,
          );
    if (sigma > 0) {
      // sigma>0 时只用 grouped 真模糊，不再额外叠一层清晰 WallpaperPatch 底图，
      // 避免清晰底与模糊层边界不一致导致的“清晰环/模糊光圈”。
      return ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter.grouped(
          filter: ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: ui.TileMode.mirror,
          ),
          child: content,
        ),
      );
    }
    return WallpaperGate(
      isEnabled: WallpaperScope.translucencyOf(context) != null,
      child: WallpaperPatch(radius: radius, child: content),
    );
  }
}

class WallpaperPainter extends CustomPainter {
  final WallpaperFrame frame;

  const WallpaperPainter(this.frame);

  @override
  void paint(Canvas canvas, Size size) =>
      paintWallpaper(canvas, Offset.zero & size, frame);

  @override
  bool shouldRepaint(WallpaperPainter oldDelegate) =>
      oldDelegate.frame != frame;
}

class WallpaperMistPainter extends CustomPainter {
  static const _columns = 24;
  static const _rows = 36;
  static const _solidShare = 0.12;
  static const _menuExtent = 300.0;
  static const _footerExtent = 60.0;
  static const _transition = 180.0;
  static const _restShare = 0.55;

  final List<Color> colors;

  const WallpaperMistPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.length < 2) return;
    const stride = _columns + 1;
    final vertices = ui.Vertices(
      ui.VertexMode.triangles,
      [
        for (var row = 0; row <= _rows; row++)
          for (var column = 0; column <= _columns; column++)
            Offset(size.width * column / _columns, size.height * row / _rows),
      ],
      colors: [
        for (var row = 0; row <= _rows; row++)
          ..._rowOf(row / _rows, size.height),
      ],
      indices: [
        for (var row = 0; row < _rows; row++)
          for (
            var index = row * stride;
            index < row * stride + _columns;
            index++
          ) ...[
            ...[index, index + 1, index + stride],
            ...[index + 1, index + stride + 1, index + stride],
          ],
      ],
    );
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
  }

  List<Color> _rowOf(double position, double height) {
    final index = position * (colors.length - 1);
    final from = colors[index.floor()];
    final color = Color.lerp(from, colors[index.ceil()], index % 1) ?? from;
    final y = position * height;
    final menu = 1 - _ease((y - _menuExtent) / _transition);
    final footer = 1 - _ease((height - _footerExtent - y) / _transition);
    final share = _restShare + (1 - _restShare) * math.max(menu, footer);
    return [
      for (var column = 0; column <= _columns; column++)
        color.withValues(
          alpha:
              color.a *
              share *
              (1 -
                  _ease((column / _columns - _solidShare) / (1 - _solidShare))),
        ),
    ];
  }

  double _ease(double value) {
    final t = value.clamp(0.0, 1.0);
    return t * t * t * (t * (t * 6 - 15) + 10);
  }

  @override
  bool shouldRepaint(WallpaperMistPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class WallpaperPatch extends SingleChildRenderObjectWidget {
  final double radius;

  const WallpaperPatch({super.key, required this.radius, super.child});

  void _configure(BuildContext context, RenderWallpaperPatch renderObject) {
    final surface = _WallpaperSurface.of(context);
    renderObject
      ..frame = surface?.frame
      ..box = surface?.box
      ..radius = radius;
  }

  @override
  RenderObject createRenderObject(BuildContext context) {
    final renderObject = RenderWallpaperPatch();
    _configure(context, renderObject);
    return renderObject;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWallpaperPatch renderObject,
  ) => _configure(context, renderObject);
}

/// 在圆角区域内铺一块与背景严格对齐的「清晰」壁纸切片（供底栏/FAB/按钮兜底底图）。
/// 实时模糊由外层 [BackdropFilter.grouped] 完成，这里不再做任何模糊。
class RenderWallpaperPatch extends RenderProxyBox {
  WallpaperFrame? _frame;
  ValueGetter<RenderBox?>? _box;
  double _radius = 0;

  set frame(WallpaperFrame? value) {
    if (_frame == value) return;
    _frame = value;
    markNeedsPaint();
  }

  set box(ValueGetter<RenderBox?>? value) {
    if (_box == value) return;
    _box = value;
    markNeedsPaint();
  }

  set radius(double value) {
    if (_radius == value) return;
    _radius = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final frame = _frame;
    final backdrop = _box?.call();
    if (frame != null && backdrop != null && backdrop.hasSize) {
      final canvas = context.canvas;
      final origin = localToGlobal(Offset.zero, ancestor: backdrop);
      final backdropRect = (offset - origin) & backdrop.size;
      final image = frame.image;
      final imageSize = Size(image.width.toDouble(), image.height.toDouble());
      canvas
        ..save()
        ..clipRSuperellipse(
          RSuperellipse.fromRectAndRadius(
            offset & size,
            Radius.circular(_radius),
          ),
        );
      final source = wallpaperSourceRect(
        imageSize,
        backdropRect.size,
        frame.focus,
      );
      canvas.drawImageRect(
        image,
        source,
        backdropRect,
        Paint()..filterQuality = FilterQuality.medium,
      );
      final stops = frame.stops;
      if (stops.isNotEmpty) {
        _paintStops(canvas, backdropRect, frame);
      }
      canvas.restore();
    }
    super.paint(context, offset);
  }

  void _paintStops(Canvas canvas, Rect rect, WallpaperFrame frame) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomLeft,
          [
            for (final stop in frame.stops)
              frame.page.withValues(alpha: stop.alpha),
          ],
          [for (final stop in frame.stops) stop.at],
        ),
    );
  }
}

/// 预模糊壁纸纹理（POC，opt-in）。
///
/// 现有实现是「每个玻璃面一个 `BackdropFilter.grouped`，每帧实时高斯」：切页动画、
/// 长列表滚动时 GPU 要重复多次背景捕获 + 高斯 pass，很难稳到 120fps。这里换成
/// BiliPai / Haze 的模型：**一次**捕获背景 → 生成一张降采样的模糊壁纸纹理 →
/// 各玻璃面按自己的全局位置从纹理上采样对应切片（没有 filter、没有背景捕获）。
///
/// 关键设计：
/// * **按需生成**：只有 [WallpaperBlurPatch] 出现时（它在 `didChangeDependencies`
///   里 `retain()` 本对象）才生成 `ui.Image`；没有消费者时这里只做几次 key 比较，
///   不分配内存、不跑 GPU，因此默认行为与占用完全不变。
/// * **异步**：`Picture.toImage` 异步完成，绝不阻塞首帧；未就绪时消费者拿到的
///   `texture == null`（由调用方决定 fallback）。
/// * **降采样**：[resolution] 相对设备像素再缩到 0.5x —— 模糊本身已抹掉高频细节，
///   纹理内存/采样带宽直接降到 1/4。
class WallpaperBlurTexture extends ChangeNotifier {
  /// 相对「设备像素」的降采样率（0.5 → 面积 1/4）。
  static const double resolution = 0.5;

  /// 纹理像素总数上限（约 16MB RGBA），防止超宽屏/桌面大窗口失控。
  static const int maxPixels = 4000000;

  /// sigma/尺寸连续变化（拖动滑块、拖动窗口）时的去抖窗口。
  static const Duration debounce = Duration(milliseconds: 120);

  /// 冷启动延后生成时长（参考 BiliPai `AppStartupOrchestrator` 的
  /// 「AFTER_FIRST_INTERACTIVE + MAIN_IDLE/MAIN_DELAYED」）：首帧画完后
  /// **至少等 900ms**，并且要等主线程真正空闲（无动画 / 滚动 / 触摸）才生成纹理，
  /// 避免与首屏、引擎初始化、切页动画抢光栅线程与显存。
  static const Duration startupDelay = Duration(milliseconds: 900);

  /// 「等主线程空闲」的重试间隔。
  static const Duration _idleRetryDelay = Duration(milliseconds: 200);

  /// 等空闲的硬上限：用户一直滚动/动画时最多再等这么久就强制生成，
  /// 保证纹理最终一定出现（期间仍由 grouped 实时模糊兜底，观感不受影响）。
  static const Duration _maxIdleWait = Duration(seconds: 20);

  /// 单调时钟：仅用于 idle 等待的截止判定。
  static final Stopwatch _clock = Stopwatch()..start();
  static int get _nowMs => _clock.elapsedMilliseconds;

  /// 主线程此刻是否「忙」。
  ///
  /// 一次性覆盖所有会抢 GPU 的活动：帧内/有帧待画（拖拽时每个 pointer move
  /// 都会排新帧）、活跃 Ticker（fling、overscroll spring-back、PageView /
  /// TabBarView 切页动画、InkWell 水波纹）。空闲时才允许开始生成。
  static bool get _mainThreadBusy {
    final binding = SchedulerBinding.instance;
    return binding.schedulerPhase != SchedulerPhase.idle ||
        binding.hasScheduledFrame ||
        binding.transientCallbackCount > 0;
  }

  ui.Image? _image;
  Rect _backdropRect = Rect.zero;
  double _scale = 0;
  int _generation = 0;

  /// 需求计数：>0 才允许生成纹理。
  int _demand = 0;

  /// 生成任务的单调票号，用于丢弃过期的异步结果。
  int _ticket = 0;
  Timer? _timer;

  /// 冷启动的 post-frame 阶段是否已排队（防止重复排队）。
  bool _startupPending = false;
  bool _disposed = false;

  /// 已生成/待生成请求的快照。
  ui.Image? _source;
  Offset _focus = Offset.zero;
  Color _page = const Color(0x00000000);
  List<WallpaperStop> _stops = const <WallpaperStop>[];
  Size _size = Size.zero;
  double _requestedSigma = 0;
  double _requestedScale = 0;
  bool _dirty = false;

  /// 由 [WallpaperFrame.cacheKey] 派生的磁盘缓存键（含纹理尺寸/sigma/dpr）。
  String _diskKey = '';

  /// 当前纹理对应的壁纸源文件指纹（写进缓存 manifest，供有效性校验）。
  WallpaperSourceInfo _sourceInfo = emptyWallpaperSource;

  /// 最近一次请求的 devicePixelRatio（写进 manifest，便于诊断/校验）。
  double _devicePixelRatio = 1;

  /// 磁盘缓存（跨冷启动）：`<support>/wallpaper_blur_cache/<key>.png` + manifest。
  /// 全局单例：manifest 与清理状态在进程内只维护一份。
  final _WallpaperBlurDiskCache _cache = _WallpaperBlurDiskCache.instance;

  /// 待回收的 `ui.Image`：延迟到帧末再 dispose，避免与当帧绘制竞争。
  final List<ui.Image> _retired = <ui.Image>[];
  bool _retireScheduled = false;

  /// 当前可用的预模糊纹理；null 表示未就绪（或没有壁纸/没有模糊）。
  ui.Image? get image => _image;

  /// 纹理覆盖的 backdrop 逻辑矩形（通常是 `Offset.zero & backdrop.size`）。
  Rect get backdropRect => _backdropRect;

  /// 纹理像素 / 逻辑像素（用于把全局位置换算成纹理坐标）。
  double get scale => _scale;

  /// 纹理代次，每成功生成一张 +1（消费者可据此刷新）。
  int get generation => _generation;

  /// 是否已就绪。
  bool get isReady => _image != null;

  /// 当前需求数（[WallpaperBlurPatch] 的数量）。
  @visibleForTesting
  int get demand => _demand;

  /// 计算纹理像素/逻辑像素的缩放比（含降采样与像素上限收敛）。
  static double scaleFor(Size size, double devicePixelRatio) {
    if (size.width <= 0 || size.height <= 0) return 0;
    final ratio = devicePixelRatio > 0 ? devicePixelRatio : 1.0;
    var scale = ratio * resolution;
    final pixels = size.width * size.height * scale * scale;
    if (pixels > maxPixels) scale *= math.sqrt(maxPixels / pixels);
    return scale;
  }

  /// 声明一个消费者（由 [WallpaperBlurPatch] 在 `didChangeDependencies` 调用）。
  void retain() {
    if (_disposed) return;
    _demand++;
    if (_demand == 1) {
      // 首个消费者到来时还没纹理（请求可能早于消费者登记），补一次生成。
      if (_source != null && _image == null) _dirty = true;
      // 真正被使用起来了 → 才允许「首帧后 idle」跑一次缓存清理（默认包不碰磁盘）。
      _cache.scheduleMaintenance();
      _schedule();
    }
  }

  /// 释放一个消费者（由 [WallpaperBlurPatch] 在 `dispose` 调用）。
  ///
  /// 已生成的纹理保留到下一次配置变化或本对象 dispose：避免「页面被 LRU 回收 →
  /// retain/release 抖动 → 反复重建纹理」，也让重新进入的页面立刻有纹理可用。
  void release() {
    if (_disposed) return;
    if (_demand > 0) _demand--;
    if (_demand == 0) {
      _timer?.cancel();
      _timer = null;
      _startupPending = false;
    }
  }

  /// 同步最新配置（每次 backdrop build 调用，必须足够廉价且**不触发通知**）。
  ///
  /// [source] 为 null 或 [sigma] <= 0 时表示当前不需要纹理（无壁纸/卡片不透明），
  /// 直接释放已有纹理并让消费者拿到 null。
  void request({
    required ui.Image? source,
    required Offset focus,
    required Color page,
    required List<WallpaperStop> stops,
    required Size size,
    required double sigma,
    required double devicePixelRatio,
    required String cacheKey,
    required WallpaperSourceInfo sourceInfo,
  }) {
    if (_disposed) return;
    final scale = scaleFor(size, devicePixelRatio);
    if (source == null || sigma <= 0 || scale <= 0) {
      _releaseSource();
      return;
    }
    final textureSize = _textureSizeOf(size, scale);
    final diskKey = buildBlurTextureCacheKey(
      cacheKey: cacheKey,
      width: textureSize.$1,
      height: textureSize.$2,
      sigma: sigma,
      devicePixelRatio: devicePixelRatio,
    );
    if (identical(_source, source) &&
        _focus == focus &&
        _page == page &&
        _size == size &&
        _requestedSigma == sigma &&
        _requestedScale == scale &&
        _diskKey == diskKey &&
        _stops.length == stops.length) {
      return;
    }
    final previous = _source;
    _source = source.clone();
    _retire(previous);
    _focus = focus;
    _page = page;
    _stops = stops;
    _size = size;
    _requestedSigma = sigma;
    _requestedScale = scale;
    _diskKey = diskKey;
    _sourceInfo = sourceInfo;
    _devicePixelRatio = devicePixelRatio;
    _dirty = true;
    // 只有确实存在消费者（有 patch 在用纹理）时才允许「首帧后 idle」跑一次缓存清理：
    // 默认包（无 BLUR_TEXTURE）`_demand == 0`，绝不能在默认路径上创建缓存目录或 prune。
    if (_demand > 0) _cache.scheduleMaintenance();
    _schedule();
  }

  /// 不需要纹理了：立即作废（本帧 build 里随后创建的新 [WallpaperBlurScope]
  /// 会把 `texture == null` 下发给消费者，因此这里不需要 [notifyListeners]）。
  ///
  /// 0% / 无壁纸时走这里：**不读也不写磁盘缓存**。
  void _releaseSource() {
    if (_source == null && _image == null && !_dirty) return;
    final source = _source;
    final image = _image;
    _source = null;
    _image = null;
    _scale = 0;
    _backdropRect = Rect.zero;
    _dirty = false;
    _diskKey = '';
    _timer?.cancel();
    _timer = null;
    _startupPending = false;
    _ticket++;
    _retire(source);
    _retire(image);
  }

  /// 纹理像素尺寸（与 [_render] 用同一套公式，保证缓存键与文件尺寸一致）。
  static (int, int) _textureSizeOf(Size size, double scale) => (
    math.max(1, (size.width * scale).round()),
    math.max(1, (size.height * scale).round()),
  );

  void _schedule() {
    if (_disposed || _demand <= 0 || !_dirty || _source == null) return;
    if (_requestedSigma <= 0 || _requestedScale <= 0) return;
    if (_image != null) {
      // 热更新（换壁纸 / 改 sigma / 尺寸变化）：120ms 去抖 + 先试磁盘缓存。
      _timer?.cancel();
      _timer = Timer(debounce, () {
        _timer = null;
        unawaited(_loadCacheThenMaybeGenerate(generateDelay: Duration.zero));
      });
      return;
    }
    _scheduleStartup();
  }

  /// **冷启动 / 首次就绪**：先查磁盘缓存（命中立刻换，解码便宜），
  /// 未命中再走「至少 900ms + 等主线程空闲」的延后生成。
  void _scheduleStartup() {
    if (_startupPending || _timer != null) return;
    _startupPending = true;
    // 先等本帧（首帧）画完，再开始干活，保证不占首帧。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startupPending = false;
      if (_disposed) return;
      unawaited(_loadCacheThenMaybeGenerate());
    });
  }

  /// 先尝试磁盘缓存；未命中再按 [generateDelay] 延后生成（冷启动 900ms、热更新 0）。
  Future<void> _loadCacheThenMaybeGenerate({
    Duration generateDelay = startupDelay,
  }) async {
    // 命中缓存：只读文件 + 解码（不跑高斯），不等 idle，尽量早点换上。
    if (await _tryLoadFromCache()) return;
    if (_disposed || _demand <= 0 || !_dirty || _source == null) return;
    if (generateDelay <= Duration.zero) {
      // 热更新（改 sigma / 换壁纸 / 尺寸变化）：去抖后直接生成，
      // 否则用户连续调整时可能一直等不到空闲而看不到效果。
      await _generate();
      return;
    }
    _awaitIdleThenGenerate();
  }

  /// 冷启动：至少等 [startupDelay] 之后，再等主线程空闲（无动画/滚动/触摸）
  /// 才生成；每 [_idleRetryDelay] 复查一次，[startupDelay] + [_maxIdleWait]
  /// 之后强制生成，保证最终一定出纹理。
  void _awaitIdleThenGenerate() {
    _timer?.cancel();
    final deadline =
        _nowMs + startupDelay.inMilliseconds + _maxIdleWait.inMilliseconds;
    void attempt() {
      if (_disposed || _demand <= 0 || !_dirty || _source == null) {
        _timer = null;
        return;
      }
      if (_nowMs >= deadline || !_mainThreadBusy) {
        _timer = null;
        unawaited(_generate());
        return;
      }
      _timer = Timer(_idleRetryDelay, attempt);
    }

    _timer = Timer(startupDelay, attempt);
  }

  /// 命中磁盘缓存 → 解码成 `ui.Image` 直接换上（不跑高斯）。
  ///
  /// 解码失败/文件损坏/尺寸不符时 `_cache.load` 会删掉坏文件并返回 null →
  /// 上层回退生成并覆盖。
  Future<bool> _tryLoadFromCache() async {
    final key = _diskKey;
    if (_disposed || key.isEmpty || _demand <= 0 || !_dirty) return false;
    final (width, height) = _textureSizeOf(_size, _requestedScale);
    ui.Image? image;
    try {
      image = await _cache.load(
        key,
        textureWidth: width,
        textureHeight: height,
      );
    } catch (error) {
      debugPrint('WallpaperBlurTexture: cache load failed: $error');
      image = null;
    }
    if (image == null) return false;
    if (_disposed || key != _diskKey) {
      image.dispose();
      return false;
    }
    _commit(image, _requestedScale, _size);
    _dirty = false;
    return true;
  }

  Future<void> _generate() async {
    final source = _source;
    if (_disposed || _demand <= 0 || !_dirty || source == null) return;
    final request = (
      source: source,
      focus: _focus,
      page: _page,
      stops: _stops,
      size: _size,
      sigma: _requestedSigma,
      scale: _requestedScale,
      devicePixelRatio: _devicePixelRatio,
      diskKey: _diskKey,
      sourceInfo: _sourceInfo,
    );
    _dirty = false;
    final ticket = ++_ticket;
    ui.Image? next;
    try {
      next = await _render(request);
    } catch (error, stack) {
      // 生成失败（例如源图已被释放）时保持未就绪，下次配置变化再试。
      debugPrint('WallpaperBlurTexture: render failed: $error\n$stack');
    }
    if (next == null) {
      _dirty = true;
      return;
    }
    if (_disposed || ticket != _ticket) {
      next.dispose();
      return;
    }
    _commit(next, request.scale, request.size);
    // 异步落盘（PNG 编码 + 写文件），延后一点避免与交叉淡入那几帧抢时间。
    _saveToCacheLater(request, next);
  }

  /// 把一张纹理交给「当前」显示，并作废所有在途的生成/加载。
  void _commit(ui.Image image, double scale, Size size) {
    _retire(_image);
    _image = image;
    _scale = scale;
    _backdropRect = Offset.zero & size;
    _generation++;
    // 作废在途任务：只有最新一次提交能生效。
    _ticket++;
    notifyListeners();
  }

  /// 生成成功后异步写缓存（失败静默，不影响功能）。
  void _saveToCacheLater(_BlurRequest request, ui.Image image) {
    final key = request.diskKey;
    if (key.isEmpty) return;
    final (width, height) = _textureSizeOf(request.size, request.scale);
    // 延迟一点：避免 PNG 编码/GPU 读回与交叉淡入那几帧抢时间。
    Future<void>.delayed(const Duration(milliseconds: 800), () async {
      if (_disposed) return;
      await _cache.save(
        key: key,
        image: image,
        source: request.sourceInfo,
        sigma: request.sigma,
        devicePixelRatio: request.devicePixelRatio,
        textureWidth: width,
        textureHeight: height,
      );
    });
  }

  /// 把壁纸帧按 [WallpaperBlurTexture.resolution] 降采样后一次性高斯成纹理。
  ///
  /// 用 `saveLayer(Paint..imageFilter = blur)` 而不是 `Paint.imageFilter`，因为
  /// `saveLayer + imageFilter` 是 Flutter/Impeller 上唯一保证被支持的「模糊一块
  /// 绘制内容」路径（`ImageFiltered` 就是它）；`TileMode.clamp` 让纹理边缘以
  /// 最外圈像素延伸，不会出现模糊暗角。
  Future<ui.Image> _render(_BlurRequest request) async {
    final scale = request.scale;
    final (width, height) = _textureSizeOf(request.size, scale);
    final bounds = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final sigma = (request.sigma * scale).clamp(0.0, 200.0);
    final imageSize = Size(
      request.source.width.toDouble(),
      request.source.height.toDouble(),
    );
    final source = wallpaperSourceRect(imageSize, request.size, request.focus);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, bounds);
    if (sigma > 0) {
      canvas.saveLayer(
        bounds,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: ui.TileMode.clamp,
          ),
      );
    }
    canvas.drawImageRect(
      request.source,
      source,
      bounds,
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (sigma > 0) canvas.restore();
    // 纹理里也带上 stops 纵向渐变（画在壁纸之上，与 WallpaperPainter /
    // WallpaperPatch 的层叠一致）：本身是平滑斜坡，不需要再模糊。
    final stops = request.stops;
    if (stops.isNotEmpty) {
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = ui.Gradient.linear(
            bounds.topLeft,
            bounds.bottomLeft,
            [
              for (final stop in stops)
                request.page.withValues(alpha: stop.alpha),
            ],
            [for (final stop in stops) stop.at],
          ),
      );
    }
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }

  /// 延迟到帧末回收：当帧可能仍有用旧纹理绘制的 display list 在队列里。
  void _retire(ui.Image? image) {
    if (image == null) return;
    _retired.add(image);
    if (_retireScheduled) return;
    _retireScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _retireScheduled = false;
      if (_disposed) return;
      for (final image in _retired) {
        image.dispose();
      }
      _retired.clear();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _startupPending = false;
    final images = <ui.Image>[..._retired, ?_image, ?_source];
    _retired.clear();
    _image = null;
    _source = null;
    for (final image in images) {
      image.dispose();
    }
    super.dispose();
  }
}

typedef _BlurRequest = ({
  ui.Image source,
  Offset focus,
  Color page,
  List<WallpaperStop> stops,
  Size size,
  double sigma,
  double scale,
  double devicePixelRatio,

  /// 本次生成结果对应的磁盘缓存键（生成成功后按它落盘）。
  String diskKey,

  /// 本次生成结果对应的壁纸源文件指纹（写进缓存 manifest）。
  WallpaperSourceInfo sourceInfo,
});

/// 磁盘缓存键：`hash(cacheKey | 纹理像素宽高 | sigma | dpr)`。
///
/// 纹理像素宽高已经隐含了 backdrop 逻辑尺寸与 dpr，这里再把 sigma 与 dpr 显式并入，
/// 保证「尺寸 / 模糊强度 / 屏幕密度」任一变化都会换 key。
String buildBlurTextureCacheKey({
  required String cacheKey,
  required int width,
  required int height,
  required double sigma,
  required double devicePixelRatio,
}) => stableDigest(
  '$cacheKey|${width}x$height'
  '|sigma=${sigma.toStringAsFixed(3)}'
  '|dpr=${devicePixelRatio.toStringAsFixed(2)}',
  length: 32,
);

/// 预模糊纹理的**磁盘缓存**（跨冷启动 + 自动清理）。
///
/// * 目录：`getApplicationSupportDirectory()/wallpaper_blur_cache/`
///   —— 用 Application Support 而不是系统 temp，避免被系统随手清掉；
/// * 每个纹理 `<key>.png`，同目录一份 `manifest.json` 记录元数据（见
///   [_BlurCacheEntry]）；
/// * **清理**：首帧后 idle 跑一次，每次写入后也跑一次；
///   无效（源文件不存在/指纹不符、PNG 尺寸不符）、过期（TTL 30 天）、
///   超容量（>3 份 或 >64MB，按 lastUsedMs 最旧淘汰）都会被删（png + manifest 项一起）。
/// * 任何 IO/解码/写 manifest 失败都静默降级，不影响功能。
class _WallpaperBlurDiskCache {
  _WallpaperBlurDiskCache._();

  /// 全局单例：manifest / 淘汰状态只在进程内维护一份，清理也只跑一次。
  static final _WallpaperBlurDiskCache instance = _WallpaperBlurDiskCache._();

  /// 最多保留的缓存份数。
  static const int maxEntries = 3;

  /// 缓存目录总字节上限（64MB）。
  static const int maxTotalBytes = 64 * 1024 * 1024;

  /// 过期时间（30 天未使用即淘汰）。
  static const Duration ttl = Duration(days: 30);

  static const String _folderName = 'wallpaper_blur_cache';
  static const String _manifestName = 'manifest.json';

  Future<Directory?>? _directory;

  /// 内存中的 manifest（避免每次读写都落盘/解析）。
  Map<String, _BlurCacheEntry>? _entries;
  Timer? _manifestWriteTimer;
  bool _maintenanceScheduled = false;
  bool _maintenanceDone = false;

  /// manifest 曾解析失败：此时**跳过孤儿 png 清理**，避免把仍有效的缓存全删掉。
  bool _manifestUnreadable = false;

  /// 串行化清理（save 后与 idle 维护可能同时触发）。
  Future<void>? _pruning;

  Future<Directory?> _resolveDirectory() async {
    final pending = _directory ??= _createDirectory();
    try {
      return await pending;
    } catch (error) {
      // 首次失败（例如插件未就绪）后允许重试。
      _directory = null;
      debugPrint('WallpaperBlurTexture: cache dir failed: $error');
      return null;
    }
  }

  Future<Directory> _createDirectory() async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory(
      '${support.path}${Platform.pathSeparator}$_folderName',
    );
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  File _pngOf(Directory directory, String key) =>
      File('${directory.path}${Platform.pathSeparator}$key.png');

  File _manifestOf(Directory directory) =>
      File('${directory.path}${Platform.pathSeparator}$_manifestName');

  // ---------------------------------------------------------------- manifest

  Future<Map<String, _BlurCacheEntry>> _loadManifest(
    Directory directory,
  ) async {
    final cached = _entries;
    if (cached != null) return cached;
    final entries = <String, _BlurCacheEntry>{};
    try {
      final file = _manifestOf(directory);
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        final rawEntries = decoded is Map ? decoded['entries'] : null;
        if (rawEntries is Map) {
          rawEntries.forEach((key, value) {
            if (key is! String) return;
            final entry = _BlurCacheEntry.fromJson(key, value);
            if (entry != null) entries[key] = entry;
          });
        }
      }
    } catch (error) {
      // manifest 损坏：本次跳过孤儿清理（不删仍有效的 png），后续写入会覆盖重建。
      _manifestUnreadable = true;
      debugPrint('WallpaperBlurTexture: manifest read failed: $error');
    }
    return _entries = entries;
  }

  /// 合并写 manifest（400ms 去抖）：命中更新 lastUsedMs、清理等高频改动不会频繁 IO。
  void _scheduleManifestWrite() {
    _manifestWriteTimer?.cancel();
    _manifestWriteTimer = Timer(const Duration(milliseconds: 400), () {
      _manifestWriteTimer = null;
      unawaited(_flushManifest());
    });
  }

  Future<void> _flushManifest() async {
    _manifestWriteTimer?.cancel();
    _manifestWriteTimer = null;
    final directory = await _resolveDirectory();
    final entries = _entries;
    if (directory == null || entries == null) return;
    try {
      final payload = jsonEncode({
        'version': 1,
        'entries': {
          for (final entry in entries.values) entry.key: entry.toJson(),
        },
      });
      final file = _manifestOf(directory);
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(payload, flush: true);
      try {
        await temp.rename(file.path);
      } catch (_) {
        // Windows 上目标存在时 rename 可能失败：退回直接覆盖写。
        await file.writeAsString(payload, flush: true);
        try {
          await temp.delete();
        } catch (_) {}
      }
    } catch (error) {
      debugPrint('WallpaperBlurTexture: manifest write failed: $error');
    }
  }

  // ------------------------------------------------------------------- 读写

  /// 读缓存；不存在/损坏/尺寸不符返回 null（损坏时顺手删掉，让上层回退生成）。
  Future<ui.Image?> load(
    String key, {
    required int textureWidth,
    required int textureHeight,
  }) async {
    final directory = await _resolveDirectory();
    if (directory == null) return null;
    final entries = await _loadManifest(directory);
    final entry = entries[key];
    if (entry == null) return null;
    if (entry.textureWidth != textureWidth ||
        entry.textureHeight != textureHeight) {
      entries.remove(key);
      _scheduleManifestWrite();
      return null;
    }
    final file = _pngOf(directory, key);
    try {
      if (!await file.exists()) {
        entries.remove(key);
        _scheduleManifestWrite();
        return null;
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) throw const FormatException('empty blur texture');
      final image = await _decodePng(bytes);
      if (image.width != textureWidth || image.height != textureHeight) {
        image.dispose();
        throw const FormatException('blur texture size mismatch');
      }
      // 命中：更新「最近使用」时间（异步写 manifest，不阻塞帧）。
      entry.lastUsedMs = DateTime.now().millisecondsSinceEpoch;
      _scheduleManifestWrite();
      return image;
    } catch (error) {
      debugPrint('WallpaperBlurTexture: cache read failed: $error');
      entries.remove(key);
      _scheduleManifestWrite();
      try {
        await file.delete();
      } catch (_) {}
      return null;
    }
  }

  /// 写缓存 + 更新 manifest + 立即清理一次（异步、失败静默）。
  Future<void> save({
    required String key,
    required ui.Image image,
    required WallpaperSourceInfo source,
    required double sigma,
    required double devicePixelRatio,
    required int textureWidth,
    required int textureHeight,
  }) async {
    final directory = await _resolveDirectory();
    if (directory == null) return;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await _pngOf(directory, key).writeAsBytes(bytes, flush: true);
      final entries = await _loadManifest(directory);
      final now = DateTime.now().millisecondsSinceEpoch;
      final previous = entries[key];
      entries[key] = _BlurCacheEntry(
        key: key,
        sourcePath: source.path,
        sourceMtimeMs: source.modifiedMs,
        sourceSize: source.size,
        textureWidth: textureWidth,
        textureHeight: textureHeight,
        sigma: sigma,
        devicePixelRatio: devicePixelRatio,
        bytes: bytes.length,
        lastUsedMs: now,
        createdAtMs: previous?.createdAtMs ?? now,
      );
      await _flushManifest();
      await prune();
    } catch (error) {
      debugPrint('WallpaperBlurTexture: cache save failed: $error');
    }
  }

  // ------------------------------------------------------------------- 清理

  /// 首帧之后、事件循环空闲时跑一次清理（不占冷启动关键路径，进程内只跑一次）。
  void scheduleMaintenance() {
    if (_maintenanceScheduled || _maintenanceDone) return;
    _maintenanceScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maintenanceScheduled = false;
      if (_maintenanceDone) return;
      _maintenanceDone = true;
      // 零延迟 Timer 在事件循环下一拍执行，此时 SchedulerPhase 已是 idle。
      Timer(Duration.zero, () {
        if (SchedulerBinding.instance.schedulerPhase != SchedulerPhase.idle) {
          Timer(const Duration(seconds: 2), () => unawaited(prune()));
          return;
        }
        unawaited(prune());
      });
    });
  }

  /// 无效 / 过期 / 超容量 三类淘汰，全部执行后同步删除文件与 manifest 项。
  ///
  /// 串行化：save 后与 idle 维护可能同时触发，避免并发删同一文件/抢 manifest。
  Future<void> prune() =>
      _pruning ??= _pruneImpl().whenComplete(() => _pruning = null);

  Future<void> _pruneImpl() async {
    final directory = await _resolveDirectory();
    if (directory == null) return;
    final entries = await _loadManifest(directory);
    final now = DateTime.now().millisecondsSinceEpoch;
    final removed = <String>{};

    // 1) 无效：PNG 缺失/尺寸不符；源文件不存在/指纹不符。
    for (final entry in entries.values.toList()) {
      final file = _pngOf(directory, entry.key);
      FileStat? stat;
      try {
        stat = await file.stat();
      } catch (_) {}
      if (stat == null || stat.type != FileSystemEntityType.file) {
        removed.add(entry.key);
        continue;
      }
      if (entry.sourcePath.isNotEmpty) {
        FileStat sourceStat;
        try {
          sourceStat = await File(entry.sourcePath).stat();
        } catch (_) {
          removed.add(entry.key);
          continue;
        }
        if (sourceStat.type == FileSystemEntityType.notFound) {
          removed.add(entry.key);
          continue;
        }
        // mtime/size 都记为 0 表示当时没 stat 成功，只做「文件存在」校验。
        final hasFingerprint =
            entry.sourceMtimeMs != 0 || entry.sourceSize != 0;
        if (hasFingerprint &&
            (sourceStat.modified.millisecondsSinceEpoch !=
                    entry.sourceMtimeMs ||
                sourceStat.size != entry.sourceSize)) {
          removed.add(entry.key);
          continue;
        }
      }
      // 只读 PNG 头（24 字节）校验尺寸，不整图解码 —— 成本极低。
      final size = await _pngSize(file);
      if (size == null ||
          size.$1 != entry.textureWidth ||
          size.$2 != entry.textureHeight) {
        removed.add(entry.key);
        continue;
      }
      // 以实际文件大小为准（外部可能改过）。
      entry.bytes = stat.size;
    }

    // 2) 过期：TTL 30 天未使用。
    for (final entry in entries.values) {
      if (removed.contains(entry.key)) continue;
      if (now - entry.lastUsedMs > ttl.inMilliseconds) {
        removed.add(entry.key);
      }
    }

    // 3) 容量：最多 maxEntries 份 且 总字节 ≤ maxTotalBytes，按 lastUsedMs 最旧淘汰。
    final alive =
        entries.values.where((entry) => !removed.contains(entry.key)).toList()
          ..sort((a, b) => a.lastUsedMs.compareTo(b.lastUsedMs));
    var totalBytes = alive.fold<int>(0, (sum, entry) => sum + entry.bytes);
    var count = alive.length;
    for (final entry in alive) {
      if (count <= maxEntries && totalBytes <= maxTotalBytes) break;
      removed.add(entry.key);
      totalBytes -= entry.bytes;
      count--;
    }

    // 4) 执行删除（png + manifest 项），并清理孤儿文件。
    var changed = false;
    for (final key in removed) {
      entries.remove(key);
      changed = true;
      try {
        await _pngOf(directory, key).delete();
      } catch (_) {}
    }
    if (!_manifestUnreadable) {
      try {
        await for (final entity in directory.list()) {
          if (entity is! File) continue;
          final name = entity.uri.pathSegments.last;
          if (!name.endsWith('.png')) continue;
          final key = name.substring(0, name.length - '.png'.length);
          if (entries.containsKey(key)) continue;
          // 没有 manifest 项的孤儿 png → 删除。
          try {
            await entity.delete();
            changed = true;
          } catch (_) {}
        }
      } catch (error) {
        debugPrint('WallpaperBlurTexture: cache sweep failed: $error');
      }
    }
    if (changed) await _flushManifest();
  }

  Future<ui.Image> _decodePng(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  /// 只读 PNG 头拿宽高（8 字节签名 + 4 字节长度 + `IHDR` + 4 宽 + 4 高）。
  Future<(int, int)?> _pngSize(File file) async {
    RandomAccessFile? handle;
    try {
      handle = await file.open();
      final header = await handle.read(24);
      if (header.length < 24) return null;
      const ihdr = [0x49, 0x48, 0x44, 0x52]; // 'IHDR'
      for (var index = 0; index < ihdr.length; index++) {
        if (header[12 + index] != ihdr[index]) return null;
      }
      final data = ByteData.sublistView(header);
      return (data.getUint32(16), data.getUint32(20));
    } catch (_) {
      return null;
    } finally {
      try {
        await handle?.close();
      } catch (_) {}
    }
  }
}

/// 缓存 manifest 的一条元数据。
class _BlurCacheEntry {
  _BlurCacheEntry({
    required this.key,
    required this.sourcePath,
    required this.sourceMtimeMs,
    required this.sourceSize,
    required this.textureWidth,
    required this.textureHeight,
    required this.sigma,
    required this.devicePixelRatio,
    required this.bytes,
    required this.lastUsedMs,
    required this.createdAtMs,
  });

  final String key;
  final String sourcePath;
  final int sourceMtimeMs;
  final int sourceSize;
  final int textureWidth;
  final int textureHeight;
  final double sigma;
  final double devicePixelRatio;
  int bytes;
  int lastUsedMs;
  final int createdAtMs;

  Map<String, Object?> toJson() => {
    'sourcePath': sourcePath,
    'sourceMtimeMs': sourceMtimeMs,
    'sourceSize': sourceSize,
    'textureW': textureWidth,
    'textureH': textureHeight,
    'sigma': sigma,
    'dpr': devicePixelRatio,
    'bytes': bytes,
    'lastUsedMs': lastUsedMs,
    'createdAtMs': createdAtMs,
  };

  /// 容错解析：任何字段缺失/类型不符都返回 null（该条目视为无效，随后会被清理）。
  static _BlurCacheEntry? fromJson(String key, Object? value) {
    if (value is! Map) return null;
    final sourcePath = value['sourcePath'];
    final sourceMtimeMs = value['sourceMtimeMs'];
    final sourceSize = value['sourceSize'];
    final textureWidth = value['textureW'];
    final textureHeight = value['textureH'];
    final sigma = value['sigma'];
    final devicePixelRatio = value['dpr'];
    final bytes = value['bytes'];
    final lastUsedMs = value['lastUsedMs'];
    final createdAtMs = value['createdAtMs'];
    if (sourcePath is! String ||
        sourceMtimeMs is! int ||
        sourceSize is! int ||
        textureWidth is! int ||
        textureHeight is! int ||
        sigma is! num ||
        devicePixelRatio is! num ||
        bytes is! int ||
        lastUsedMs is! int ||
        createdAtMs is! int) {
      return null;
    }
    return _BlurCacheEntry(
      key: key,
      sourcePath: sourcePath,
      sourceMtimeMs: sourceMtimeMs,
      sourceSize: sourceSize,
      textureWidth: textureWidth,
      textureHeight: textureHeight,
      sigma: sigma.toDouble(),
      devicePixelRatio: devicePixelRatio.toDouble(),
      bytes: bytes,
      lastUsedMs: lastUsedMs,
      createdAtMs: createdAtMs,
    );
  }
}

/// 把预模糊纹理下发给子树（由 [WallpaperBackdrop] 创建）。
///
/// 除纹理本身外还带 [box]（backdrop 的 RenderBox getter）与 [backdropRect]，
/// 让 [RenderWallpaperBlurPatch] 能用与 [RenderWallpaperPatch] 完全相同的
/// `localToGlobal(ancestor: backdrop)` 逻辑把「卡片全局位置」映射成纹理坐标。
class WallpaperBlurScope extends InheritedWidget {
  /// 纹理控制器：消费者通过它 `retain()`/`release()` 登记需求。
  final WallpaperBlurTexture source;

  /// 预模糊纹理；未就绪为 null。
  final ui.Image? texture;

  /// 纹理覆盖的 backdrop 逻辑矩形。
  final Rect backdropRect;

  /// 纹理像素 / 逻辑像素。
  final double scale;

  /// 纹理代次。
  final int generation;

  /// backdrop 的 RenderBox getter。
  final ValueGetter<RenderBox?> box;

  const WallpaperBlurScope({
    super.key,
    required this.source,
    required this.texture,
    required this.backdropRect,
    required this.scale,
    required this.generation,
    required this.box,
    required super.child,
  });

  static WallpaperBlurScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WallpaperBlurScope>();

  @override
  bool updateShouldNotify(WallpaperBlurScope oldWidget) =>
      oldWidget.source != source ||
      oldWidget.texture != texture ||
      oldWidget.generation != generation ||
      oldWidget.scale != scale ||
      oldWidget.backdropRect != backdropRect ||
      oldWidget.box != box;
}

/// 从预模糊纹理上采样「与本组件全局位置对齐」的切片（**不创建 BackdropFilter**）。
///
/// 与 [WallpaperPatch] 的区别：后者铺清晰壁纸、由外层 filter 模糊；本组件直接
/// 铺「已经模糊好的」壁纸切片，因此是一个纯 `drawImageRect`，切页/滚动时不产生
/// 任何背景捕获与高斯 pass。
///
/// [sigma] > 0 时的行为：
/// * 纹理已就绪 → 只用纹理（零 filter）。
/// * 纹理未就绪 / 没有 [WallpaperBlurScope] → 暂时退化为实时
///   `BackdropFilter.grouped`，保证暖机阶段观感不塌；纹就绪后自动切走。
/// * [sigma] == 0 → 未就绪时保持全透明（由调用方决定兜底）。
class WallpaperBlurPatch extends StatefulWidget {
  /// 圆角半径（只裁剪本组件自己绘制的纹理，不裁剪 child）。
  final double radius;

  /// 预热阶段的实时模糊 sigma（0 表示未就绪时透明）。
  final double sigma;

  /// 叠在模糊切片之上的内容（半透底色/边框/卡片内容）。
  final Widget? child;

  const WallpaperBlurPatch({
    super.key,
    required this.radius,
    this.sigma = 0,
    this.child,
  });

  @override
  State<WallpaperBlurPatch> createState() => _WallpaperBlurPatchState();
}

class _WallpaperBlurPatchState extends State<WallpaperBlurPatch> {
  WallpaperBlurTexture? _source;
  List<ScrollPosition> _positions = const <ScrollPosition>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bind(WallpaperBlurScope.of(context)?.source);
    _positions = _resolveScrollPositions();
  }

  void _bind(WallpaperBlurTexture? next) {
    if (identical(next, _source)) return;
    _source?.release();
    _source = next;
    next?.retain();
  }

  /// 收集**所有**祖先 [Scrollable] 的 [ScrollPosition]（内层列表 + 外层
  /// `PageView` / `TabBarView` …），用于「只在滚动/翻页/回弹活跃时检查几何」。
  ///
  /// 只监听最近的 `Scrollable.maybeOf(context)` 是不够的：tab 切页是**外层
  /// PageView** 在滚，此刻内层列表 Position 是 idle 的，于是切片在卡片随 PageView
  /// 平移时被冻结在旧位置。这里沿 element 树向上把所有 [ScrollableState] 都收进来，
  /// 任一 `isScrolling` 都会让渲染对象恢复每帧检查。
  ///
  /// 一个都拿不到（不在滚动容器里，例如 `CardBlurViewport` 的容器级模糊层是
  /// ListView 的兄弟）时返回空列表 → 渲染对象退化为每帧检查（保守但正确）。
  List<ScrollPosition> _resolveScrollPositions() {
    // 先取最近的一个：借它登记对 `_ScrollableScope` 的依赖（就近的滚动容器
    // 变化时能触发 didChangeDependencies 重新收集）。
    Scrollable.maybeOf(context);
    final positions = <ScrollPosition>[];
    context.visitAncestorElements((element) {
      final state = element is StatefulElement ? element.state : null;
      if (state is ScrollableState) {
        final position = _positionOf(state);
        if (position != null && !positions.contains(position)) {
          positions.add(position);
        }
      }
      // 继续向上：外层 PageView / TabBarView 也要收进来。
      return true;
    });
    return positions;
  }

  /// [ScrollableState.position] 在极早期（position 尚未创建）会抛 TypeError。
  static ScrollPosition? _positionOf(ScrollableState scrollable) {
    try {
      return scrollable.position;
    } on TypeError {
      return null;
    }
  }

  @override
  void dispose() {
    _source?.release();
    _source = null;
    super.dispose();
  }

  Widget _fallbackLayer(SizedBox placeholder) => ClipRSuperellipse(
    borderRadius: BorderRadius.circular(widget.radius),
    child: BackdropFilter.grouped(
      filter: ui.ImageFilter.blur(
        sigmaX: widget.sigma,
        sigmaY: widget.sigma,
        tileMode: ui.TileMode.mirror,
      ),
      child: placeholder,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scope = WallpaperBlurScope.of(context);
    // WallpaperGate(isEnabled: false) 会把 frame 置空：此时不该出现壁纸模糊。
    final isEnabled = _WallpaperSurface.of(context)?.frame != null;
    final child = widget.child ?? const SizedBox.shrink();
    if (!isEnabled) return child;
    if (scope == null) {
      // 没有纹理上下文（桌面/TV 等不建 WallpaperBackdrop 的路径）：保持原实时模糊。
      if (widget.sigma <= 0) return child;
      return ClipRSuperellipse(
        borderRadius: BorderRadius.circular(widget.radius),
        child: BackdropFilter.grouped(
          filter: ui.ImageFilter.blur(
            sigmaX: widget.sigma,
            sigmaY: widget.sigma,
            tileMode: ui.TileMode.mirror,
          ),
          child: child,
        ),
      );
    }
    return _WallpaperBlurLayer(
      texture: scope.scale > 0 ? scope.texture : null,
      // 暖机兜底：与改动前的实时模糊等价（纹理就绪前 + 交叉淡入期间同帧共存）。
      fallback: widget.sigma > 0
          ? _fallbackLayer(const SizedBox.expand())
          : const SizedBox.shrink(),
      covered: scope.backdropRect,
      scale: scope.scale,
      box: scope.box,
      radius: widget.radius,
      scrollPositions: _positions,
      child: child,
    );
  }
}

/// 纹理层 + 暖机兜底层（交叉淡入）。
///
/// 结构刻意保持**稳定**：`Stack` 的 index 0 永远是 `Positioned.fill`（兜底
/// 模糊层），index 1 永远是 [_WallpaperBlurTexturePatch]，卡片 [child] 始终挂在
/// index 1 之下 —— 这样「兜底 → 纹理」切换不会重挂卡片子树（不丢 State、不闪）。
/// 切换用 120ms 交叉淡入，避免低 sigma 下从实时高斯换成降采样纹理时的 pop/发糊。
class _WallpaperBlurLayer extends StatefulWidget {
  final ui.Image? texture;
  final Widget fallback;
  final Rect covered;
  final double scale;
  final ValueGetter<RenderBox?> box;
  final double radius;
  final List<ScrollPosition> scrollPositions;
  final Widget child;

  const _WallpaperBlurLayer({
    required this.texture,
    required this.fallback,
    required this.covered,
    required this.scale,
    required this.box,
    required this.radius,
    required this.scrollPositions,
    required this.child,
  });

  @override
  State<_WallpaperBlurLayer> createState() => _WallpaperBlurLayerState();
}

class _WallpaperBlurLayerState extends State<_WallpaperBlurLayer>
    with SingleTickerProviderStateMixin {
  static const _fadeDuration = Duration(milliseconds: 120);

  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: _fadeDuration,
    // 创建时就已有纹理（例如本 patch 晚于纹理创建）→ 直接完全不透明，不淡入。
    value: widget.texture == null ? 0 : 1,
  )..addListener(_handleTick);

  void _handleTick() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(_WallpaperBlurLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasReady = oldWidget.texture != null;
    final isReady = widget.texture != null;
    if (!wasReady && isReady) {
      // 0 → 1 的 forward 不会同步改 value（不 notify → 不会在 build 期 setState）。
      _fade.forward();
    } else if (wasReady && !isReady) {
      // 纹理被回收：本帧照常用兜底，下一帧再把进度归零（避免 build 期 notify）。
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.texture == null) _fade.value = 0;
      });
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alpha = _fade.value;
    final showFallback = widget.texture == null || alpha < 1;
    return Stack(
      fit: StackFit.passthrough,
      // 卡片可能画出自己边界（边框/入场缩放）：保持与改动前一样不裁剪。
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: showFallback ? widget.fallback : const SizedBox.shrink(),
          ),
        ),
        _WallpaperBlurTexturePatch(
          texture: widget.texture,
          alpha: alpha,
          covered: widget.covered,
          scale: widget.scale,
          box: widget.box,
          radius: widget.radius,
          scrollPositions: widget.scrollPositions,
          child: widget.child,
        ),
      ],
    );
  }
}

class _WallpaperBlurTexturePatch extends SingleChildRenderObjectWidget {
  final ui.Image? texture;
  final double alpha;
  final Rect covered;
  final double scale;
  final ValueGetter<RenderBox?> box;
  final double radius;
  final List<ScrollPosition> scrollPositions;

  const _WallpaperBlurTexturePatch({
    required this.texture,
    required this.alpha,
    required this.covered,
    required this.scale,
    required this.box,
    required this.radius,
    required this.scrollPositions,
    super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderWallpaperBlurPatch()
      ..texture = texture
      ..alpha = alpha
      ..covered = covered
      ..scale = scale
      ..box = box
      ..radius = radius
      ..scrollPositions = scrollPositions;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWallpaperBlurPatch renderObject,
  ) {
    renderObject
      ..texture = texture
      ..alpha = alpha
      ..covered = covered
      ..scale = scale
      ..box = box
      ..radius = radius
      ..scrollPositions = scrollPositions;
  }
}

/// 活动中的模糊切片。[SchedulerBinding] 没有「移除常驻帧回调」的接口，因此
/// 全局只注册**一条**帧回调，由它遍历这里登记的切片（通常只有几个）。
///
/// 用 [List] 而不是 [Set]：每帧遍历不做临时拷贝（`Set.toList` 会每帧分配）。
final List<RenderWallpaperBlurPatch> _activeBlurPatches =
    <RenderWallpaperBlurPatch>[];
bool _blurFrameCallbackRegistered = false;

void _handleBlurPatchFrame(Duration timeStamp) {
  // 直接在 List 上按索引遍历：不产生每帧临时分配，且遍历中被 detach 也安全。
  for (var index = 0; index < _activeBlurPatches.length; index++) {
    _activeBlurPatches[index]._checkMoved();
  }
}

/// 把 [texture] 中与自身全局位置对应的区域 1:1 画在自己的圆角区域下。
///
/// 坐标换算与 [RenderWallpaperPatch] 同源，但更严格：**两个角点**都过
/// `localToGlobal(ancestor: backdrop)` 换算到 backdrop 坐标系，因此祖先链上的
/// `Transform` 矩阵（回弹拉伸的 `scaleY`、翻页的平移）全部被算进几何里：
/// * 纯平移（滚动/翻页）→ 与 `RenderWallpaperPatch` 的 `(offset - origin)` 等价；
/// * 带缩放（`_TransformStretchIndicator` 的 `Matrix4.diagonal3Values(1, 1+s, 1)`）
///   → 拿到的是屏幕上被拉长的矩形，采样区域随之变大，而绘制目标仍是**局部**
///   矩形（随后由祖先 Transform 拉伸），两者 1:1 抵消：模糊不消失、不被二次
///   拉伸或拖动，始终贴住固定壁纸。
///
/// 另用每帧的 `localToGlobal` 几何变化检测「被移动/被拉伸但没有重绘」（典型场景：
/// 列表项是 RepaintBoundary，滚动/拉伸时只改图层不重绘），此时主动
/// `markNeedsPaint()`，保证切片始终跟随卡片在壁纸上的真实几何。
class RenderWallpaperBlurPatch extends RenderProxyBox {
  ui.Image? _texture;
  double _alpha = 1;
  Rect _covered = Rect.zero;
  double _scale = 0;
  ValueGetter<RenderBox?>? _box;
  double _radius = 0;

  /// 所有祖先滚动容器的 Position（内层列表 + 外层 PageView / TabBarView …）。
  List<ScrollPosition> _scrollPositions = const <ScrollPosition>[];

  /// 「只在滚动/翻页/回弹活跃时才每帧检查几何」：位置为 null（不在滚动容器里）
  /// 时保持每帧检查（保守），拿到 [ScrollPosition] 时由 `isScrollingNotifier` 驱动。
  bool _trackMotion = true;

  /// 滚动停止后的**回弹收尾宽限窗口**截止时刻（[_motionClock] 毫秒）。
  ///
  /// Android overscroll 的拉伸 spring-back 是 `_TransformStretchIndicator` 自己的
  /// AnimationController 驱动的，此时 `ScrollPosition` 已经 idle
  /// （`isScrollingNotifier == false`），但列表项仍在被祖先 `Transform` 拉伸/回弹；
  /// 若这时立刻停掉几何检查，RepaintBoundary 包着的列表项只会平移图层不重绘，
  /// 纹理切片就会停在旧几何（模糊被二次拉伸/错位）。所以滚动停止后再保留一段
  /// 宽限窗口继续每帧检查：spring-back 期间本来就有帧，检查零额外帧；窗口过后
  /// 空闲无帧 → 只剩一次早退。
  int _trackUntilMs = 0;

  /// 宽限窗口的**硬上限**：几何每帧都在变（回弹时间很长）时窗口会自动续期，
  /// 但绝不越过这个截止时刻，避免异常情况（例如永远抖动的祖先动画）一直检查。
  int _graceLimitMs = 0;

  /// 宽限窗口时长（覆盖 Android overscroll spring-back 的收尾，实测 <400ms）。
  static const Duration _motionGrace = Duration(milliseconds: 600);

  /// 宽限窗口硬上限（从滚动停止算起）。
  static const Duration _motionGraceLimit = Duration(milliseconds: 2000);

  /// 门控关闭后的兜底心跳：每 N 帧仍检查一次几何（可发现未识别的位移源）。
  static const int _idleCheckInterval = 10;

  int _idleFrames = 0;

  /// 单调时钟：只用于宽限窗口判定，与帧时间戳/系统时间无关。
  static final Stopwatch _motionClock = Stopwatch()..start();

  static int get _nowMs => _motionClock.elapsedMilliseconds;

  /// 上次绘制时本组件在 **backdrop 坐标系** 里的真实几何（含祖先 Transform）。
  Rect? _paintedGeometry;

  set texture(ui.Image? value) {
    if (identical(_texture, value)) return;
    _texture = value;
    markNeedsPaint();
  }

  set alpha(double value) {
    if (_alpha == value) return;
    _alpha = value;
    markNeedsPaint();
  }

  set covered(Rect value) {
    if (_covered == value) return;
    _covered = value;
    markNeedsPaint();
  }

  set scale(double value) {
    if (_scale == value) return;
    _scale = value;
    markNeedsPaint();
  }

  set box(ValueGetter<RenderBox?>? value) {
    if (_box == value) return;
    _box = value;
    markNeedsPaint();
  }

  set radius(double value) {
    if (_radius == value) return;
    _radius = value;
    markNeedsPaint();
  }

  /// 监听**所有**祖先滚动位置（内层列表 + 外层 PageView / TabBarView …）。
  ///
  /// 任一 `isScrolling` → 每帧检查；全部 idle → 开 [_motionGrace] 宽限窗口
  /// （覆盖 Android overscroll 的 spring-back 收尾）。列表为空（不在任何滚动
  /// 容器里，如 `CardBlurViewport` 的容器级模糊层）→ 保守地每帧检查。
  set scrollPositions(List<ScrollPosition> value) {
    if (_sameScrollPositions(_scrollPositions, value)) return;
    for (final position in _scrollPositions) {
      position.isScrollingNotifier.removeListener(_handleScrollActivity);
    }
    _scrollPositions = List<ScrollPosition>.of(value);
    for (final position in _scrollPositions) {
      position.isScrollingNotifier.addListener(_handleScrollActivity);
    }
    // 绑定瞬间只镜像当前状态，**不开宽限窗口**：打开含大量 CommonCard 的页面时
    // 所有 patch 会同时绑定，若一律开 600ms 窗口就会在转场帧上产生 N 次几何
    // 检查的突发。万一绑定那一刻正处于回弹收尾，由 1/10 心跳兜底（~10 帧自愈）。
    _trackMotion = _isAnyScrolling();
    markNeedsPaint();
  }

  static bool _sameScrollPositions(
    List<ScrollPosition> a,
    List<ScrollPosition> b,
  ) {
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (!identical(a[index], b[index])) return false;
    }
    return true;
  }

  /// 当前是否有任一祖先滚动容器正在滚动（含 PageView/TabBarView 横滑）。
  bool _isAnyScrolling() {
    if (_scrollPositions.isEmpty) return true;
    for (final position in _scrollPositions) {
      if (position.isScrollingNotifier.value) return true;
    }
    return false;
  }

  /// 开一段「回弹收尾」宽限窗口：滚动停止后继续每帧检查几何一段时间。
  void _openGraceWindow() {
    final now = _nowMs;
    _trackUntilMs = now + _motionGrace.inMilliseconds;
    _graceLimitMs = now + _motionGraceLimit.inMilliseconds;
  }

  /// 任一祖先滚动容器开始滚动/翻页/回弹 → 恢复每帧几何检查；
  /// 全部停下来 → **不是立刻停**，而是开一个 [_motionGrace] 宽限窗口（覆盖
  /// Android overscroll 的 spring-back 收尾），同时在帧末（安全时机，避开
  /// build/paint 期）补一次对齐。
  void _handleScrollActivity() {
    if (_scrollPositions.isEmpty) {
      _trackMotion = true;
      return;
    }
    if (_isAnyScrolling()) {
      _trackMotion = true;
      return;
    }
    _trackMotion = false;
    _openGraceWindow();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) _checkMoved(force: true);
    });
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _activeBlurPatches.add(this);
    if (!_blurFrameCallbackRegistered) {
      _blurFrameCallbackRegistered = true;
      SchedulerBinding.instance.addPersistentFrameCallback(
        _handleBlurPatchFrame,
      );
    }
  }

  @override
  void detach() {
    _activeBlurPatches.remove(this);
    for (final position in _scrollPositions) {
      position.isScrollingNotifier.removeListener(_handleScrollActivity);
    }
    _scrollPositions = const <ScrollPosition>[];
    // 重新 attach 时若没走到 updateRenderObject，保守地退回「每帧检查」。
    _trackMotion = true;
    _paintedGeometry = null;
    super.detach();
  }

  /// 本组件在 backdrop 坐标系里的真实矩形：**两个角点**都过
  /// `getTransformTo(backdrop)`，因此祖先链上的
  /// `Transform`（例如回弹拉伸的 `scaleY` 矩阵）会被算进来 —— 拉伸时拿到的是
  /// 「屏幕上被拉长的卡片」而不是未变换的布局矩形。
  ///
  /// 只做一次 `getTransformTo`（两次 `localToGlobal` 会各自走一遍祖先链）。
  Rect _backdropGeometry(RenderBox backdrop) {
    final transform = getTransformTo(backdrop);
    final topLeft = MatrixUtils.transformPoint(transform, Offset.zero);
    final bottomRight = MatrixUtils.transformPoint(
      transform,
      Offset(size.width, size.height),
    );
    return Rect.fromLTRB(
      math.min(topLeft.dx, bottomRight.dx),
      math.min(topLeft.dy, bottomRight.dy),
      math.max(topLeft.dx, bottomRight.dx),
      math.max(topLeft.dy, bottomRight.dy),
    );
  }

  /// 仅在有帧时执行；几何（位置**或**拉伸比例）变了才要求重绘，不会自激出空帧。
  ///
  /// 门控：`_trackMotion`（正在滚动/翻页/回弹）或仍在回弹收尾宽限窗口内才检查；
  /// 两者都不满足时只做一次整数比较就返回 —— 空闲页面零成本。
  void _checkMoved({bool force = false}) {
    final now = _nowMs;
    final isInGrace = now < _trackUntilMs;
    if (!force && !_trackMotion && !isInGrace) {
      // 兜底心跳：门控完全关闭时每 [_idleCheckInterval] 帧仍校正一次，防止
      // 未识别的位移源（如由独立 AnimationController 驱动的祖先 Transform）
      // 让切片永久错位 —— 最坏只错 ~10 帧，代价是原来的 1/10。
      _idleFrames++;
      if (_idleFrames % _idleCheckInterval != 0) return;
    } else {
      _idleFrames = 0;
    }
    if (!attached || !hasSize) return;
    final backdrop = _box?.call();
    // 帧回调可能在页面切换的中途执行：backdrop 已 detach 时直接跳过。
    if (backdrop == null || !backdrop.attached || !backdrop.hasSize) return;
    final geometry = _backdropGeometry(backdrop);
    if (geometry.isEmpty || geometry == _paintedGeometry) return;
    markNeedsPaint();
    // 宽限窗口内几何还在变（回弹时间偏长）→ 续期，但不超过硬上限。
    if (isInGrace && now < _graceLimitMs) {
      _trackUntilMs = math.min(
        now + _motionGrace.inMilliseconds,
        _graceLimitMs,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _paintTexture(context.canvas, offset);
    super.paint(context, offset);
  }

  void _paintTexture(Canvas canvas, Offset offset) {
    final texture = _texture;
    final backdrop = _box?.call();
    final scale = _scale;
    final alpha = _alpha;
    if (texture == null || backdrop == null || !backdrop.hasSize) return;
    // 与 `_checkMoved` 对称的防御：切页中途 backdrop 可能已 detach。
    if (!backdrop.attached || alpha <= 0) return;
    if (scale <= 0 || size.isEmpty) return;
    final cardRect = _backdropGeometry(backdrop);
    _paintedGeometry = cardRect;
    if (cardRect.isEmpty) return;
    final visible = cardRect.intersect(_covered);
    if (visible.isEmpty) return;
    final textureRect = Rect.fromLTWH(
      0,
      0,
      texture.width.toDouble(),
      texture.height.toDouble(),
    );
    // 采样区域：可见部分（backdrop 坐标系）换算成纹理像素。
    var sampled = visible;
    var source = Rect.fromLTRB(
      (sampled.left - _covered.left) * scale,
      (sampled.top - _covered.top) * scale,
      (sampled.right - _covered.left) * scale,
      (sampled.bottom - _covered.top) * scale,
    );
    if (source.left < textureRect.left ||
        source.top < textureRect.top ||
        source.right > textureRect.right ||
        source.bottom > textureRect.bottom) {
      // 只可能出现在纹理边缘的浮点误差上：同步收缩 src/sampled 保持 1:1 对齐。
      final clipped = source.intersect(textureRect);
      if (clipped.isEmpty) return;
      source = clipped;
      sampled = Rect.fromLTRB(
        _covered.left + clipped.left / scale,
        _covered.top + clipped.top / scale,
        _covered.left + clipped.right / scale,
        _covered.top + clipped.bottom / scale,
      );
    }
    // 画布此时处于**局部**（未含祖先 Transform）坐标系；把 sampled 在卡片矩形里
    // 的相对位置映射回局部矩形，祖先 Transform 之后再把它拉成 cardRect，
    // 于是「采样的壁纸区域」与「最终渲染出的卡片几何」严格 1:1 对齐：
    // 拉伸时模糊既不会消失，也不会被二次拉伸/位移。
    final target = Rect.fromLTRB(
      offset.dx + (sampled.left - cardRect.left) / cardRect.width * size.width,
      offset.dy + (sampled.top - cardRect.top) / cardRect.height * size.height,
      offset.dx + (sampled.right - cardRect.left) / cardRect.width * size.width,
      offset.dy +
          (sampled.bottom - cardRect.top) / cardRect.height * size.height,
    );
    canvas
      ..save()
      ..clipRSuperellipse(
        RSuperellipse.fromRectAndRadius(
          offset & size,
          Radius.circular(_radius),
        ),
      )
      ..drawImageRect(
        texture,
        source,
        target,
        // 纹理本身已模糊，双线性上采样足够；low 比 medium 便宜（不建 mipmap）。
        // alpha < 1 只出现在「暖机兜底 → 纹理」的交叉淡入（约 120ms）里：
        // drawImage 用 paint.color 的 alpha 调制即可，不需要 saveLayer。
        Paint()
          ..filterQuality = FilterQuality.low
          ..color = Color.fromRGBO(255, 255, 255, alpha),
      )
      ..restore();
  }
}

abstract interface class WallpaperTarget {
  WallpaperPage get wallpaperPage;
}

mixin WallpaperToolsTarget implements WallpaperTarget {
  @override
  WallpaperPage get wallpaperPage => WallpaperPage.tools;
}

mixin WallpaperProxiesTarget implements WallpaperTarget {
  @override
  WallpaperPage get wallpaperPage => WallpaperPage.proxies;
}

mixin WallpaperProfilesTarget implements WallpaperTarget {
  @override
  WallpaperPage get wallpaperPage => WallpaperPage.profiles;
}

mixin WallpaperEditorTarget implements WallpaperTarget {
  @override
  WallpaperPage get wallpaperPage => WallpaperPage.editor;
}

mixin WallpaperConnectionsTarget implements WallpaperTarget {
  @override
  WallpaperPage get wallpaperPage => WallpaperPage.connections;
}

class WallpaperPanel extends ConsumerWidget {
  final WallpaperPage? page;
  final Widget child;

  const WallpaperPanel({super.key, this.page, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page =
        this.page ??
        switch (child) {
          WallpaperTarget(:final wallpaperPage) => wallpaperPage,
          _ => WallpaperPage.settings,
        };
    final isTab = WallpaperPage.tabs.contains(page);
    final isMobileView = ref.watch(isMobileViewProvider);
    final isShown = ref.watch(
      themeSettingProvider.select(
        (state) => !state.wallpaper.hiddenPages.contains(page),
      ),
    );
    final veil = ref.watch(wallpaperProvider.select((state) => state?.veil));
    final alpha = switch (isShown) {
      true => isTab || page == WallpaperPage.toolbox ? 0.0 : veil ?? 0,
      false => isMobileView ? 0.0 : 1.0,
    };
    final body = WallpaperScope(
      isEnabled: isShown,
      child: WallpaperVeil(
        alpha: veil == null ? 0 : alpha,
        isRounded: system.isDesktop && !isMobileView,
        child: child,
      ),
    );
    if (isTab) return body;
    return WallpaperBackdrop(isEnabled: isShown && isMobileView, child: body);
  }
}

class WallpaperVeil extends StatelessWidget {
  final double alpha;
  final bool isRounded;
  final Widget child;

  const WallpaperVeil({
    super.key,
    required this.alpha,
    required this.isRounded,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: alpha == 0
          ? const BoxDecoration()
          : BoxDecoration(
              color: context.colorScheme.pageColor.withValues(alpha: alpha),
              borderRadius: isRounded
                  ? const BorderRadius.only(
                      topLeft: Radius.circular(wallpaperPanelRadius),
                    )
                  : null,
            ),
      child: child,
    );
  }
}

class WallpaperHost extends ConsumerStatefulWidget {
  final Widget child;

  const WallpaperHost({super.key, required this.child});

  @override
  ConsumerState<WallpaperHost> createState() => _WallpaperHostState();
}

class _WallpaperHostState extends ConsumerState<WallpaperHost>
    with WidgetsBindingObserver {
  static const _firstFrameLimit = Duration(milliseconds: 400);
  static const _blendHeight = 24.0;
  Timer? _firstFrameTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    globalState.backgroundMode.addListener(_restore);
    if (isWallpaperSupported &&
        ref.read(themeSettingProvider).wallpaper.file != null &&
        ref.read(wallpaperProvider) == null) {
      WidgetsBinding.instance.deferFirstFrame();
      _firstFrameTimer = Timer(_firstFrameLimit, _releaseFirstFrame);
    }
    ref.listenManual(
      themeSettingProvider.select((state) => state.wallpaper),
      (_, _) => _update(),
    );
  }

  @override
  void didHaveMemoryPressure() {
    if (!system.isAndroid || !globalState.backgroundMode.value) return;
    unawaited(ref.read(wallpaperProvider.notifier).setReduced(true));
  }

  void _restore() {
    if (globalState.backgroundMode.value) return;
    unawaited(ref.read(wallpaperProvider.notifier).setReduced(false));
  }

  void _releaseFirstFrame() {
    final timer = _firstFrameTimer;
    if (timer == null) return;
    timer.cancel();
    _firstFrameTimer = null;
    WidgetsBinding.instance.allowFirstFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  WallpaperRequest? _request() {
    if (!isWallpaperSupported) return null;
    final props = ref.read(themeSettingProvider).wallpaper;
    final window = MediaQuery.sizeOf(context);
    final size = wallpaperAreaOf(window);
    if (props.file == null) return null;
    return (
      props: props,
      scheme: ref.read(genColorSchemeProvider(Theme.of(context).brightness)),
      size: size,
      ratio: MediaQuery.devicePixelRatioOf(context),
      head: wallpaperHeadOf(window, MediaQuery.viewPaddingOf(context).top),
      blend: window.height > size.height ? _blendHeight / size.height : 0,
    );
  }

  Future<void> _update() async {
    if (MediaQuery.sizeOf(context).isEmpty) return;
    final request = _request();
    await Future<void>.value();
    if (!mounted) return;
    await ref.read(wallpaperProvider.notifier).update(request);
    _releaseFirstFrame();
  }

  @override
  void dispose() {
    _releaseFirstFrame();
    globalState.backgroundMode.removeListener(_restore);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class WallpaperLabel extends StatelessWidget {
  final Widget child;

  const WallpaperLabel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final opacity = WallpaperScope.opacityOf(context);
    if (opacity == null) return child;
    return CustomPaint(
      painter: _WallpaperLabelPainter(
        context.colorScheme.cardColor.withValues(alpha: opacity),
        WallpaperScope.borderSideOf(context.colorScheme),
      ),
      child: child,
    );
  }
}

class _WallpaperLabelPainter extends CustomPainter {
  static const _maxRadius = 14.0;

  final Color color;
  final BorderSide side;

  const _WallpaperLabelPainter(this.color, this.side);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Rect.fromLTWH(-8, -3, size.width + 16, size.height + 6);
    final shape = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(math.min(bounds.height / 2, _maxRadius)),
    );
    canvas
      ..drawRRect(shape, Paint()..color = color)
      ..drawRRect(shape.deflate(side.width / 2), side.toPaint());
  }

  @override
  bool shouldRepaint(_WallpaperLabelPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.side != side;
}
