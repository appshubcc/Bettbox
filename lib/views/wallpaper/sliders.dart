part of '../wallpaper.dart';

class _WallpaperSeparate extends ConsumerWidget {
  const _WallpaperSeparate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final separate = ref.watch(
      themeSettingProvider.select((state) => state.wallpaper.separate),
    );
    return ListItem.switchItem(
      leading: const AppIcon(Icons.collections_bookmark_outlined),
      title: Text(appLocalizations.wallpaperSeparate),
      subtitle: Text(appLocalizations.wallpaperSeparateDesc),
      delegate: SwitchDelegate(
        value: separate,
        onChanged: (value) =>
            _updateProps(ref, (props) => props.copyWith(separate: value)),
      ),
    );
  }
}

class _WallpaperVeilSlider extends ConsumerWidget {
  final ValueChanged<_WallpaperPreview?> onPreview;

  const _WallpaperVeilSlider({required this.onPreview});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final custom = ref.watch(
      themeSettingProvider.select((state) => state.wallpaper.veil),
    );
    final frame = ref.watch(
      wallpaperProvider.select(
        (state) =>
            state == null ? null : (veil: state.veil, floor: state.floors.veil),
      ),
    );
    if (frame == null) return const SizedBox.shrink();
    final veil = _limit(custom, frame.floor) ?? frame.veil;
    return _WallpaperSliders(
      children: [
        _WallpaperSlider(
          label: appLocalizations.wallpaperVeil,
          description: appLocalizations.wallpaperVeilDesc,
          value: veil,
          text: _percentOf(veil),
          hint: appLocalizations.auto,
          isCustom: custom != null,
          onActive: (isActive) =>
              onPreview(isActive ? _WallpaperPreview.veil : null),
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(veil: value)),
        ),
      ],
    );
  }
}

class _WallpaperLegible extends ConsumerWidget {
  const _WallpaperLegible();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final legible = ref.watch(
      themeSettingProvider.select((state) => state.wallpaper.legible),
    );
    return ListItem.switchItem(
      leading: const AppIcon(Icons.text_fields),
      title: Text(appLocalizations.wallpaperLegible),
      subtitle: Text(appLocalizations.wallpaperLegibleDesc),
      delegate: SwitchDelegate(
        value: legible,
        onChanged: (value) =>
            _updateProps(ref, (props) => props.copyWith(legible: value)),
      ),
    );
  }
}

class _WallpaperSliders extends StatelessWidget {
  final List<Widget> children;

  const _WallpaperSliders({required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _WallpaperFocus extends StatefulWidget {
  final Size source;
  final ui.Image? image;
  final Size target;
  final Offset focus;
  final ValueChanged<Offset> onChanged;

  const _WallpaperFocus({
    required this.source,
    required this.image,
    required this.target,
    required this.focus,
    required this.onChanged,
  });

  @override
  State<_WallpaperFocus> createState() => _WallpaperFocusState();
}

class _WallpaperFocusState extends State<_WallpaperFocus> {
  static const _maxWidth = 320.0;
  static const _maxHeight = 200.0;

  Offset _grab = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final colorScheme = context.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: _maxWidth,
              maxHeight: _maxHeight,
            ),
            child: AspectRatio(
              aspectRatio: source.aspectRatio,
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final size = constraints.biggest;
                  Rect frameOf(Offset focus) =>
                      wallpaperSourceRect(size, widget.target, focus);
                  Offset normalize(Offset center) =>
                      Offset(center.dx / size.width, center.dy / size.height);
                  final frame = frameOf(widget.focus);
                  void moveTo(Offset position) {
                    final center = frameOf(normalize(position - _grab)).center;
                    widget.onChanged(normalize(center));
                  }

                  void start(Offset position) =>
                      _grab = frame.contains(position)
                      ? position - frame.center
                      : Offset.zero;
                  final isHorizontal =
                      size.width - frame.width > size.height - frame.height;
                  void down(DragDownDetails details) =>
                      start(details.localPosition);
                  void update(DragUpdateDetails details) =>
                      moveTo(details.localPosition);
                  return GestureDetector(
                    onTapUp: (details) {
                      _grab = Offset.zero;
                      moveTo(details.localPosition);
                    },
                    onHorizontalDragDown: isHorizontal ? down : null,
                    onHorizontalDragUpdate: isHorizontal ? update : null,
                    onVerticalDragDown: isHorizontal ? null : down,
                    onVerticalDragUpdate: isHorizontal ? null : update,
                    child: ClipRSuperellipse(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomPaint(
                        size: size,
                        foregroundPainter: _WallpaperFocusPainter(
                          frame: frame,
                          scrim: colorScheme.scrim.withValues(
                            alpha: widget.image == null ? 0 : 0.5,
                          ),
                          border: colorScheme.brightness == Brightness.light
                              ? colorScheme.surfaceContainerLowest
                              : colorScheme.onSurface,
                        ),
                        child: ColoredBox(
                          color: colorScheme.pageColor,
                          child: RawImage(
                            image: widget.image,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Text(
            appLocalizations.wallpaperFocusDesc,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperFocusPainter extends CustomPainter {
  final Rect frame;
  final Color scrim;
  final Color border;

  const _WallpaperFocusPainter({
    required this.frame,
    required this.scrim,
    required this.border,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(frame, const Radius.circular(12));
    canvas
      ..drawDRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.zero),
        shape,
        Paint()..color = scrim,
      )
      ..drawRRect(
        shape.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = border,
      );
  }

  @override
  bool shouldRepaint(_WallpaperFocusPainter oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.scrim != scrim ||
      oldDelegate.border != border;
}

class _WallpaperSlider extends StatelessWidget {
  final String label;
  final String? description;
  final String text;
  final String? hint;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final bool isCustom;
  final ValueChanged<double?> onChanged;
  final ValueChanged<bool>? onActive;

  const _WallpaperSlider({
    required this.label,
    required this.value,
    required this.text,
    required this.isCustom,
    required this.onChanged,
    this.description,
    this.hint,
    this.onActive,
    this.min = 0,
    this.max = 1,
    this.divisions,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final style = context.textTheme.labelLarge?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final description = this.description;
    final hint = this.hint;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: style),
                    if (description != null)
                      Text(
                        description,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12, height: 32),
              Text(
                isCustom || hint == null ? text : '$hint · $text',
                style: style?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (isCustom)
                IconButton(
                  onPressed: () => onChanged(null),
                  tooltip: appLocalizations.reset,
                  iconSize: 18,
                  color: colorScheme.primary,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  style: const ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const AppIcon(Icons.replay, size: 18),
                ),
            ],
          ),
          CommonSlider(
            min: min,
            max: max,
            divisions: divisions ?? ((max - min) * 100).round(),
            value: value,
            onChanged: onChanged,
            onActive: onActive,
          ),
        ],
      ),
    );
  }
}
