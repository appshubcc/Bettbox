part of '../speed_test.dart';

class _SpeedGauge extends StatelessWidget {
  final double size;
  final SpeedTestState? state;
  final Animation<double> introSweep;
  final Animation<double> spinner;
  final bool introRunning;
  final bool probing;
  final bool multiThread;
  final ValueChanged<bool>? onMultiThreadChanged;

  const _SpeedGauge({
    required this.size,
    required this.state,
    required this.introSweep,
    required this.spinner,
    required this.introRunning,
    required this.probing,
    required this.multiThread,
    required this.onMultiThreadChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final state = this.state;
    final phase = state?.phase;
    final isUpload = phase == SpeedTestPhase.upload;
    final color = isUpload ? colorScheme.tertiary : colorScheme.primary;
    final startColor = Color.lerp(
      color,
      isUpload ? colorScheme.primary : colorScheme.tertiary,
      0.55,
    );
    final value = switch (phase) {
      SpeedTestPhase.download || SpeedTestPhase.upload => state?.speed ?? 0,
      SpeedTestPhase.done => state?.download ?? 0,
      _ => 0.0,
    };
    final hasValue =
        phase == SpeedTestPhase.download ||
        phase == SpeedTestPhase.upload ||
        phase == SpeedTestPhase.done;
    final label = introRunning || (probing && state == null)
        ? appLocalizations.speedTestProbing
        : state == null
        ? appLocalizations.speedTestReady
        : _phaseLabel(state.phase);
    final labelStyle = (context.textTheme.labelLarge ?? const TextStyle())
        .copyWith(
          fontSize: size / 20,
          fontWeight: FontWeight.w700,
          color: colorScheme.outline.withValues(alpha: 0.75),
        );

    final onMultiThreadChanged = this.onMultiThreadChanged;
    final iconSize = size / 16;

    return SizedBox(
      width: size,
      height: size * 0.92,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: speedGaugeFraction(value)),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, fraction, _) {
          return AnimatedBuilder(
            animation: Listenable.merge([introSweep, spinner]),
            builder: (context, _) {
              final shown = introRunning ? introSweep.value : fraction;
              final shownBps = value;
              final showNumber = hasValue && !introRunning;
              return CustomPaint(
                painter: _GaugePainter(
                  fraction: shown,
                  color: color,
                  startColor: startColor ?? color,
                  trackColor: colorScheme.surfaceContainerHighest,
                  needleColor: colorScheme.onSurface,
                  labelStyle: labelStyle,
                  passedLabelColor: colorScheme.onSurface,
                  spin: spinner.isAnimating
                      ? Curves.easeInOut.transform(spinner.value)
                      : null,
                  showNeedle: showNumber || introRunning,
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: size * 0.56),
                  child: Column(
                    children: [
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: showNumber || introRunning ? 0 : 1,
                        child: Text(
                          label,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        showNumber ? formatSpeedValue(shownBps) : '—',
                        style: context.textTheme.displayMedium?.copyWith(
                          fontSize: size / 7.2,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -0.5,
                          height: 1.05,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: onMultiThreadChanged == null
                              ? null
                              : () => onMultiThreadChanged(!multiThread),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: multiThread
                                      ? CustomPaint(
                                          key: ValueKey((isUpload, true)),
                                          size: Size(
                                            iconSize * 30 / 24,
                                            iconSize,
                                          ),
                                          painter: _MultiArrowCapsulePainter(
                                            color: color,
                                            up: isUpload,
                                          ),
                                        )
                                      : AppIcon(
                                          context.resolveIcon(
                                            isUpload
                                                ? Icons.arrow_circle_up_outlined
                                                : Icons
                                                      .arrow_circle_down_outlined,
                                          ),
                                          key: ValueKey((isUpload, false)),
                                          size: iconSize,
                                          color: color,
                                        ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  formatSpeedUnit(shownBps),
                                  style: context.textTheme.titleMedium
                                      ?.copyWith(
                                        fontSize: size / 19,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _MultiArrowCapsulePainter extends CustomPainter {
  final Color color;
  final bool up;

  const _MultiArrowCapsulePainter({required this.color, required this.up});

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.height / 24;
    final center = size.center(Offset.zero);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: unit * 28, height: unit * 18),
        Radius.circular(unit * 9),
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 2,
    );
    final direction = up ? -1.0 : 1.0;
    final arrows = Path();
    for (final offset in const [-5.0, 5.0]) {
      final x = center.dx + offset * unit;
      arrows
        ..moveTo(x - unit, center.dy - direction * unit * 4)
        ..lineTo(x + unit, center.dy - direction * unit * 4)
        ..lineTo(x + unit, center.dy)
        ..lineTo(x + unit * 4, center.dy)
        ..lineTo(x, center.dy + direction * unit * 4)
        ..lineTo(x - unit * 4, center.dy)
        ..lineTo(x - unit, center.dy)
        ..close();
    }
    canvas.drawPath(arrows, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MultiArrowCapsulePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.up != up;
}

class _GaugePainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color startColor;
  final Color trackColor;
  final Color needleColor;
  final TextStyle labelStyle;
  final Color passedLabelColor;
  final double? spin;
  final bool showNeedle;

  _GaugePainter({
    required this.fraction,
    required this.color,
    required this.startColor,
    required this.trackColor,
    required this.needleColor,
    required this.labelStyle,
    required this.passedLabelColor,
    required this.spin,
    required this.showNeedle,
  });

  static const _start = pi * 0.75;
  static const _sweep = pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width / 13;
    final center = Offset(size.width / 2, size.width / 2);
    final radius = size.width / 2 - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, _start, _sweep, false, stroke..color = trackColor);

    final sweep = _sweep * fraction;
    if (fraction > 0.002) {
      canvas.drawArc(
        rect,
        _start,
        sweep,
        false,
        stroke
          ..shader = SweepGradient(
            endAngle: _sweep,
            colors: [startColor, color],
            transform: const GradientRotation(_start),
          ).createShader(rect),
      );
      stroke.shader = null;
    }

    final spin = this.spin;
    if (spin != null) {
      const length = pi / 5;
      canvas.drawArc(
        rect,
        _start + (_sweep - length) * spin,
        length,
        false,
        stroke..color = color.withValues(alpha: 0.7),
      );
    }

    final labelRadius = radius - strokeWidth / 2 - size.width * 0.085;
    final segments = _gaugeMarks.length - 1;
    for (var i = 0; i < _gaugeMarks.length; i++) {
      final position = i / segments;
      final angle = _start + _sweep * position;
      final mark = _gaugeMarks[i];
      final text = i == segments ? '1G+' : mark.toStringAsFixed(0);
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: position <= fraction + 0.001
              ? labelStyle.copyWith(color: passedLabelColor)
              : labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelCenter = center + Offset(cos(angle), sin(angle)) * labelRadius;
      painter.paint(
        canvas,
        labelCenter - Offset(painter.width / 2, painter.height / 2),
      );
    }

    if (!showNeedle) return;
    final angle = _start + sweep;
    final direction = Offset(cos(angle), sin(angle));
    final normal = Offset(-direction.dy, direction.dx);
    final outer = size.width / 2;
    final base = center - direction * outer * 0.1;
    final tip = center + direction * outer * 0.5;
    final baseHalf = outer * 0.06;
    final tipHalf = outer * 0.038;
    final needle = Path()
      ..moveTo(base.dx + normal.dx * baseHalf, base.dy + normal.dy * baseHalf)
      ..lineTo(tip.dx + normal.dx * tipHalf, tip.dy + normal.dy * tipHalf)
      ..lineTo(tip.dx - normal.dx * tipHalf, tip.dy - normal.dy * tipHalf)
      ..lineTo(base.dx - normal.dx * baseHalf, base.dy - normal.dy * baseHalf)
      ..close();
    canvas.drawPath(
      needle,
      Paint()
        ..shader = ui.Gradient.linear(
          base,
          tip,
          [
            needleColor.withValues(alpha: 0),
            needleColor.withValues(alpha: 0.35),
            needleColor.withValues(alpha: 0.9),
          ],
          const [0, 0.4, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.color != color ||
        oldDelegate.startColor != startColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.needleColor != needleColor ||
        oldDelegate.passedLabelColor != passedLabelColor ||
        oldDelegate.spin != spin ||
        oldDelegate.showNeedle != showNeedle ||
        oldDelegate.labelStyle != labelStyle;
  }
}
