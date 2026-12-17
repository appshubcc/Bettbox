part of '../speed_test.dart';

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  final SpeedTestSettings settings;
  final SpeedTestState? state;
  final Animation<double> introSweep;
  final Animation<double> spinner;
  final bool introRunning;
  final bool probing;
  final bool testing;
  final double scale;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final ValueChanged<bool>? onMultiThreadChanged;

  const _HeroPanel({
    required this.settings,
    required this.state,
    required this.introSweep,
    required this.spinner,
    required this.introRunning,
    required this.probing,
    required this.testing,
    this.scale = 1.0,
    required this.onStart,
    required this.onStop,
    required this.onMultiThreadChanged,
  });

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final finished = state?.isFinished ?? false;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 480;
        final button = _StartButton(
          testing: testing,
          enabled: !introRunning,
          again: finished,
          onStart: onStart,
          onStop: onStop,
          width: wide
              ? (156 * scale).roundToDouble()
              : (200 * scale).roundToDouble(),
          height: wide
              ? (40 * scale).roundToDouble()
              : (46 * scale).roundToDouble(),
          scale: scale,
        );

        if (wide) {
          final gaugeSize = (212.0 * scale).roundToDouble();
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: gaugeSize + (20 * scale).roundToDouble(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SpeedGauge(
                      size: gaugeSize,
                      state: state,
                      introSweep: introSweep,
                      spinner: spinner,
                      introRunning: introRunning,
                      probing: probing,
                      multiThread: settings.multiThread,
                      onMultiThreadChanged: onMultiThreadChanged,
                    ),
                    SizedBox(height: (10 * scale).roundToDouble()),
                    button,
                  ],
                ),
              ),
              SizedBox(width: (18 * scale).roundToDouble()),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PhaseSteps(state: state, scale: scale),
                    SizedBox(height: (14 * scale).roundToDouble()),
                    _SpeedTiles(state: state, scale: scale),
                  ],
                ),
              ),
            ],
          );
        }

        final size = min(constraints.maxWidth, 300.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: _SpeedGauge(
                size: size,
                state: state,
                introSweep: introSweep,
                spinner: spinner,
                introRunning: introRunning,
                probing: probing,
                multiThread: settings.multiThread,
                onMultiThreadChanged: onMultiThreadChanged,
              ),
            ),
            const SizedBox(height: 8),
            _PhaseSteps(state: state, scale: scale),
            const SizedBox(height: 14),
            Center(child: button),
            const SizedBox(height: 16),
            _SpeedTiles(state: state, scale: scale),
          ],
        );
      },
    );
  }
}

class _ProviderSelector extends StatelessWidget {
  final SpeedTestProvider value;
  final bool enabled;
  final ValueChanged<SpeedTestProvider> onChanged;

  const _ProviderSelector({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CommonPopupBox(
      targetBuilder: (open) {
        return IconButton(
          tooltip: _providerName(value),
          onPressed: enabled ? () => open(offset: const Offset(0, 20)) : null,
          icon: const AppIcon(Icons.speed_rounded),
        );
      },
      popup: CommonPopupMenu(
        items: [
          for (final provider in SpeedTestProvider.values)
            PopupMenuItemData(
              icon: provider == value
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              checked: provider == value,
              exclusive: true,
              label: _providerName(provider),
              onPressed: () => onChanged(provider),
            ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  final bool testing;
  final bool enabled;
  final bool again;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final double width;
  final double height;
  final double scale;

  const _StartButton({
    required this.testing,
    required this.enabled,
    required this.again,
    required this.onStart,
    required this.onStop,
    this.width = 200,
    this.height = 48,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final label = testing
        ? appLocalizations.stop
        : again
        ? appLocalizations.speedTestAgain
        : appLocalizations.speedTestStart;
    final isCompact = height < 44;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: enabled ? 1 : 0.4,
      child: SizedBox(
        width: width,
        height: height,
        child: FilledButton(
          style: FilledButton.styleFrom(
            elevation: 0,
            padding: EdgeInsets.zero,
            backgroundColor: testing
                ? colorScheme.error.opacity12
                : colorScheme.primary.opacity12,
            foregroundColor: testing ? colorScheme.error : colorScheme.primary,
            disabledBackgroundColor: colorScheme.primary.opacity12,
            disabledForegroundColor: colorScheme.primary,
            shape: const StadiumBorder(),
          ),
          onPressed: !enabled ? null : (testing ? onStop : onStart),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Row(
              key: ValueKey(label),
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  context.resolveIcon(
                    testing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  ),
                  size: (isCompact ? 18.0 : 20.0) * scale,
                ),
                SizedBox(width: (6 * scale).roundToDouble()),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: (isCompact ? 13.5 : 15.0) * scale,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
