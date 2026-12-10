import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'wallpaper.dart';

const actionGroupHeight = 40.0;
const actionIconSize = 22.0;
const _edgeSpacing = 16.0;
const _touchHeight = kMinInteractiveDimension;
const _innerRadius = Radius.circular(10);
const _outerRadius = Radius.circular(actionGroupHeight / 2);

class ActionGroup extends ConsumerWidget {
  final ActionStyle style;
  final List<Widget> children;

  const ActionGroup({super.key, required this.style, required this.children});

  static OutlinedBorder? shapeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ActionGroupScope>()?.shape;

  OutlinedBorder _shapeFor({required bool isFirst, required bool isLast}) =>
      RoundedSuperellipseBorder(
        borderRadius: style == ActionStyle.group
            ? BorderRadiusDirectional.horizontal(
                start: isFirst ? _outerRadius : _innerRadius,
                end: isLast ? _outerRadius : _innerRadius,
              )
            : const BorderRadius.all(_outerRadius),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final opacity = WallpaperScope.opacityOf(context);
    final isMobileView = ref.watch(isMobileViewProvider);
    final (color, side) = switch (opacity) {
      final opacity? => (
        colorScheme.cardColor.withValues(alpha: opacity),
        WallpaperScope.borderSideOf(colorScheme),
      ),
      null when isMobileView => (colorScheme.cardColor, BorderSide.none),
      null => (colorScheme.surfaceContainer, BorderSide.none),
    };
    final baseStyle = IconButtonTheme.of(context).style;
    final extent = style == ActionStyle.circle || children.length <= 1
        ? actionGroupHeight
        : actionGroupHeight + 4;
    final sigma = WallpaperScope.barBlurSigmaOf(context);
    final textDirection = Directionality.of(context);
    final isCapsule = style == ActionStyle.capsule;
    final slots = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      final isFirst = index == 0;
      final isLast = index == children.length - 1;
      final slot = _buildSlot(
        children[index],
        _shapeFor(isFirst: isFirst, isLast: isLast),
        extent,
        baseStyle,
      );
      // capsule 由整条连续胶囊统一裁剪（见下），不逐按钮裁；circle/group 逐按钮裁。
      if (sigma <= 0 || isCapsule) {
        slots.add(slot);
      } else {
        slots.add(
          _wrapSlot(
            slot,
            isFirst: isFirst,
            isLast: isLast,
            sigma: sigma,
            textDirection: textDirection,
          ),
        );
      }
    }
    final layout = _ActionGroupLayout(
      style: style,
      color: color,
      side: side,
      textDirection: textDirection,
      children: slots,
    );
    if (sigma <= 0 || !isCapsule) return layout;
    // capsule：父层画的是「高 actionGroupHeight、垂直居中(top=差/2)、连续」的半透胶囊。
    // 这里把模糊裁剪到该胶囊矩形（宽=布局宽、高=actionGroupHeight、垂直居中、圆角=高/2），
    // 连续模糊无段间竖缝，且胶囊上下/两端不再有模糊溢出带。
    return ClipPath(
      clipper: const _CapsuleBlurClipper(),
      child: BackdropFilter.grouped(
        filter: ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: ui.TileMode.mirror,
        ),
        child: layout,
      ),
    );
  }

  // circle/group 逐按钮按「自身圆角」clip + grouped。group 用与 `_shapeFor` 一致的
  // 方向性半径（首：起20/止10；中：10/10；尾：起10/止20），避免首/尾内侧角多裁出未模糊 clear 弧。
  Widget _wrapSlot(
    Widget slot, {
    required bool isFirst,
    required bool isLast,
    required double sigma,
    required TextDirection textDirection,
  }) {
    if (sigma <= 0) return slot;
    final BorderRadius borderRadius;
    switch (style) {
      case ActionStyle.group:
        borderRadius = BorderRadiusDirectional.horizontal(
          start: isFirst ? _outerRadius : _innerRadius,
          end: isLast ? _outerRadius : _innerRadius,
        ).resolve(textDirection);
      case _:
        borderRadius = BorderRadius.circular(actionGroupHeight / 2);
    }
    return ClipRSuperellipse(
      borderRadius: borderRadius,
      child: BackdropFilter.grouped(
        filter: ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: ui.TileMode.mirror,
        ),
        child: slot,
      ),
    );
  }

  Widget _buildSlot(
    Widget child,
    OutlinedBorder shape,
    double extent,
    ButtonStyle? baseStyle,
  ) => _ActionGroupScope(
    shape: shape,
    child: IconButtonTheme(
      data: IconButtonThemeData(
        style: ButtonStyle(
          iconSize: const WidgetStatePropertyAll(actionIconSize),
          visualDensity: VisualDensity.standard,
          minimumSize: WidgetStatePropertyAll(Size(extent, actionGroupHeight)),
          shape: WidgetStatePropertyAll(shape),
        ).merge(baseStyle),
      ),
      child: child,
    ),
  );
}

/// 把 capsule 的模糊裁剪到「高 actionGroupHeight、垂直居中的连续胶囊」矩形，
/// 与实际绘制的背景胶囊严格对齐（半径 = 高/2，端部为半圆，与 RSuperellipse 胶囊一致），
/// 消除胶囊上下/两端约 4px 的模糊溢出带。
class _CapsuleBlurClipper extends CustomClipper<Path> {
  const _CapsuleBlurClipper();

  @override
  Path getClip(Size size) {
    final top = (size.height - actionGroupHeight) / 2;
    final rect = Rect.fromLTWH(0, top, size.width, actionGroupHeight);
    return Path()..addRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(actionGroupHeight / 2)),
    );
  }

  @override
  bool shouldReclip(_CapsuleBlurClipper oldClipper) => false;
}

class _ActionGroupScope extends InheritedWidget {
  final OutlinedBorder shape;

  const _ActionGroupScope({required this.shape, required super.child});

  @override
  bool updateShouldNotify(_ActionGroupScope oldWidget) =>
      shape != oldWidget.shape;
}

class _ActionGroupLayout extends MultiChildRenderObjectWidget {
  final ActionStyle style;
  final Color color;
  final BorderSide side;
  final TextDirection textDirection;

  const _ActionGroupLayout({
    required this.style,
    required this.color,
    required this.side,
    required this.textDirection,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderActionGroup(
    style: style,
    color: color,
    side: side,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderActionGroup renderObject,
  ) {
    renderObject
      ..style = style
      ..color = color
      ..side = side
      ..textDirection = textDirection;
  }
}

class _ActionGroupParentData extends ContainerBoxParentData<RenderBox> {
  RSuperellipse? shape;
}

class _RenderActionGroup extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ActionGroupParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ActionGroupParentData> {
  _RenderActionGroup({
    required this._style,
    required this._color,
    required this._side,
    required this._textDirection,
  });

  ActionStyle _style;
  set style(ActionStyle value) {
    if (value == _style) return;
    _style = value;
    markNeedsLayout();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  BorderSide _side;
  set side(BorderSide value) {
    if (value == _side) return;
    _side = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  final _clipLayers = <LayerHandle<ClipRSuperellipseLayer>>[];

  double get _extent =>
      _style == ActionStyle.circle ? actionGroupHeight : actionGroupHeight + 4;

  double get _gap => switch (_style) {
    ActionStyle.circle => 8,
    ActionStyle.group => 3,
    _ => 0,
  };

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ActionGroupParentData) {
      child.parentData = _ActionGroupParentData();
    }
  }

  List<RenderBox> get _children {
    final children = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      children.add(child);
      child = childAfter(child);
    }
    return children;
  }

  double _widthOf(Size size, double extent) => size.width == 0
      ? 0
      : size.width <= 48
      ? extent
      : size.width;

  double _extentOf(Iterable<Size> sizes) =>
      sizes.where((size) => size.width > 0).length == 1
      ? actionGroupHeight
      : _extent;

  Size _sizeOf(BoxConstraints constraints, List<Size> sizes) {
    final extent = _extentOf(sizes);
    final widths = [
      for (final size in sizes)
        if (_widthOf(size, extent) case final width when width > 0) width,
    ];
    final width = widths.isEmpty
        ? 0.0
        : widths.reduce((a, b) => a + b) + _gap * (widths.length - 1);
    return constraints.constrain(
      Size(width, widths.isEmpty ? 0 : _touchHeight),
    );
  }

  static const _childConstraints = BoxConstraints(maxHeight: _touchHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeOf(constraints, [
    for (final child in _children) child.getDryLayout(_childConstraints),
  ]);

  @override
  void performLayout() {
    final children = _children;
    for (final child in children) {
      child.layout(_childConstraints, parentUsesSize: true);
      (child.parentData! as _ActionGroupParentData).shape = null;
    }
    final sizes = [for (final child in children) child.size];
    size = _sizeOf(constraints, sizes);
    final extent = _extentOf(sizes);
    final visible = [
      for (final child in children)
        if (_widthOf(child.size, extent) > 0) child,
    ];
    final ordered = _textDirection == TextDirection.rtl
        ? visible.reversed
        : visible;
    var x = 0.0;
    const top = (_touchHeight - actionGroupHeight) / 2;
    for (final (index, child) in ordered.indexed) {
      final width = _widthOf(child.size, extent);
      final segment = Rect.fromLTWH(x, top, width, actionGroupHeight);
      (child.parentData! as _ActionGroupParentData)
        ..shape = _shapeOf(segment, index == 0, index == visible.length - 1)
        ..offset = Offset(
          segment.left + (width - child.size.width) / 2,
          (_touchHeight - child.size.height) / 2,
        );
      x += width + _gap;
    }
  }

  RSuperellipse _shapeOf(Rect segment, bool isFirst, bool isLast) {
    if (_style != ActionStyle.group) {
      return RSuperellipse.fromRectAndRadius(segment, _outerRadius);
    }
    final left = isFirst ? _outerRadius : _innerRadius;
    final right = isLast ? _outerRadius : _innerRadius;
    return RSuperellipse.fromRectAndCorners(
      segment,
      topLeft: left,
      bottomLeft: left,
      topRight: right,
      bottomRight: right,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final slots = [
      for (final child in _children)
        if ((child.parentData! as _ActionGroupParentData).shape
            case final shape?)
          (child, shape),
    ];
    final shapes = [for (final (_, shape) in slots) shape]
      ..sort((a, b) => a.left.compareTo(b.left));
    if (shapes.isNotEmpty) {
      final backgrounds = _style == ActionStyle.capsule
          ? [
              RSuperellipse.fromRectAndRadius(
                Rect.fromLTRB(
                  shapes.first.left,
                  shapes.first.top,
                  shapes.last.right,
                  shapes.first.bottom,
                ),
                _outerRadius,
              ),
            ]
          : shapes;
      final canvas = context.canvas;
      final fill = Paint()..color = _color;
      final stroke = _side == BorderSide.none
          ? null
          : (_side.toPaint()..strokeWidth = math.max(_side.width, 0.5));
      for (final shape in backgrounds.map((shape) => shape.shift(offset))) {
        canvas.drawRSuperellipse(shape, fill);
        if (stroke != null) {
          canvas.drawRSuperellipse(shape.deflate(_side.width / 2), stroke);
        }
      }
    }
    while (_clipLayers.length < slots.length) {
      _clipLayers.add(LayerHandle());
    }
    for (final (index, (child, shape)) in slots.indexed) {
      final childOffset = (child.parentData! as BoxParentData).offset;
      _clipLayers[index].layer = context.pushClipRSuperellipse(
        needsCompositing,
        offset,
        shape.outerRect,
        shape,
        (context, offset) => context.paintChild(child, offset + childOffset),
        oldLayer: _clipLayers[index].layer,
      );
    }
    for (final handle in _clipLayers.skip(slots.length)) {
      handle.layer = null;
    }
  }

  @override
  void dispose() {
    for (final handle in _clipLayers) {
      handle.layer = null;
    }
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

List<Widget> groupActions(List<Widget> actions, ActionStyle style) {
  final items = <Widget>[];
  var run = <Widget>[];
  void flush() {
    if (run.isEmpty) return;
    items.add(ActionGroup(style: style, children: run));
    run = [];
  }

  for (final action in actions) {
    if (action is SizedBox && action.child == null) {
      flush();
      items.add(action);
      continue;
    }
    run.add(action);
  }
  flush();
  return [
    for (final (index, item) in items.indexed) ...[
      if (index > 0 && item is! SizedBox && items[index - 1] is! SizedBox)
        const SizedBox(width: 8),
      item,
    ],
    const SizedBox(width: _edgeSpacing),
  ];
}

Widget circleAction(Widget action) => Padding(
  padding: const EdgeInsetsDirectional.only(start: _edgeSpacing),
  child: Center(
    child: ActionGroup(style: ActionStyle.circle, children: [action]),
  ),
);
