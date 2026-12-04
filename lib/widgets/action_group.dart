import 'dart:math' as math;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'wallpaper.dart';

const actionGroupHeight = 40.0;
const actionIconSize = 22.0;
const _touchHeight = kMinInteractiveDimension;

class ActionGroup extends ConsumerWidget {
  final ActionStyle style;
  final List<Widget> children;

  const ActionGroup({super.key, required this.style, required this.children});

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
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(iconSize: actionIconSize)
            .merge(IconButtonTheme.of(context).style),
      ),
      child: _ActionGroupLayout(
        style: style,
        color: color,
        side: side,
        textDirection: Directionality.of(context),
        children: children,
      ),
    );
  }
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
  Rect? segment;
}

class _RenderActionGroup extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ActionGroupParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ActionGroupParentData> {
  static const _innerRadius = Radius.circular(10);
  static const _outerRadius = Radius.circular(actionGroupHeight / 2);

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
      : size.width + 16;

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
      (child.parentData! as _ActionGroupParentData).segment = null;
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
    for (final child in ordered) {
      final width = _widthOf(child.size, extent);
      final segment = Rect.fromLTWH(x, top, width, actionGroupHeight);
      (child.parentData! as _ActionGroupParentData)
        ..segment = segment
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
    final segments = [
      for (final child in _children)
        ?(child.parentData! as _ActionGroupParentData).segment,
    ]..sort((a, b) => a.left.compareTo(b.left));
    if (segments.isNotEmpty) {
      final shapes = _style == ActionStyle.capsule
          ? [
              RSuperellipse.fromRectAndRadius(
                Rect.fromLTRB(
                  segments.first.left,
                  segments.first.top,
                  segments.last.right,
                  segments.first.bottom,
                ).shift(offset),
                _outerRadius,
              ),
            ]
          : [
              for (final (index, segment) in segments.indexed)
                _shapeOf(
                  segment.shift(offset),
                  index == 0,
                  index == segments.length - 1,
                ),
            ];
      final canvas = context.canvas;
      final fill = Paint()..color = _color;
      final stroke = _side == BorderSide.none
          ? null
          : (_side.toPaint()..strokeWidth = math.max(_side.width, 0.5));
      for (final shape in shapes) {
        canvas.drawRSuperellipse(shape, fill);
        if (stroke != null) {
          canvas.drawRSuperellipse(shape.deflate(_side.width / 2), stroke);
        }
      }
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

class UngroupedAction extends StatelessWidget {
  final Widget child;

  const UngroupedAction({super.key, required this.child});

  @override
  Widget build(BuildContext context) => child;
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
    if (action is UngroupedAction ||
        (action is SizedBox && action.child == null)) {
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
    const SizedBox(width: 8),
  ];
}

Widget circleAction(Widget action) => Center(
  child: ActionGroup(style: ActionStyle.circle, children: [action]),
);
