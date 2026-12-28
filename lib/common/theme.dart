import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';

const _defaultFabShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(20)),
);

const _defaultFabTheme = FloatingActionButtonThemeData(
  shape: _defaultFabShape,
  elevation: 0,
  focusElevation: 0,
  hoverElevation: 3,
  highlightElevation: 3,
  disabledElevation: 0,
);

BorderSide _tvFocusBorderSide(ColorScheme colorScheme) =>
    BorderSide(color: colorScheme.primary, width: 2);

IconButtonThemeData? tvIconButtonTheme(ColorScheme colorScheme) {
  if (!globalState.isAndroidTV) return null;
  return IconButtonThemeData(
    style: ButtonStyle(
      side: WidgetStateProperty<BorderSide?>.fromMap({
        WidgetState.focused: _tvFocusBorderSide(colorScheme),
      }),
    ),
  );
}

WidgetStateBorderSide? tvTextButtonSide(ColorScheme colorScheme) {
  if (!globalState.isAndroidTV) return null;
  return WidgetStateBorderSide.fromMap({
    WidgetState.focused: _tvFocusBorderSide(colorScheme),
  });
}

OutlinedBorder tvFabShape(OutlinedBorder shape, ColorScheme colorScheme) {
  if (!globalState.isAndroidTV) return shape;
  return _TvFocusOutlinedBorder(shape, _tvFocusBorderSide(colorScheme));
}

FloatingActionButtonThemeData tvFloatingActionButtonTheme(
  ColorScheme colorScheme,
) {
  final shape = _defaultFabShape.copyWith(
    side: BorderSide(
      color: colorScheme.primary.withValues(alpha: 0.125),
      width: 1.125,
    ),
  );
  final theme = _defaultFabTheme.copyWith(
    backgroundColor: colorScheme.cardColor,
    foregroundColor: colorScheme.primary,
    hoverColor: colorScheme.primary.withValues(
      alpha: colorScheme.brightness == Brightness.light ? 0.05 : 0.10,
    ),
    focusColor: colorScheme.primary.withValues(alpha: 0.08),
    splashColor: colorScheme.cardColor,
    shape: shape,
  );
  if (!globalState.isAndroidTV) return theme;
  return theme.copyWith(shape: tvFabShape(shape, colorScheme));
}

class _TvFocusOutlinedBorder extends OutlinedBorder
    implements WidgetStateOutlinedBorder {
  final OutlinedBorder base;
  final BorderSide focusSide;

  _TvFocusOutlinedBorder(this.base, this.focusSide) : super(side: base.side);

  @override
  OutlinedBorder resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.focused)) {
      return base.copyWith(side: focusSide);
    }
    return base;
  }

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      _TvFocusOutlinedBorder(base.copyWith(side: side), focusSide);

  @override
  ShapeBorder scale(double t) {
    final scaled = base.scale(t);
    return _TvFocusOutlinedBorder(
      scaled is OutlinedBorder ? scaled : base,
      focusSide.scale(t),
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is _TvFocusOutlinedBorder) {
      return _TvFocusOutlinedBorder(
        OutlinedBorder.lerp(a.base, base, t) ?? base,
        BorderSide.lerp(a.focusSide, focusSide, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is _TvFocusOutlinedBorder) {
      return _TvFocusOutlinedBorder(
        OutlinedBorder.lerp(base, b.base, t) ?? b.base,
        BorderSide.lerp(focusSide, b.focusSide, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      base.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      base.getOuterPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => base.preferPaintInterior;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => base.paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      base.paint(canvas, rect, textDirection: textDirection);

  @override
  bool operator ==(Object other) {
    return other is _TvFocusOutlinedBorder &&
        other.base == base &&
        other.focusSide == focusSide;
  }

  @override
  int get hashCode => Object.hash(base, focusSide);
}

class CommonTheme {
  final BuildContext context;
  final Map<String, Color> _colorMap;
  final double textScaleFactor;

  CommonTheme.of(this.context, this.textScaleFactor) : _colorMap = {};

  Color get darkenSecondaryContainer {
    return _colorMap.updateCacheValue(
      'darkenSecondaryContainer',
      () => context.colorScheme.secondaryContainer.blendDarken(
        context,
        factor: 0.1,
      ),
    );
  }

  Color get darkenSecondaryContainerLighter {
    return _colorMap.updateCacheValue(
      'darkenSecondaryContainerLighter',
      () => context.colorScheme.secondaryContainer
          .blendDarken(context, factor: 0.1)
          .opacity60,
    );
  }

  Color get darken2SecondaryContainer {
    return _colorMap.updateCacheValue(
      'darken2SecondaryContainer',
      () => context.colorScheme.secondaryContainer.blendDarken(
        context,
        factor: 0.2,
      ),
    );
  }

  Color get darken3PrimaryContainer {
    return _colorMap.updateCacheValue(
      'darken3PrimaryContainer',
      () => context.colorScheme.primaryContainer.blendDarken(
        context,
        factor: 0.3,
      ),
    );
  }
}
