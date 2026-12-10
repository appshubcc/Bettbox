import 'dart:math';
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/widgets/scroll.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// The app-wide [ScrollBehavior].
///
/// On Android we restore the *upstream* Material3 stretch overscroll feel: the
/// content itself stretches from the edge it was pulled from and springs back
/// when released — exactly like the platform `StretchingOverscrollIndicator`.
///
/// The difference from the SDK default is *how* the stretch is rendered. The
/// SDK's `StretchEffect` post-processes the already-rasterized subtree with an
/// `ImageFiltered(shader)` (under Impeller), which stretches the whole rendered
/// image — including any `BackdropFilter` blur — producing the "blurred card
/// smears while stretching" bug. Instead we apply a real geometry `Transform`
/// (the same approach the SDK uses on the Skia path). Because it is a genuine
/// paint transform, descendant `BackdropFilter.grouped` layers re-sample the
/// fixed wallpaper at the correct (transformed) geometry, so the blur stays
/// locked to the wallpaper instead of being stretched.
class BaseScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    if (system.isDesktop) PointerDeviceKind.mouse,
    PointerDeviceKind.unknown,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Match the SDK default platform split: iOS/desktop get no overscroll
    // decoration (plain child), Android/Fuchsia get a stretch indicator. The
    // stretch is replaced with our transform-based, blur-safe implementation.
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return child;
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return _TransformStretchIndicator(
          axisDirection: details.direction,
          clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
          child: child,
        );
    }
  }
}

class HiddenBarScrollBehavior extends BaseScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class ShowBarScrollBehavior extends BaseScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return CommonScrollBar(
      controller: details.controller,
      axis: axisDirectionToAxis(details.direction),
      child: child,
    );
  }
}

/// A stretch overscroll indicator that stretches its [child] with a real
/// [Transform] instead of the SDK's post-processing `ImageFiltered`/shader.
///
/// The stretch dynamics (pull curve, fling absorption, and spring-back) are a
/// faithful port of the Flutter SDK `_StretchController` (itself ported from
/// Android's `EdgeEffect.java`), so the feel matches the upstream Android
/// Material3 stretch overscroll. Only the rendering primitive differs: a
/// geometry [Transform] keeps descendant `BackdropFilter`s correct.
///
/// Only the vertical axis is supported; horizontal scrollables fall back to the
/// untouched [child].
class _TransformStretchIndicator extends StatefulWidget {
  const _TransformStretchIndicator({
    required this.axisDirection,
    required this.clipBehavior,
    required this.child,
  });

  /// The scroll direction of the associated [Scrollable].
  final AxisDirection axisDirection;

  /// How to clip the stretched content when it overflows its viewport.
  final Clip clipBehavior;

  /// The scrollable content to stretch.
  final Widget child;

  @override
  State<_TransformStretchIndicator> createState() =>
      _TransformStretchIndicatorState();
}

class _TransformStretchIndicatorState extends State<_TransformStretchIndicator>
    with TickerProviderStateMixin {
  /// Current signed stretch amount (fraction of the main-axis extent). Positive
  /// stretches downward from the top edge; negative stretches upward from the
  /// bottom edge. In practice stays well within ±0.05, matching upstream.
  double _stretch = 0.0;

  /// Stretch captured from an in-flight animation at the moment a new drag
  /// `pull()` interrupts it. Added to the next pull to avoid a visual jump.
  double _interruptedStretch = 0.0;

  /// Accumulated raw overscroll (logical pixels) since the gesture started.
  double _totalOverscroll = 0.0;

  /// Viewport dimension captured from the most recent overscroll notification,
  /// used to normalize the pull distance and to decide whether to clip.
  double _viewportDimension = 0.0;

  /// The active spring-back animation, if any.
  AnimationController? _controller;

  // Hard bounds for the applied stretch factor. Upstream clamps the normalized
  // overscroll to [-1, 1]; the resulting visual stretch is only a few percent.
  // We additionally bound the final factor to ±0.15 as a safety net so a
  // pathological notification stream can never distort the UI badly.
  static const double _minStretch = -0.15;
  static const double _maxStretch = 0.15;

  // Constants ported from Android's EdgeEffect.java (same values as the SDK's
  // _StretchController) so the dynamic feel matches the platform.
  static const double _exponentialScalar = e / 0.33;
  static const double _stretchIntensity = 0.016;
  static const double _flingVelocityFriction = 1 / 6000;
  static const double _absorbImpactVelocityFriction = 1 / 3000;
  static const double _maxFlingVelocity = 0.5;
  static const double _maxAbsorbImpactVelocity = 1.25;

  static const double _kNaturalFrequency = 24.657;
  static const double _kDampingRatio = 0.98;
  static const double _kTimeCorrectionFactor = 0.8;
  static const double _kStiffness = _kNaturalFrequency * _kNaturalFrequency;

  static final SpringDescription _springDescription =
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness:
            _kStiffness * _kTimeCorrectionFactor * _kTimeCorrectionFactor,
        ratio: _kDampingRatio,
      );

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  double _clampStretch(double value) =>
      _clampDouble(value, _minStretch, _maxStretch);

  /// Updates [_stretch] and schedules a rebuild when the value actually changes.
  void _setStretch(double value) {
    if (!mounted) {
      return;
    }
    final double next = _clampStretch(value);
    if (next == _stretch) {
      return;
    }
    setState(() => _stretch = next);
  }

  /// Creates a spring-back simulation from the current [_stretch] to rest (0).
  SpringSimulation _createSimulation(double velocity) {
    return SpringSimulation(
      _springDescription,
      _stretch,
      0.0,
      velocity * _kTimeCorrectionFactor,
    );
  }

  /// Handles a fling that reached the edge of the viewport at [velocity].
  void _absorbImpact(double velocity) {
    if (velocity == 0.0) {
      return;
    }
    final double scaledVelocity = _clampDouble(
      velocity * _absorbImpactVelocityFriction,
      -_maxAbsorbImpactVelocity,
      _maxAbsorbImpactVelocity,
    );
    _animate(_createSimulation(scaledVelocity));
  }

  /// Called when the overscroll ends to run the spring-back (optional fling).
  void _scrollEnd(double velocity) {
    if (velocity == 0.0 && _stretch == 0.0) {
      return;
    }
    final double scaledVelocity = _clampDouble(
      -(velocity * _flingVelocityFriction),
      -_maxFlingVelocity,
      _maxFlingVelocity,
    );
    if (_controller == null) {
      _animate(_createSimulation(scaledVelocity));
    }
  }

  /// Handles a user-driven overscroll. [normalizedOverscroll] is the accumulated
  /// scroll distance divided by the viewport extent, in [-1, 1].
  void _pull(double normalizedOverscroll) {
    if (_controller != null) {
      _interruptedStretch = _controller!.value;
      _controller!.dispose();
      _controller = null;
    }

    final double absDistance = normalizedOverscroll.abs();
    final double linearIntensity = _stretchIntensity * absDistance;
    final double exponentialIntensity =
        _stretchIntensity * (1 - exp(-absDistance * _exponentialScalar));

    // Preserve the direction of the overscroll.
    final double directionSign = normalizedOverscroll.sign;
    final double newStretch =
        directionSign * (linearIntensity + exponentialIntensity);
    _setStretch(newStretch + _interruptedStretch);
  }

  /// Drives [_stretch] along [simulation], resetting to rest on completion.
  void _animate(Simulation simulation) {
    final AnimationController controller =
        AnimationController.unbounded(vsync: this)..addListener(() {
          final AnimationController? active = _controller;
          if (active != null) {
            _setStretch(active.value);
          }
        });

    controller.animateWith(simulation).whenComplete(() {
      // Only clean up if this controller is still the active one; a later
      // _pull()/_animate()/dispose() may already own the cleanup.
      if (_controller == controller) {
        _setStretch(0.0);
        _interruptedStretch = 0.0;
        controller.dispose();
        _controller = null;
      }
    });

    _controller?.dispose();
    _controller = controller;
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    // This indicator only handles the vertical axis.
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification is ScrollStartNotification) {
      _totalOverscroll = 0.0;
    } else if (notification is OverscrollNotification) {
      _viewportDimension = notification.metrics.viewportDimension;
      _totalOverscroll += notification.overscroll;

      if (notification.velocity != 0.0) {
        // A fling hit the edge — absorb the impact.
        _absorbImpact(notification.velocity);
      } else if (notification.dragDetails != null) {
        // Clamp the pull relative to the viewport length: that is the furthest
        // a single pointer could pull, avoiding multi-pointer amplification.
        final double viewportDimension = notification.metrics.viewportDimension;
        final double distanceForPull = viewportDimension == 0.0
            ? 0.0
            : _totalOverscroll / viewportDimension;
        _pull(_clampDouble(distanceForPull, -1.0, 1.0));
      }
    } else if (notification is ScrollEndNotification) {
      double velocity =
          notification.dragDetails?.velocity.pixelsPerSecond.dy ?? 0.0;
      // Reverse axis directions report drag velocity in the opposite screen
      // coordinate, so invert it.
      if (widget.axisDirection == AxisDirection.up) {
        velocity = -velocity;
      }
      _totalOverscroll = 0.0;
      _scrollEnd(velocity);
    } else if (notification is ScrollUpdateNotification) {
      // Scrolling resumed within range — let the stretch settle back to rest.
      _totalOverscroll = 0.0;
      _scrollEnd(0.0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Horizontal scrollables are not stretched.
    if (axisDirectionToAxis(widget.axisDirection) != Axis.vertical) {
      return widget.child;
    }

    final double mainAxisSize = MediaQuery.heightOf(context);
    final double viewportDimension = _viewportDimension == 0.0
        ? mainAxisSize
        : _viewportDimension;

    // Match upstream sign handling: it passes `-stretch` as the strength and
    // flips it for reverse (up) scroll directions.
    double overscroll = -_stretch;
    if (widget.axisDirection == AxisDirection.up) {
      overscroll = -overscroll;
    }

    // Anchor the stretch at the pulled edge so content grows away from it.
    final Alignment alignment = overscroll > 0
        ? Alignment.topCenter
        : Alignment.bottomCenter;

    // Only clip when the viewport is smaller than the screen on the main axis;
    // if the viewport fills the screen, transformed overflow is off-screen.
    final Clip clipBehavior =
        _stretch != 0.0 && viewportDimension != mainAxisSize
        ? widget.clipBehavior
        : Clip.none;

    return NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: ClipRect(
        clipBehavior: clipBehavior,
        child: Transform(
          alignment: alignment,
          // Pure geometry transform only — never set `filterQuality`. A non-null
          // filter quality makes RenderTransform push an ImageFilterLayer (an
          // offscreen temporary buffer), which isolates descendant
          // BackdropFilter.grouped layers so the live card blur disappears while
          // stretching. With `filterQuality == null` the scale is a plain
          // compositing TransformLayer (device-space transform, not a save
          // layer), which preserves backdrop sampling and still re-samples the
          // fixed wallpaper at the transformed geometry.
          transform: Matrix4.diagonal3Values(1.0, 1.0 + overscroll.abs(), 1.0),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Clamps [value] into the inclusive range [minValue, maxValue].
double _clampDouble(double value, double minValue, double maxValue) {
  if (value < minValue) {
    return minValue;
  }
  if (value > maxValue) {
    return maxValue;
  }
  return value;
}

class NextClampingScrollPhysics extends ClampingScrollPhysics {
  const NextClampingScrollPhysics({super.parent});

  @override
  NextClampingScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return NextClampingScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final Tolerance tolerance = toleranceFor(position);
    if (position.outOfRange) {
      double? end;
      if (position.pixels > position.maxScrollExtent) {
        end = position.maxScrollExtent;
      }
      if (position.pixels < position.minScrollExtent) {
        end = position.minScrollExtent;
      }
      assert(end != null);
      return ScrollSpringSimulation(
        spring,
        end!,
        end,
        min(0.0, velocity),
        tolerance: tolerance,
      );
    }
    if (velocity.abs() < tolerance.velocity) {
      return null;
    }
    if (velocity > 0.0 && position.pixels >= position.maxScrollExtent) {
      return null;
    }
    if (velocity < 0.0 && position.pixels <= position.minScrollExtent) {
      return null;
    }
    return ClampingScrollSimulation(
      position: position.pixels,
      velocity: velocity,
      tolerance: tolerance,
    );
  }
}

class ReverseScrollController extends ScrollController {
  ReverseScrollController({
    super.initialScrollOffset = double.maxFinite,
    super.keepScrollOffset,
    super.debugLabel,
  });

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return ReverseScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }
}

class ReverseScrollPosition extends ScrollPositionWithSingleContext {
  ReverseScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels = double.maxFinite,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  bool _isInit = false;

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    if (!_isInit && maxScrollExtent > 0) {
      correctPixels(maxScrollExtent);
      _isInit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!hasPixels) return;
        if (pixels != maxScrollExtent) {
          jumpTo(maxScrollExtent);
        } else {
          notifyListeners();
        }
      });
    }
    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }
}
