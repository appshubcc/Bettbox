import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/widgets/fade_box.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:material_ui/material_ui.dart';

import 'text.dart';
import 'tv_focus.dart';

class Info {
  final String label;
  final IconData? iconData;
  final TextStyle? style;

  const Info({required this.label, this.iconData, this.style});
}

class TapMargin extends StatelessWidget {
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Widget child;

  const TapMargin({
    super.key,
    required this.margin,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(padding: margin, child: child),
    );
  }
}

class InfoHeader extends StatelessWidget {
  final Info info;
  final List<Widget> actions;
  final Widget? corner;
  final EdgeInsetsGeometry? padding;

  const InfoHeader({
    super.key,
    required this.info,
    this.padding,
    this.corner,
    List<Widget>? actions,
  }) : actions = actions ?? const [];

  @override
  Widget build(BuildContext context) {
    final corner = this.corner;
    final header = _buildHeader(context);
    if (corner == null) return header;
    return Row(
      children: [
        Expanded(child: header),
        corner,
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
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
          if (corner == null) const SizedBox(width: 8),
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

class _SoftShadowPainter extends CustomPainter {
  const _SoftShadowPainter({required this.shadows, required this.radius});

  static const _rings = 10;
  static const _arcs = 7;
  static const _ringLength = (_arcs + 1) * 4;

  static final _directions = [
    for (var i = 0; i < _ringLength; i++)
      Offset.fromDirection((i - i ~/ (_arcs + 1)) * math.pi / 2 / _arcs),
  ];

  static final _indices = Uint16List.fromList([
    for (var ring = 0; ring < _rings; ring++)
      for (var i = 0; i < _ringLength; i++)
        for (final (step, side) in const [
          (0, 0),
          (1, 0),
          (1, 1),
          (0, 0),
          (1, 1),
          (0, 1),
        ])
          (ring + step) * _ringLength + (i + side) % _ringLength,
  ]);

  final List<BoxShadow> shadows;
  final double radius;

  Vertices _buildMesh(Rect bounds, BoxShadow shadow) {
    final reach = shadow.blurSigma * 2;
    final halfSide = bounds.shortestSide / 2;
    final outermost = shadow.spreadRadius + reach;
    final innermost = math.max(shadow.spreadRadius - reach, -halfSide);
    final positions = Float32List((_rings + 1) * _ringLength * 2);
    final colors = Int32List((_rings + 1) * _ringLength);
    for (var ring = 0; ring <= _rings; ring++) {
      final spread = innermost + (outermost - innermost) * ring / _rings;
      final fade = (outermost - spread) / (reach * 2);
      final color = shadow.color
          .withValues(alpha: shadow.color.a * fade * fade * (3 - 2 * fade))
          .toARGB32();
      final corner = clampDouble(radius + spread, 0, halfSide + spread);
      final centers = bounds.inflate(spread - corner);
      for (var i = 0; i < _ringLength; i++) {
        final quadrant = i ~/ (_arcs + 1);
        final direction = _directions[i];
        final index = ring * _ringLength + i;
        positions[index * 2] =
            (quadrant == 0 || quadrant == 3 ? centers.right : centers.left) +
            direction.dx * corner;
        positions[index * 2 + 1] =
            (quadrant < 2 ? centers.bottom : centers.top) +
            direction.dy * corner;
        colors[index] = color;
      }
    }
    return Vertices.raw(
      VertexMode.triangles,
      positions,
      colors: colors,
      indices: _indices,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final shadow in shadows) {
      final bounds = (Offset.zero & size).shift(shadow.offset);
      if (shadow.blurRadius == 0) {
        canvas.drawRSuperellipse(
          RSuperellipse.fromRectAndRadius(bounds, Radius.circular(radius)),
          Paint()..color = shadow.color,
        );
        continue;
      }
      final mesh = _buildMesh(bounds, shadow);
      canvas.drawVertices(mesh, BlendMode.dst, Paint());
      mesh.dispose();
    }
  }

  @override
  bool shouldRepaint(_SoftShadowPainter oldDelegate) =>
      shadows != oldDelegate.shadows || radius != oldDelegate.radius;
}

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
  }) : isSelected = isSelected ?? false,
       _selectable = isSelected != null;

  final bool enterAnimated;
  final bool isSelected;
  final bool _selectable;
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

  // final WidgetStateProperty<Color?>? backgroundColor;
  // final WidgetStateProperty<BorderSide?>? borderSide;

  BorderSide getBorderSide(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    final hoverColor = isSelected
        ? colorScheme.primary.opacity80
        : colorScheme.primary.opacity60;
    final width = isSelected ? 1.125 : 1.0;
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed)) {
      return BorderSide(
        color: hoverColor,
        width: width,
        strokeAlign: BorderSide.strokeAlignInside,
      );
    }
    if (!isSelected && WallpaperScope.translucencyOf(context) != null) {
      return WallpaperScope.borderSideOf(colorScheme);
    }
    final isLight = colorScheme.brightness == Brightness.light;
    if (elevated && !isSelected && !subtle && _allowsShadows(isLight)) {
      return BorderSide.none;
    }
    final alpha = isSelected
        ? 1.0
        : (subtle
              ? (isLight ? 0.35 : 0.15)
              : (elevated ? (isLight ? 0.65 : 0.35) : (isLight ? 0.8 : 0.4)));
    return BorderSide(
      color: isSelected
          ? colorScheme.primary
          : colorScheme.outlineVariant.withValues(alpha: alpha),
      width: width,
      strokeAlign: BorderSide.strokeAlignInside,
    );
  }

  bool _allowsShadows(bool isLight) => isLight || !system.isDesktop;

  Color getBackgroundColor(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    final base = isSelected
        ? Color.alphaBlend(
            colorScheme.primary.withValues(
              alpha: colorScheme.brightness == Brightness.light ? 0.125 : 0.16,
            ),
            colorScheme.cardColor,
          )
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
    final hasShadows =
        (elevated || subtle) &&
        _allowsShadows(isLight) &&
        WallpaperScope.translucencyOf(context) == null;
    Widget buildCard(BuildContext context, Set<WidgetState> states) {
      final colorScheme = context.colorScheme;
      final cardShape = shape.copyWith(side: getBorderSide(context, states));
      Widget content = IconTheme.merge(
        data: IconThemeData(color: colorScheme.primary, size: 20),
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1.0,
          heightFactor: 1.0,
          child: childWidget,
        ),
      );
      if (isInteractive) {
        content = ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64, minHeight: 40),
          child: content,
        );
      } else if (_selectable) {
        content = Semantics(selected: isSelected, child: content);
      }
      Widget card = Material(
        type: MaterialType.card,
        color: getBackgroundColor(context, states),
        shape: cardShape,
        clipBehavior: clipBehavior,
        animationDuration: Duration.zero,
        textStyle: context.textTheme.labelLarge?.copyWith(
          color: isInteractive
              ? colorScheme.primary
              : colorScheme.onSurface.withValues(alpha: 0.38),
        ),
        child: content,
      );
      if (hasShadows) {
        final shadows = subtle
            ? (isLight ? _lightSubtleShadows : _darkSubtleShadows)
            : (isLight ? _lightShadows : _darkShadows);
        card = system.isDesktop
            ? CustomPaint(
                painter: _SoftShadowPainter(
                  shadows: shadows,
                  radius: actualRadius,
                ),
                child: card,
              )
            : DecoratedBox(
                decoration: ShapeDecoration(shape: shape, shadows: shadows),
                child: card,
              );
      }
      return card;
    }

    final card = isInteractive
        ? TvLongPress(
            onLongPress: onLongPress,
            child: _InteractiveCard(
              onPressed: onPressed,
              onLongPress: onLongPress,
              selected: _selectable ? isSelected : null,
              builder: buildCard,
            ),
          )
        : buildCard(context, const <WidgetState>{});

    return switch (enterAnimated) {
      true => FadeScaleEnterBox(child: card),
      false => card,
    };
  }
}

class _InteractiveCard extends StatefulWidget {
  const _InteractiveCard({
    required this.builder,
    required this.onPressed,
    required this.onLongPress,
    required this.selected,
  });

  final Widget Function(BuildContext context, Set<WidgetState> states) builder;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final bool? selected;

  @override
  State<_InteractiveCard> createState() => _InteractiveCardState();
}

class _InteractiveCardState extends State<_InteractiveCard>
    with SingleTickerProviderStateMixin {
  static final _scaleTween = Tween<double>(begin: 1.0, end: 0.98);

  final _states = <WidgetState>{};
  AnimationController? _scaleController;
  CurvedAnimation? _curvedScale;
  Animation<double>? _scaleAnimation;

  void _updateState(WidgetState state, bool active) {
    final changed = active ? _states.add(state) : _states.remove(state);
    if (!changed || !mounted) return;
    setState(() {});
  }

  void _setPressed(bool pressed) {
    final changed = pressed
        ? _states.add(WidgetState.pressed)
        : _states.remove(WidgetState.pressed);
    if (!changed || !mounted) return;
    if (pressed) {
      final controller = _scaleController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 100),
        reverseDuration: const Duration(milliseconds: 260),
      );
      final curved = _curvedScale ??= CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeOutBack.flipped,
      );
      _scaleAnimation ??= _scaleTween.animate(curved);
      controller.forward();
    } else {
      _scaleController?.reverse();
    }
    setState(() {});
  }

  void _handleActivate(Intent _) {
    widget.onPressed?.call();
  }

  @override
  void dispose() {
    _curvedScale?.dispose();
    _scaleController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation ?? kAlwaysCompleteAnimation,
      child: Semantics(
        container: true,
        button: true,
        enabled: true,
        selected: widget.selected,
        onTap: widget.onPressed,
        onLongPress: widget.onLongPress,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (value) =>
              _updateState(WidgetState.hovered, value),
          onShowFocusHighlight: (value) =>
              _updateState(WidgetState.focused, value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: _handleActivate,
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: _handleActivate,
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.onPressed,
            onLongPress: widget.onLongPress,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: widget.builder(context, _states),
          ),
        ),
      ),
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
