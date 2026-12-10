import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/widgets/fade_box.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import 'text.dart';

class Info {
  final String label;
  final IconData? iconData;
  final TextStyle? style;

  const Info({required this.label, this.iconData, this.style});
}

class InfoHeader extends StatelessWidget {
  final Info info;
  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  const InfoHeader({
    super.key,
    required this.info,
    this.padding,
    List<Widget>? actions,
  }) : actions = actions ?? const [];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? baseInfoEdgeInsets,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 1,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (info.iconData != null) ...[
                  Icon(
                    context.resolveIcon(info.iconData!),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  flex: 1,
                  child: TooltipText(
                    text: EmojiText(
                      info.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (info.style ?? Theme.of(context).textTheme.titleSmall)
                              ?.copyWith(
                                color:
                                    info.style?.color ??
                                    context.colorScheme.onSurfaceVariant,
                              ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [...actions],
          ),
        ],
      ),
    );
  }
}

const _lightShadows = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 0.5)),
  BoxShadow(color: Color(0x0A000000), offset: Offset(0, 2), blurRadius: 4),
  BoxShadow(
    color: Color(0x14000000),
    offset: Offset(0, 10),
    blurRadius: 26,
    spreadRadius: -6,
  ),
];

const _darkShadows = [
  BoxShadow(color: Color(0x80000000), offset: Offset(0, 1)),
  BoxShadow(
    color: Color(0x80000000),
    offset: Offset(0, 8),
    blurRadius: 22,
    spreadRadius: -6,
  ),
];

const _lightSubtleShadows = [
  BoxShadow(color: Color(0x0E000000), offset: Offset(0, 1.5), blurRadius: 3),
];

const _darkSubtleShadows = [
  BoxShadow(color: Color(0x30000000), offset: Offset(0, 1.5), blurRadius: 3.5),
];

class CommonCard extends StatelessWidget {
  const CommonCard({
    super.key,
    bool? isSelected,
    this.type = CommonCardType.plain,
    this.onPressed,
    this.onLongPress,
    this.selectWidget,
    this.radius,
    required this.child,
    this.padding,
    this.enterAnimated = false,
    this.info,
    this.clipBehavior = Clip.antiAlias,
    this.elevated = true,
    this.subtle = false,
    this.useBlurTexture = kUseBlurTextureDefault,
  }) : isSelected = isSelected ?? false;

  final bool enterAnimated;
  final bool isSelected;
  final void Function()? onPressed;
  final void Function()? onLongPress;
  final Widget? selectWidget;
  final Widget child;
  final EdgeInsets? padding;
  final Info? info;
  final CommonCardType type;
  final double? radius;
  final Clip clipBehavior;
  final bool elevated;
  final bool subtle;

  /// 是否改用「预模糊壁纸纹理」采样替代实时 `BackdropFilter`（POC）。
  ///
  /// 默认取编译期开关 [kUseBlurTextureDefault]（默认 false = 现有行为）。
  /// true 时用 [WallpaperBlurPatch] 替代
  /// `ClipRSuperellipse + BackdropFilter.grouped`：纹理画在最底层，卡片自身
  /// 的半透底色/边框/圆角/按压态仍由 [OutlinedButton] 画在纹理之上（层叠不变）。
  final bool useBlurTexture;

  // final WidgetStateProperty<Color?>? backgroundColor;
  // final WidgetStateProperty<BorderSide?>? borderSide;

  BorderSide getBorderSide(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    final hoverColor = isSelected
        ? colorScheme.primary.opacity80
        : colorScheme.primary.opacity60;
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed)) {
      return BorderSide(
        color: hoverColor,
        strokeAlign: BorderSide.strokeAlignInside,
      );
    }
    if (!isSelected && WallpaperScope.translucencyOf(context) != null) {
      return WallpaperScope.borderSideOf(colorScheme);
    }
    if (elevated && !isSelected && !subtle) return BorderSide.none;
    final isLight = colorScheme.brightness == Brightness.light;
    final alpha = isSelected
        ? 1.0
        : (subtle
              ? (isLight ? 0.35 : 0.15)
              : (elevated ? (isLight ? 0.65 : 0.35) : (isLight ? 0.8 : 0.4)));
    return BorderSide(
      color: isSelected
          ? colorScheme.primary
          : colorScheme.outlineVariant.withValues(alpha: alpha),
      strokeAlign: BorderSide.strokeAlignInside,
    );
  }

  Color getBackgroundColor(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    final base = isSelected
        ? (type == CommonCardType.filled
              ? colorScheme.secondaryContainer.opacity80
              : colorScheme.secondaryContainer)
        : colorScheme.cardColor;
    final tint = states.contains(WidgetState.pressed)
        ? 0.07
        : (states.contains(WidgetState.hovered) ? 0.03 : 0.0);
    final color = tint == 0
        ? base
        : Color.alphaBlend(colorScheme.primary.withValues(alpha: tint), base);
    final opacity = WallpaperScope.translucencyOf(context);
    if (opacity == null) return color;
    return color.withValues(alpha: opacity);
  }

  @override
  Widget build(BuildContext context) {
    final actualRadius = radius ?? 24.0;
    var childWidget = child;

    if (info != null) {
      childWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InfoHeader(
            padding: baseInfoEdgeInsets.copyWith(bottom: 0),
            info: info!,
          ),
          Flexible(flex: 1, child: child),
        ],
      );
    }

    if (selectWidget != null && isSelected) {
      final List<Widget> children = [];
      children.add(childWidget);
      children.add(Positioned.fill(child: selectWidget!));
      childWidget = Stack(children: children);
    }

    final isInteractive = onPressed != null || onLongPress != null;
    final isLight = context.colorScheme.brightness == Brightness.light;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(actualRadius),
    );
    Widget buildCard(WidgetStatesController? controller) {
      Widget card = OutlinedButton(
        statesController: controller,
        onLongPress: onLongPress,
        clipBehavior: clipBehavior,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          shape: WidgetStatePropertyAll(shape),
          iconColor: WidgetStatePropertyAll(context.colorScheme.primary),
          iconSize: WidgetStateProperty.all(20),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => getBackgroundColor(context, states),
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => getBorderSide(context, states),
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          minimumSize: WidgetStatePropertyAll(isInteractive ? null : Size.zero),
          tapTargetSize: isInteractive
              ? null
              : MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed,
        child: childWidget,
      );

      final hasShadows =
          (elevated || subtle) &&
          WallpaperScope.translucencyOf(context) == null;
      if (hasShadows) {
        final shadows = subtle
            ? (isLight ? _lightSubtleShadows : _darkSubtleShadows)
            : (isLight ? _lightShadows : _darkShadows);
        card = DecoratedBox(
          decoration: ShapeDecoration(shape: shape, shadows: shadows),
          child: card,
        );
      }
      return card;
    }

    final card = isInteractive
        ? _CardPressScale(builder: buildCard)
        : buildCard(null);

    // 入场 fade/scale 放进 filter 内层：filter 始终 opacity=1 只对卡片内容淡入，
    // 避免外层 Opacity(saveLayer) 隔离 backdrop，导致切换页面时“先清晰/空白再出现模糊”的闪一下。
    Widget content = card;
    if (enterAnimated) content = FadeScaleEnterBox(child: content);

    final sigma = WallpaperScope.cardBlurSigmaOf(context);
    if (sigma > 0) {
      if (useBlurTexture) {
        // POC：纹理路径。圆角裁剪 + 纹理采样都在 patch 内部完成，零 filter；
        // 纹理未就绪时 patch 内部临时退回 BackdropFilter.grouped（sigma 驱动）。
        return WallpaperBlurPatch(
          radius: actualRadius,
          sigma: sigma,
          child: content,
        );
      }
      // 真·实时背景模糊：BackdropFilter.grouped 自动向上查找最近 WallpaperBackdrop
      // 的 BackdropGroup，以真实壁纸为 backdrop 做合成阶段模糊；clip 到卡片圆角限定范围。
      // 所有卡片 filter 参数完全一致 → 引擎合并为单次背景捕获/模糊 pass（Haze 等价）。
      return ClipRSuperellipse(
        borderRadius: BorderRadius.circular(actualRadius),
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
    return content;
  }
}

/// 统一卡片表面层：全库共用的「底色 + 超级椭圆圆角 + 壁纸边框 + 实时背景模糊」。
///
/// 与 [CommonCard] 共享同一套壁纸语义，供非交互的自定义卡片（统计条、列表行、
/// 分组容器等）复用，避免各页面各写一套 fill/border/blur 造成观感不一致：
/// * 底色默认为 [ColorScheme.cardColor]，壁纸下其 alpha 由
///   [WallpaperScope.translucencyOf] 决定；无壁纸时保持完全不透明。
/// * 边框：壁纸下用 [WallpaperScope.borderSideOf] 高光边框；无壁纸时用
///   `outlineVariant`（亮 0.45 / 暗 0.25），即两种情况下都保留边框。
/// * 壁纸下按 [WallpaperScope.cardBlurSigmaOf] 做 compositor 级实时背景模糊，
///   其 filter 参数与 [CommonCard] 完全一致，引擎会合并为单次背景捕获/模糊；
///   底色与边框画在 filter 内层（模糊之上）。
class CardSurface extends StatelessWidget {
  const CardSurface({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.color,
    this.border = true,
    this.enableBlur = true,
    this.useBlurTexture = kUseBlurTextureDefault,
  });

  /// 卡片内容。
  final Widget child;

  /// 圆角半径。
  final double radius;

  /// 内容内边距。
  final EdgeInsetsGeometry? padding;

  /// 底色，默认为 [ColorScheme.cardColor]。
  final Color? color;

  /// 是否绘制边框（壁纸下为 [WallpaperScope.borderSideOf]，无壁纸为
  /// `outlineVariant`）。
  final bool border;

  /// 是否启用实时背景模糊（仅在壁纸下生效）。
  final bool enableBlur;

  /// 是否改用「预模糊壁纸纹理」采样（POC，默认跟 [kUseBlurTextureDefault]）。
  ///
  /// true 时用 [WallpaperBlurPatch]（一次生成、按位置采样，零 BackdropFilter）
  /// 替代 `ClipRSuperellipse + BackdropFilter.grouped`；纹理未就绪的前几帧会
  /// 自动退回实时模糊，就绪后无缝切走。false 时行为与改动前完全一致。
  final bool useBlurTexture;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final translucency = WallpaperScope.translucencyOf(context);
    final sigma = enableBlur ? WallpaperScope.cardBlurSigmaOf(context) : 0.0;
    final baseColor = color ?? colorScheme.cardColor;
    final backgroundColor = translucency == null
        ? baseColor
        : baseColor.withValues(alpha: translucency);
    var side = BorderSide.none;
    if (border) {
      if (translucency != null) {
        // 壁纸下走与 CommonCard 一致的统一高光边框。
        side = WallpaperScope.borderSideOf(colorScheme);
      } else {
        // 无壁纸时保留常规边框（与 CommonCard 常规态同色同透明度）。
        side = BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: colorScheme.brightness == Brightness.light ? 0.45 : 0.25,
          ),
          strokeAlign: BorderSide.strokeAlignInside,
        );
      }
    }

    // 底色/边框必须画在 filter 内层（即模糊之上），与 CommonCard 的层叠一致：
    // filter 在底层模糊壁纸，DecoratedBox 再叠底色与边框。若反过来（DecoratedBox
    // 包住 filter），底色的 alpha 会先压到 backdrop 上、边框也会被模糊走样。
    Widget surface = DecoratedBox(
      decoration: ShapeDecoration(
        color: backgroundColor,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        ),
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );

    if (sigma > 0) {
      if (useBlurTexture) {
        // POC：模糊纹理采样（圆角裁剪 + 采样都在 patch 内部完成，不再建 filter）。
        surface = WallpaperBlurPatch(
          radius: radius,
          sigma: sigma,
          child: surface,
        );
      } else {
        // clip 到卡片圆角，保证模糊不会溢出到卡片之外的留白/沟槽。
        surface = ClipRSuperellipse(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter.grouped(
            filter: ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: ui.TileMode.mirror,
            ),
            child: surface,
          ),
        );
      }
    }

    return surface;
  }
}

/// 长列表/滚动区的「单一背景模糊层」。
///
/// 与 [CommonCard] / [CardSurface] 的「一个卡片一个 filter」不同，本组件把
/// **整块列表当作一个背景模糊层**：整个子树只创建一个
/// [BackdropFilter.grouped]，因此 filter 数量与列表条目数无关，长列表滚动
/// 时不会随条目数增加昂贵的背景捕获/模糊 pass（参考 BiliPai / Haze 的
/// `hazeSource` + 单个 `hazeBlur` 模型）。
///
/// 列表项自身只负责 `cardColor + translucency` 半透底色，模糊由本组件在
/// 下层统一完成，透过半透底色呈现磨砂质感；分隔线/分组外框仍由列表项绘制。
///
/// 使用约束与细节：
/// * 必须放在有界约束里（例如 `Expanded` / 有高度的 `LayoutBuilder`），
///   因为它用 [Stack] 铺满父约束。
/// * [padding] **只用于把模糊区域对齐到卡片列**（例如列表项左右各缩进 16、
///   中间行卡片列在 x=16..w-16），不会影响布局或内容尺寸 —— 所以
///   0%/无壁纸时直接返回原始子树，布局与改动前完全一致。
/// * 模糊层只裁剪自身（[radius] 圆角），**不裁剪内容**：滚动时半透卡片
///   不会被圆角切角。
/// * 传入 [controller] 或 [contentExtent] 时，模糊层会**按内容实际高度收敛**：
///   短列表（内容不满屏）时模糊只覆盖卡片内容，末条以下留白保持清晰；长列表
///   （内容超出视口）时仍铺满整个视口。未提供时保持铺满视口的旧行为。
///   内容高度未知的首帧会先按可用高度铺满（不会「先清晰再模糊」），测到后收敛。
class CardBlurViewport extends StatefulWidget {
  const CardBlurViewport({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.controller,
    this.contentExtent,
    this.useBlurTexture = kUseBlurTextureDefault,
  });

  /// 列表/滚动内容。
  final Widget child;

  /// 模糊层圆角半径。
  final double radius;

  /// 模糊矩形的 inset（top/left/right/bottom），只影响模糊层、不影响布局。
  ///
  /// 用于把模糊区对齐到「卡片行区域」：垂直方向用于避开列表 `SliverPadding`
  /// 的上下留白（否则首/末卡片外会多出一圈模糊），水平方向用于对齐卡片列
  /// （例如列表项左右各缩进 16）。收敛模式下会随滚动偏移平移并裁掉多余部分。
  final EdgeInsetsGeometry? padding;

  /// 关联列表的滚动控制器；提供后按内容实际高度收敛模糊层。
  final ScrollController? controller;

  /// 显式指定的内容高度（已含内边距）。提供时优先于内部测量。
  final double? contentExtent;

  /// 是否改用「预模糊壁纸纹理」采样（POC，默认跟 [kUseBlurTextureDefault]）。
  ///
  /// true 时模糊层用 [WallpaperBlurPatch]（零 BackdropFilter）；
  /// 纹理未就绪时仍退回实时 `BackdropFilter.grouped`，保证观感连续。
  final bool useBlurTexture;

  @override
  State<CardBlurViewport> createState() => _CardBlurViewportState();
}

class _CardBlurViewportState extends State<CardBlurViewport> {
  /// 判断「是否进入顶部/底部 inset 区间」时的像素容差。
  static const double _geometryEpsilon = 0.5;

  final GlobalKey _contentKey = GlobalKey();
  double? _measuredExtent;
  bool _measureScheduled = false;

  /// 缓存 [ui.ImageFilter]，避免每帧重建导致 backdrop 重新模糊。
  ui.ImageFilter? _blurFilter;
  double? _blurFilterSigma;

  /// 上次布局后的模糊矩形与可用高度：滚动时用来判断矩形是否真的变了，
  /// 中段滚动（top=0 / height=available 恒定）可零 rebuild。
  double? _lastTop;
  double? _lastHeight;
  double? _availableHeight;

  /// 是否需要按内容高度收敛（否则保持铺满视口）。
  bool get _needsConverge =>
      widget.controller != null || widget.contentExtent != null;

  /// 当前滚动偏移；模糊矩形随之平移，保证只覆盖卡片行区域。
  double get _scrollOffset {
    final controller = widget.controller;
    if (controller != null && controller.hasClients) return controller.offset;
    return 0.0;
  }

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_handleScrollOrMetrics);
  }

  @override
  void didUpdateWidget(CardBlurViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleScrollOrMetrics);
      widget.controller?.addListener(_handleScrollOrMetrics);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleScrollOrMetrics);
    super.dispose();
  }

  /// 滚动 / 度量变化：**只有模糊矩形 top/height 实际变化时才 setState**。
  ///
  /// 中段滚动时 `top=0 / height=available` 恒定 → 直接 return，零 rebuild；
  /// 也不在这里测量内容高度（内容测量交给 [ScrollMetricsNotification] 与
  /// build 后首次补测），避免每个 scroll offset 都遍历 sliver。
  void _handleScrollOrMetrics() {
    if (!mounted || !_needsConverge) return;
    final controller = widget.controller;
    if (controller == null || !controller.hasClients) return;
    final available = _availableHeight;
    if (available == null) return; // 首次布局尚未完成，等 build/度量回调
    final rect = _resolveRect(
      available: available,
      contentHeight: widget.contentExtent ?? _measuredExtent,
    );
    final lastTop = _lastTop;
    final lastHeight = _lastHeight;
    if (lastTop != null &&
        lastHeight != null &&
        (rect.$1 - lastTop).abs() < _geometryEpsilon &&
        (rect.$2 - lastHeight).abs() < _geometryEpsilon) {
      return;
    }
    setState(() {});
  }

  /// 在布局后重测内容高度（避免在 build/layout 期间读渲染树）。
  void _scheduleMeasure() {
    if (!_needsConverge || !mounted || _measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      final extent = _measureContentExtent();
      // 仅在高度实际变化时 setState，避免「build → 测量 → setState」自激循环。
      if (extent != null && extent != _measuredExtent) {
        setState(() => _measuredExtent = extent);
      }
    });
  }

  /// 从渲染树读取滚动内容总高度。
  ///
  /// `ScrollPosition.maxScrollExtent` 在「内容比视口短」时会被 clamp 到 0，
  /// 无法反映真实内容高度；因此遍历子级 [RenderViewport] 的 sliver 几何，
  /// 累加 `scrollExtent`（含 `SliverPadding` 的内边距）得到真实内容高度。
  double? _measureContentExtent() {
    final renderObject = _contentKey.currentContext?.findRenderObject();
    if (renderObject == null) return null;
    RenderViewport? viewport;
    void visit(RenderObject object) {
      if (viewport != null) return;
      if (object is RenderViewport) {
        viewport = object;
        return;
      }
      object.visitChildren(visit);
    }

    visit(renderObject);
    final target = viewport;
    if (target == null) return null;
    var total = 0.0;
    RenderSliver? sliver = target.firstChild;
    while (sliver != null) {
      total += sliver.geometry?.scrollExtent ?? 0;
      sliver = target.childAfter(sliver);
    }
    return total;
  }

  EdgeInsets get _insets =>
      (widget.padding ?? EdgeInsets.zero).resolve(Directionality.of(context));

  /// 计算模糊矩形（相对视口的 top/height）。
  ///
  /// 对齐到「卡片行区域」：内容上下各有 SliverPadding，且随滚动偏移
  /// （pixels）平移，超出部分 clamp 掉；内容高度未知（首帧）时先铺满可用高度。
  (double top, double height) _resolveRect({
    required double available,
    required double? contentHeight,
  }) {
    if (contentHeight == null) {
      return (0.0, available.isFinite ? available : 0.0);
    }
    final insets = _insets;
    final contentTop = insets.top - _scrollOffset;
    final contentBottom =
        contentTop + math.max(0.0, contentHeight - insets.vertical);
    final limit = available.isFinite ? available : double.infinity;
    double clampAxis(double value) =>
        limit.isFinite ? value.clamp(0.0, limit) : math.max(0.0, value);
    final top = clampAxis(contentTop);
    return (top, math.max(0.0, clampAxis(contentBottom) - top));
  }

  ui.ImageFilter _filterFor(double sigma) {
    final cached = _blurFilter;
    if (cached != null && _blurFilterSigma == sigma) return cached;
    _blurFilterSigma = sigma;
    return _blurFilter = ui.ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: ui.TileMode.mirror,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sigma = WallpaperScope.cardBlurSigmaOf(context);
    if (sigma <= 0) return widget.child;
    final insets = (widget.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    if (!_needsConverge) {
      // 铺满视口（沿用旧行为），只按 inset 收缩矩形。
      return _buildStack(
        sigma: sigma,
        insets: insets,
        top: insets.top,
        height: null,
        child: widget.child,
      );
    }
    // 内容高度可变（未显式提供 contentExtent）时，build 后补测一次；
    // 其余情况靠 ScrollMetricsNotification / 首帧补测，避免每帧测量。
    if (widget.contentExtent == null) _scheduleMeasure();
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight;
        final contentHeight = widget.contentExtent ?? _measuredExtent;
        final rect = _resolveRect(
          available: available,
          contentHeight: contentHeight,
        );
        // 记录本次矩形与可用高度，供滚动监听做「是否变化」比较（中段零 rebuild）。
        _availableHeight = available;
        _lastTop = rect.$1;
        _lastHeight = rect.$2;
        return _buildStack(
          sigma: sigma,
          insets: insets,
          top: rect.$1,
          height: rect.$2,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (_) {
              _scheduleMeasure();
              return false;
            },
            child: widget.child,
          ),
        );
      },
    );
  }

  /// [height] 为 null 时模糊层用 inset 铺满视口；否则顶部对齐、只覆盖 [height]。
  Widget _buildStack({
    required double sigma,
    required EdgeInsets insets,
    required double top,
    required double? height,
    required Widget child,
  }) {
    final blurLayer = widget.useBlurTexture
        // POC：整层改成「一次生成的模糊纹理 + 按位置采样」，零 filter。
        ? WallpaperBlurPatch(
            radius: widget.radius,
            sigma: sigma,
            child: const SizedBox.expand(),
          )
        : ClipRSuperellipse(
            borderRadius: BorderRadius.circular(widget.radius),
            child: BackdropFilter.grouped(
              filter: _filterFor(sigma),
              // 模糊层自身不需要内容，铺满被裁剪区域即可。
              child: const SizedBox.expand(),
            ),
          );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        if (height == null)
          Positioned(
            top: insets.top,
            left: insets.left,
            right: insets.right,
            bottom: insets.bottom,
            child: IgnorePointer(child: blurLayer),
          )
        else if (height > 0)
          Positioned(
            top: top,
            left: insets.left,
            right: insets.right,
            height: height,
            child: IgnorePointer(child: blurLayer),
          ),
        KeyedSubtree(key: _contentKey, child: child),
      ],
    );
  }
}

class _CardPressScale extends StatefulWidget {
  const _CardPressScale({required this.builder});

  final Widget Function(WidgetStatesController controller) builder;

  @override
  State<_CardPressScale> createState() => _CardPressScaleState();
}

class _CardPressScaleState extends State<_CardPressScale> {
  final _controller = WidgetStatesController();
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleStates);
  }

  void _handleStates() {
    final pressed = _controller.value.contains(WidgetState.pressed);
    if (pressed == _pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleStates);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: _pressed
          ? const Duration(milliseconds: 100)
          : const Duration(milliseconds: 260),
      curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
      child: widget.builder(_controller),
    );
  }
}

class SelectIcon extends StatelessWidget {
  const SelectIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.inversePrimary,
      shape: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(4),
        child: const AppIcon(Icons.check, size: 16),
      ),
    );
  }
}

class SettingsBlock extends StatelessWidget {
  final String title;
  final List<Widget> settings;

  const SettingsBlock({super.key, required this.title, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          InfoHeader(info: Info(label: title)),
          Card(
            color: context.colorScheme.surfaceContainer,
            clipBehavior: Clip.antiAlias,
            child: Column(children: settings),
          ),
        ],
      ),
    );
  }
}
