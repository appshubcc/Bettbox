import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class TvTraversalScope extends StatelessWidget {
  static final _policy = TvTraversalPolicy();

  final Widget child;

  const TvTraversalScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!globalState.isAndroidTV) return child;
    return FocusTraversalGroup(policy: _policy, child: child);
  }
}

class TvTraversalPolicy extends ReadingOrderTraversalPolicy {
  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    final inner = _innerNode(currentNode, direction);
    if (inner != null) {
      requestFocusCallback(inner);
      return true;
    }
    return super.inDirection(currentNode, direction) ||
        _scroll(currentNode, direction);
  }

  FocusNode? _innerNode(FocusNode node, TraversalDirection direction) {
    if (node is FocusScopeNode) return null;
    final sign = switch (direction) {
      TraversalDirection.left => -1,
      TraversalDirection.right => 1,
      _ => 0,
    };
    if (sign == 0) return null;
    final center = node.rect.center.dx;
    FocusNode? nearest;
    var nearestDistance = double.infinity;
    for (final item in node.traversalDescendants) {
      final distance = (item.rect.center.dx - center) * sign;
      if (distance <= 0 || distance >= nearestDistance) continue;
      nearest = item;
      nearestDistance = distance;
    }
    return nearest;
  }

  bool _scroll(FocusNode node, TraversalDirection direction) {
    final sign = switch (direction) {
      TraversalDirection.up => -1,
      TraversalDirection.down => 1,
      _ => 0,
    };
    final context = node.context;
    if (sign == 0 || context == null) return false;
    final position =
        Scrollable.maybeOf(context, axis: Axis.vertical)?.position ??
        (ModalRoute.of(context)?.isFirst ?? true
            ? null
            : _findPosition(node.nearestScope?.context));
    if (position == null || !position.hasContentDimensions) return false;
    final target = (position.pixels + position.viewportDimension * 0.4 * sign)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (target == position.pixels) return false;
    unawaited(
      position.moveTo(
        target,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      ),
    );
    return true;
  }

  ScrollPosition? _findPosition(BuildContext? context) {
    ScrollPosition? result;
    void visit(Element element) {
      if (result != null) return;
      if (element.widget case Offstage(offstage: true)) return;
      if (element case StatefulElement(state: final ScrollableState state)) {
        final position = state.position;
        if (position.axis == Axis.vertical &&
            position.hasContentDimensions &&
            position.maxScrollExtent > position.minScrollExtent) {
          result = position;
          return;
        }
      }
      element.visitChildElements(visit);
    }

    context?.visitChildElements(visit);
    return result;
  }
}

class TvLongPress extends StatefulWidget {
  final VoidCallback? onLongPress;
  final Widget child;

  const TvLongPress({
    super.key,
    required this.onLongPress,
    required this.child,
  });

  @override
  State<TvLongPress> createState() => _TvLongPressState();
}

class _TvLongPressState extends State<TvLongPress> {
  static final _activateKeys = {
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
  };

  bool _pressed = false;
  bool _held = false;

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_activateKeys.contains(event.logicalKey) ||
        !node.children.any((child) => child.hasPrimaryFocus)) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _pressed = true;
      _held = false;
      return KeyEventResult.handled;
    }
    if (!_pressed) return KeyEventResult.ignored;
    if (event is KeyRepeatEvent) {
      _held = true;
      return KeyEventResult.handled;
    }
    _pressed = false;
    if (_held) {
      widget.onLongPress?.call();
    } else if (FocusManager.instance.primaryFocus?.context case final target?) {
      Actions.maybeInvoke(target, const ActivateIntent());
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (!globalState.isAndroidTV || widget.onLongPress == null) {
      return widget.child;
    }
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (_) => _pressed = false,
      onKeyEvent: _handleKeyEvent,
      child: widget.child,
    );
  }
}

class TvFocusable extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const TvFocusable({super.key, required this.onTap, required this.child});

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    if (!globalState.isAndroidTV) return widget.child;
    return FocusableActionDetector(
      onFocusChange: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onTap(),
        ),
      },
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(8),
            side: _focused
                ? BorderSide(color: context.colorScheme.primary, width: 2)
                : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: widget.child,
        ),
      ),
    );
  }
}

class TvReorderButtons extends StatelessWidget {
  final int index;
  final int count;
  final double size;
  final void Function(int from, int to) onMove;

  const TvReorderButtons({
    super.key,
    required this.index,
    required this.count,
    this.size = 40,
    required this.onMove,
  });

  void _move(BuildContext context, int target) {
    if (target < 0 || target >= count) return;
    onMove(index, target);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 120),
        ),
      );
    });
  }

  Widget _buildButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required int target,
  }) {
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        onPressed: () => _move(context, target),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        iconSize: 20,
        style: const ButtonStyle(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: AppIcon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = WidgetsLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildButton(
          context,
          icon: Icons.arrow_upward,
          tooltip: localizations.reorderItemUp,
          target: index - 1,
        ),
        _buildButton(
          context,
          icon: Icons.arrow_downward,
          tooltip: localizations.reorderItemDown,
          target: index + 1,
        ),
      ],
    );
  }
}
