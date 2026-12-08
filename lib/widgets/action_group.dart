import 'dart:math' as math;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:flutter/foundation.dart';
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

class ActionGroup extends ConsumerStatefulWidget {
  final ActionStyle style;
  final List<Widget> children;

  const ActionGroup({super.key, required this.style, required this.children});

  static OutlinedBorder? shapeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ActionGroupScope>()?.shape;

  @override
  ConsumerState<ActionGroup> createState() => _ActionGroupState();
}

class _ActionGroupState extends ConsumerState<ActionGroup> {
  late List<bool> _visible;

  @override
  void initState() {
    super.initState();
    _visible = _initialVisible(widget.children);
  }

  @override
  void didUpdateWidget(covariant ActionGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.length != _visible.length) {
      _visible = _initialVisible(widget.children);
    }
  }

  static List<bool> _initialVisible(List<Widget> children) => [
    for (final child in children)
      !(child is SizedBox && child.width == 0 && child.child == null),
  ];

  void _handleVisibilityChanged(List<bool> visible) {
    if (!mounted ||
        visible.length != widget.children.length ||
        listEquals(_visible, visible)) {
      return;
    }
    setState(() {
      _visible = visible;
    });
  }

  OutlinedBorder _shapeFor({required bool isFirst, required bool isLast}) {
    final borderRadius = widget.style == ActionStyle.group
        ? BorderRadiusDirectional.horizontal(
            start: isFirst ? _outerRadius : _innerRadius,
            end: isLast ? _outerRadius : _innerRadius,
          )
        : const BorderRadius.all(_outerRadius);
    return RoundedSuperellipseBorder(borderRadius: borderRadius);
  }

  @override
  Widget build(BuildContext context) {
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
    final baseIconButtonStyle = IconButtonTheme.of(context).style;
    final visibleCount = _visible.where((visible) => visible).length;
    final firstVisible = _visible.indexOf(true);
    final lastVisible = _visible.lastIndexOf(true);
    final extent = widget.style == ActionStyle.circle || visibleCount <= 1
        ? actionGroupHeight
        : actionGroupHeight + 4;

    return _ActionGroupLayout(
      style: widget.style,
      color: color,
      side: side,
      textDirection: Directionality.of(context),
      onVisibilityChanged: _handleVisibilityChanged,
      children: [
        for (final (index, child) in widget.children.indexed)
          _buildSlot(
            child: child,
            shape: _shapeFor(
              isFirst: index == firstVisible,
              isLast: index == lastVisible,
            ),
            extent: extent,
            baseIconButtonStyle: baseIconButtonStyle,
          ),
      ],
    );
  }

  Widget _buildSlot({
    required Widget child,
    required OutlinedBorder shape,
    required double extent,
    required ButtonStyle? baseIconButtonStyle,
  }) {
    return _ActionGroupScope(
      shape: shape,
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: ButtonStyle(
            iconSize: const WidgetStatePropertyAll(actionIconSize),
            visualDensity: VisualDensity.standard,
            minimumSize: WidgetStatePropertyAll(
              Size(extent, actionGroupHeight),
            ),
            shape: WidgetStatePropertyAll(shape),
          ).merge(baseIconButtonStyle),
        ),
        child: child,
      ),
    );
  }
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
  final ValueChanged<List<bool>> onVisibilityChanged;

  const _ActionGroupLayout({
    required this.style,
    required this.color,
    required this.side,
    required this.textDirection,
    required this.onVisibilityChanged,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderActionGroup(
    style: style,
    color: color,
    side: side,
    textDirection: textDirection,
    onVisibilityChanged: onVisibilityChanged,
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
      ..textDirection = textDirection
      ..onVisibilityChanged = onVisibilityChanged;
  }
}

class _ActionGroupParentData extends ContainerBoxParentData<RenderBox> {
  Rect? segment;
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
    required this._onVisibilityChanged,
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

  ValueChanged<List<bool>> _onVisibilityChanged;
  set onVisibilityChanged(ValueChanged<List<bool>> value) {
    _onVisibilityChanged = value;
  }

  List<bool>? _reportedVisible;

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
      (child.parentData! as _ActionGroupParentData).segment = null;
    }
    final nextVisible = [for (final child in children) child.size.width > 0];
    if (!listEquals(_reportedVisible, nextVisible)) {
      _reportedVisible = nextVisible;
      final callback = _onVisibilityChanged;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        callback(nextVisible);
      });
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
