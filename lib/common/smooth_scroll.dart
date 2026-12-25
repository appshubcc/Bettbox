import 'dart:math' as math;

import 'package:bett_box/common/system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class BettboxWidgetsFlutterBinding extends WidgetsFlutterBinding {
  static BettboxWidgetsFlutterBinding? _instance;

  static WidgetsBinding ensureInitialized() {
    final instance = _instance;
    if (instance != null) return instance;
    try {
      return WidgetsBinding.instance;
    } catch (_) {
      final binding = BettboxWidgetsFlutterBinding();
      _instance = binding;
      return binding;
    }
  }

  @override
  void dispatchEvent(PointerEvent event, HitTestResult? hitTestResult) {
    if (event is PointerScrollEvent &&
        DesktopSmoothScroll.shouldIntercept(event)) {
      DesktopSmoothScroll.beginDispatch(hitTestResult);
      try {
        super.dispatchEvent(event, hitTestResult);
      } finally {
        DesktopSmoothScroll.endDispatch();
      }
      return;
    }
    super.dispatchEvent(event, hitTestResult);
  }
}

class DesktopSmoothScroll {
  DesktopSmoothScroll._();

  static const double _stiffness = 20.0;
  static const double _stopDistance = 0.5;
  static const double _minStep = 0.75;
  static const double _initialDt = 0.008;
  static const double _minDt = 0.001;
  static const double _maxDt = 0.05;
  static const double _preciseDeltaThreshold = 12.0;
  static const double _preciseContinueDelta = 24.0;
  static const Duration _preciseGapThreshold = Duration(milliseconds: 28);
  static const Duration _preciseContinueGap = Duration(milliseconds: 35);
  static const Duration _preciseResetGap = Duration(milliseconds: 120);

  static final Expando<SmoothWheelScrollActivity> _activeActivities =
      Expando<SmoothWheelScrollActivity>('smoothWheelScrollActivity');

  static final Set<ScrollPosition> _targets = {};

  static bool? debugForceDesktop;
  static bool? _nativePreciseScroll;
  static bool _intercepting = false;
  static bool _isWheelStream = false;
  static Duration _lastWheelTimestamp = Duration.zero;
  static int _preciseStreak = 0;

  static bool get isEnabled => debugForceDesktop ?? system.isDesktop;

  static bool get isIntercepting => _intercepting;

  static void setNativePreciseScroll(bool precise) {
    _nativePreciseScroll = precise;
  }

  static void resetState() {
    _nativePreciseScroll = null;
    endDispatch();
    _isWheelStream = false;
    _lastWheelTimestamp = Duration.zero;
    _preciseStreak = 0;
  }

  static bool shouldIntercept(PointerScrollEvent event) {
    if (!isEnabled) return false;
    if (event.kind != PointerDeviceKind.mouse) return false;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed || keyboard.isMetaPressed) return false;
    if (_nativePreciseScroll == true) return false;

    final absDelta = math.max(
      event.scrollDelta.dx.abs(),
      event.scrollDelta.dy.abs(),
    );
    if (absDelta == 0) return false;
    if (_nativePreciseScroll == false) return true;

    final timestamp = event.timeStamp;
    final gap =
        _lastWheelTimestamp > Duration.zero && timestamp >= _lastWheelTimestamp
        ? timestamp - _lastWheelTimestamp
        : _preciseResetGap;
    _lastWheelTimestamp = timestamp;

    if (gap >= _preciseResetGap) {
      _preciseStreak = 0;
      _isWheelStream = false;
    }

    if (!_isWheelStream &&
        absDelta < _preciseDeltaThreshold &&
        gap > Duration.zero &&
        gap < _preciseGapThreshold) {
      _preciseStreak++;
      return false;
    }

    if (_preciseStreak > 0 &&
        absDelta < _preciseContinueDelta &&
        gap < _preciseContinueGap) {
      return false;
    }

    _preciseStreak = 0;
    if (absDelta >= _preciseDeltaThreshold) _isWheelStream = true;
    return true;
  }

  static void beginDispatch(HitTestResult? result) {
    _intercepting = true;
    if (result == null) return;
    for (final entry in result.path) {
      if (entry.target case RenderMetaData(
        metaData: final DesktopSmoothScrollWrapper wrapper,
      )) {
        final position = wrapper._resolvePosition();
        if (position != null) _targets.add(position);
      }
    }
  }

  static void endDispatch() {
    _intercepting = false;
    _targets.clear();
  }

  static SmoothWheelScrollActivity? activeActivityOf(ScrollPosition position) {
    final activity = _activeActivities[position];
    if (activity == null || activity.isDisposed) {
      return null;
    }
    return activity;
  }

  static bool shiftIfActive(ScrollPosition position, double delta) {
    final activity = activeActivityOf(position);
    if (activity == null) return false;
    return activity.shiftBy(delta);
  }

  static double previewTarget(
    ScrollPositionWithSingleContext position,
    double delta,
  ) {
    final active = activeActivityOf(position);
    final base = active == null
        ? position.pixels
        : active.nextBaseForDelta(delta);
    return (base + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
  }

  static void handleScroll(
    ScrollPositionWithSingleContext position,
    double delta,
  ) {
    if (!position.hasPixels || !position.hasContentDimensions) return;
    if (delta == 0) return;

    final active = activeActivityOf(position);
    if (active != null) {
      active.addDelta(delta);
      return;
    }

    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < 0.01) return;

    final activity = SmoothWheelScrollActivity(
      position: position,
      initialTarget: target,
      initialDelta: delta,
      onDispose: (disposed) {
        if (identical(_activeActivities[disposed.position], disposed)) {
          _activeActivities[disposed.position] = null;
        }
      },
    );
    _activeActivities[position] = activity;
    position.beginActivity(activity);
    activity.dispatchInitialDirection();
  }
}

class SmoothWheelScrollActivity extends ScrollActivity {
  SmoothWheelScrollActivity({
    required ScrollPositionWithSingleContext position,
    required double initialTarget,
    required double initialDelta,
    required this.onDispose,
  }) : _targetPixels = initialTarget,
       _lastDirection = _directionForDelta(initialDelta),
       super(position) {
    _ticker = position.context.vsync.createTicker(_tick);
    _ticker.start();
  }

  final void Function(SmoothWheelScrollActivity) onDispose;
  late final Ticker _ticker;
  double _targetPixels;
  ScrollDirection _lastDirection;
  Duration? _lastElapsed;
  double _velocity = 0;
  bool _disposed = false;

  ScrollPositionWithSingleContext get position =>
      delegate as ScrollPositionWithSingleContext;

  bool get isDisposed => _disposed;

  double get targetPixels => _targetPixels;

  static ScrollDirection _directionForDelta(double delta) {
    if (delta == 0) return ScrollDirection.idle;
    return -delta > 0 ? ScrollDirection.forward : ScrollDirection.reverse;
  }

  void dispatchInitialDirection() {
    if (_disposed || !position.hasPixels) return;
    if (position.context.notificationContext == null) return;
    position.didUpdateScrollDirection(_lastDirection);
  }

  double nextBaseForDelta(double delta) {
    final current = position.pixels;
    final remaining = _targetPixels - current;
    if (remaining != 0 && remaining.sign != delta.sign) {
      return current;
    }
    return _targetPixels;
  }

  void addDelta(double delta) {
    if (_disposed || !position.hasPixels || !position.hasContentDimensions) {
      return;
    }
    final base = nextBaseForDelta(delta);
    _targetPixels = (base + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final direction = _directionForDelta(delta);
    if (direction != _lastDirection) {
      _lastDirection = direction;
      if (position.context.notificationContext != null) {
        position.didUpdateScrollDirection(direction);
      }
    }
    if ((_targetPixels - position.pixels).abs() <=
        DesktopSmoothScroll._stopDistance) {
      _finishAt(_targetPixels);
    }
  }

  bool shiftBy(double delta) {
    if (_disposed || !position.hasPixels) return false;
    position.correctBy(delta);
    _targetPixels += delta;
    return true;
  }

  @override
  void updateDelegate(ScrollActivityDelegate value) {
    super.updateDelegate(value);
    DesktopSmoothScroll._activeActivities[position] = this;
  }

  void finish() {
    if (_disposed || !position.hasPixels) return;
    _finishAt(_targetPixels);
  }

  void _tick(Duration elapsed) {
    if (_disposed || !position.hasPixels || !position.hasContentDimensions) {
      return;
    }

    final double dt;
    final prev = _lastElapsed;
    if (prev == null) {
      dt = DesktopSmoothScroll._initialDt;
    } else {
      dt = ((elapsed - prev).inMicroseconds / Duration.microsecondsPerSecond)
          .clamp(DesktopSmoothScroll._minDt, DesktopSmoothScroll._maxDt);
    }
    _lastElapsed = elapsed;

    _targetPixels = _targetPixels.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final current = position.pixels;
    final remaining = _targetPixels - current;
    if (remaining.abs() <= DesktopSmoothScroll._stopDistance) {
      _finishAt(_targetPixels);
      return;
    }

    final factor = 1.0 - math.exp(-DesktopSmoothScroll._stiffness * dt);
    var step = remaining * factor;
    if (step.abs() < DesktopSmoothScroll._minStep) {
      step =
          remaining.sign *
          math.min(remaining.abs(), DesktopSmoothScroll._minStep);
    }

    final next = (current + step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _velocity = (next - current) / dt;
    final overscroll = delegate.setPixels(next);
    if (_disposed) return;

    if (overscroll.abs() > 0.001 ||
        (_targetPixels - position.pixels).abs() <=
            DesktopSmoothScroll._stopDistance) {
      if (overscroll.abs() <= 0.001 && position.pixels != _targetPixels) {
        delegate.setPixels(_targetPixels);
      }
      if (!_disposed) {
        _velocity = 0;
        delegate.goBallistic(0);
      }
    }
  }

  void _finishAt(double target) {
    _velocity = 0;
    if (position.pixels != target) {
      delegate.setPixels(target);
    }
    if (!_disposed) {
      delegate.goBallistic(0);
    }
  }

  @override
  void applyNewDimensions() {
    if (_disposed || !position.hasPixels || !position.hasContentDimensions) {
      return;
    }
    _targetPixels = _targetPixels.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
  }

  @override
  bool get shouldIgnorePointer => false;

  @override
  bool get isScrolling => true;

  @override
  double get velocity => _velocity;

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    onDispose(this);
    _ticker.dispose();
    super.dispose();
  }
}

class DesktopSmoothScrollPhysics extends ScrollPhysics {
  const DesktopSmoothScrollPhysics({super.parent});

  @override
  DesktopSmoothScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return DesktopSmoothScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) {
    if (DesktopSmoothScroll._targets.contains(position)) {
      return false;
    }
    return super.shouldAcceptUserOffset(position);
  }
}

class DesktopSmoothScrollWrapper extends StatelessWidget {
  const DesktopSmoothScrollWrapper({
    super.key,
    required this.details,
    required this.child,
  });

  final ScrollableDetails details;
  final Widget child;

  ScrollPositionWithSingleContext? _resolvePosition() {
    final controller = details.controller;
    if (controller == null || !controller.hasClients) return null;
    final positions = controller.positions;
    if (positions.length == 1) {
      final only = positions.first;
      return only is ScrollPositionWithSingleContext ? only : null;
    }
    ScrollPositionWithSingleContext? match;
    for (final candidate in positions) {
      if (candidate is ScrollPositionWithSingleContext &&
          candidate.axisDirection == details.direction) {
        if (match != null) return null;
        match = candidate;
      }
    }
    return match;
  }

  double _resolveDelta(BuildContext context, PointerScrollEvent event) {
    final modifiers = ScrollConfiguration.of(context).pointerAxisModifiers;
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    final flipAxes =
        pressed.any(modifiers.contains) &&
        event.kind == PointerDeviceKind.mouse;
    final baseAxis = axisDirectionToAxis(details.direction);
    final axis = flipAxes ? flipAxis(baseAxis) : baseAxis;
    final raw = switch (axis) {
      Axis.horizontal => event.scrollDelta.dx,
      Axis.vertical => event.scrollDelta.dy,
    };
    return axisDirectionIsReversed(details.direction) ? -raw : raw;
  }

  void _onPointerSignal(BuildContext context, PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final position = _resolvePosition();
    if (position == null ||
        !position.hasPixels ||
        !position.hasContentDimensions) {
      return;
    }
    if (!DesktopSmoothScroll.isIntercepting) {
      DesktopSmoothScroll.activeActivityOf(position)?.finish();
      return;
    }
    if (!position.physics.allowUserScrolling) return;
    if (position.minScrollExtent == position.maxScrollExtent &&
        position.pixels == 0.0) {
      return;
    }

    final delta = _resolveDelta(context, event);
    if (delta == 0.0) return;

    final target = DesktopSmoothScroll.previewTarget(position, delta);
    final canMove = (target - position.pixels).abs() >= 0.01;
    if (!canMove) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
      if (resolved is! PointerScrollEvent) return;
      final currentPosition = _resolvePosition();
      if (currentPosition == null ||
          !currentPosition.hasPixels ||
          !currentPosition.hasContentDimensions) {
        return;
      }
      final resolvedDelta = _resolveDelta(context, resolved);
      if (resolvedDelta == 0.0) return;
      DesktopSmoothScroll.handleScroll(currentPosition, resolvedDelta);
      resolved.respond(allowPlatformDefault: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: (event) => _onPointerSignal(context, event),
      child: MetaData(metaData: this, child: child),
    );
  }
}
