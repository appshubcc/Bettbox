part of '../speed_test.dart';

class _PhaseSteps extends StatelessWidget {
  final SpeedTestState? state;
  final double scale;

  const _PhaseSteps({required this.state, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    const phases = [
      SpeedTestPhase.latency,
      SpeedTestPhase.download,
      SpeedTestPhase.upload,
    ];
    final phase = state?.phase;
    final currentIndex = phase == null
        ? -1
        : phase == SpeedTestPhase.done
        ? phases.length
        : phases.indexOf(phase);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < phases.length; i++) ...[
          if (i > 0)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: (16 * scale).roundToDouble(),
              height: 1.5 * scale,
              margin: EdgeInsets.symmetric(
                horizontal: (5 * scale).roundToDouble(),
              ),
              color: i <= currentIndex
                  ? colorScheme.primary.withValues(alpha: 0.5)
                  : colorScheme.outlineVariant,
            ),
          _PhaseDot(
            label: _phaseLabel(phases[i]),
            done: i < currentIndex,
            active: i == currentIndex,
            scale: scale,
          ),
        ],
      ],
    );
  }
}

class _PhaseDot extends StatelessWidget {
  final String label;
  final bool done;
  final bool active;
  final double scale;

  const _PhaseDot({
    required this.label,
    required this.done,
    required this.active,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final color = done || active ? colorScheme.primary : colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: active
              ? (14 * scale).roundToDouble()
              : (6 * scale).roundToDouble(),
          height: (6 * scale).roundToDouble(),
          decoration: BoxDecoration(
            color: done || active ? color : colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular((3 * scale).roundToDouble()),
          ),
        ),
        SizedBox(width: (4 * scale).roundToDouble()),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: (context.textTheme.labelSmall ?? const TextStyle()).copyWith(
            color: color,
            fontSize: (context.textTheme.labelSmall?.fontSize ?? 11) * scale,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
          child: Text(label),
        ),
      ],
    );
  }
}

class _SpeedTiles extends StatelessWidget {
  final SpeedTestState? state;
  final double scale;

  const _SpeedTiles({required this.state, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final phase = state?.phase;
    final colorScheme = context.colorScheme;

    final download = phase == SpeedTestPhase.download
        ? state?.speed
        : (state?.download ?? 0) > 0
        ? state?.download
        : null;
    final upload = phase == SpeedTestPhase.upload
        ? state?.speed
        : (state?.upload ?? 0) != 0
        ? state?.upload
        : null;
    final latency = (state?.latency ?? 0) > 0 ? state?.latency : null;
    final jitter = (state?.latency ?? 0) > 0 ? state?.jitter : null;

    final downloadTile = _SpeedTile(
      icon: Icons.arrow_downward_rounded,
      color: colorScheme.primary,
      label: appLocalizations.download,
      value: download != null ? formatSpeedValue(download) : '—',
      unit: download != null ? formatSpeedUnit(download) : 'Mbps',
      active: phase == SpeedTestPhase.download,
      scale: scale,
    );
    final uploadTile = _SpeedTile(
      icon: Icons.arrow_upward_rounded,
      color: colorScheme.tertiary,
      label: appLocalizations.upload,
      value: upload != null ? formatSpeedValue(upload) : '—',
      unit: upload != null ? formatSpeedUnit(upload) : 'Mbps',
      active: phase == SpeedTestPhase.upload,
      scale: scale,
    );
    final latencyTile = _SpeedTile(
      icon: Icons.timer_outlined,
      color: colorScheme.primary,
      label: appLocalizations.delay,
      value: latency != null ? _formatMs(latency) : '—',
      unit: latency != null ? 'ms' : '',
      active: phase == SpeedTestPhase.latency,
      scale: scale,
    );
    final jitterTile = _SpeedTile(
      icon: Icons.show_chart_rounded,
      color: colorScheme.secondary,
      label: appLocalizations.speedTestJitter,
      value: jitter != null ? jitter.toStringAsFixed(1) : '—',
      unit: jitter != null ? 'ms' : '',
      scale: scale,
    );

    final gap = (7 * scale).roundToDouble();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: downloadTile),
            SizedBox(width: gap),
            Expanded(child: uploadTile),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(child: latencyTile),
            SizedBox(width: gap),
            Expanded(child: jitterTile),
          ],
        ),
      ],
    );
  }
}

class _SpeedTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String unit;
  final bool active;
  final double scale;

  const _SpeedTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.unit = '',
    this.active = false,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(
        horizontal: (10 * scale).roundToDouble(),
        vertical: (7 * scale).roundToDouble(),
      ),
      decoration: BoxDecoration(
        color: active
            ? color.withValues(alpha: 0.12)
            : colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(13 * scale),
        border: active
            ? Border.all(
                color: color.withValues(alpha: 0.45),
                width: 1.2 * scale,
              )
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all((5 * scale).roundToDouble()),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              context.resolveIcon(icon),
              size: 14 * scale,
              color: color,
            ),
          ),
          SizedBox(width: (7 * scale).roundToDouble()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 10.5 * scale,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: value,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize:
                                (context.textTheme.titleSmall?.fontSize ?? 14) *
                                scale,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (unit.isNotEmpty)
                          TextSpan(
                            text: ' $unit',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 10 * scale,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
