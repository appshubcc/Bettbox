import 'package:bett_box/common/common.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'google_bottom_nav_bar.dart';

class CommonSlider extends ConsumerStatefulWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<bool>? onActive;

  const CommonSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onActive,
  });

  @override
  ConsumerState<CommonSlider> createState() => _CommonSliderState();
}

class _CommonSliderState extends ConsumerState<CommonSlider> {
  final _haptic = SelectionHaptic();

  void _handleChanged(double value) {
    _haptic(
      ref.read(
        appSettingProvider.select((state) => state.enableNavBarHapticFeedback),
      ),
    );
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return SizedBox(
      height: 32,
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 4,
          padding: EdgeInsets.zero,
          activeTrackColor: colorScheme.primary,
          inactiveTrackColor: colorScheme.primary.withValues(alpha: 0.2),
          thumbColor: colorScheme.primary,
          overlayShape: SliderComponentShape.noOverlay,
          tickMarkShape: SliderTickMarkShape.noTickMark,
          thumbShape: const RoundSliderThumbShape(
            enabledThumbRadius: 10,
            elevation: 0,
            pressedElevation: 0,
          ),
          trackShape: const RoundedRectSliderTrackShape(),
        ),
        child: Slider(
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          value: widget.value.clamp(widget.min, widget.max),
          onChanged: _handleChanged,
          onChangeStart: (_) => widget.onActive?.call(true),
          onChangeEnd: (_) => widget.onActive?.call(false),
        ),
      ),
    );
  }
}
