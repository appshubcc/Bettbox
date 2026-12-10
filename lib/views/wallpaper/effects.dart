part of '../wallpaper.dart';

class _WallpaperEffects extends StatefulWidget {
  final Map<(double, double), WallpaperPicture> pictures;
  final WallpaperEffect selected;
  final Offset focus;
  final bool legible;
  final ValueChanged<WallpaperEffect> onSelected;

  const _WallpaperEffects({
    required this.pictures,
    required this.selected,
    required this.focus,
    required this.legible,
    required this.onSelected,
  });

  @override
  State<_WallpaperEffects> createState() => _WallpaperEffectsState();
}

class _WallpaperEffectsState extends State<_WallpaperEffects> {
  static const _previewArea = 10000;

  final _selectedKey = GlobalKey();
  final Map<
    WallpaperEffect,
    (WallpaperPicture, WallpaperRequest, WallpaperFrame)
  >
  _frames = {};
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelected());
  }

  void _centerSelected() {
    final box = _selectedKey.currentContext?.findRenderObject();
    if (box == null || !_controller.hasClients) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final position = _controller.position;
    position.jumpTo(
      viewport
          .getOffsetToReveal(box, 0.5)
          .offset
          .clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  WallpaperFrame? _frameOf(WallpaperEffect effect, Size window, double ratio) {
    final picture = widget.pictures[(effect.blur, effect.saturation)];
    if (picture == null) return null;
    final WallpaperRequest request = (
      props: WallpaperProps(
        effect: effect,
        legible: widget.legible,
        focusX: widget.focus.dx,
        focusY: widget.focus.dy,
      ),
      scheme: context.colorScheme,
      size: wallpaperAreaOf(window),
      ratio: ratio,
      head: wallpaperHeadOf(
        window,
        MediaQueryData.fromView(View.of(context)).viewPadding.top,
      ),
      blend: 0,
    );
    if (_frames[effect]
        case (final cachedPicture, final cachedRequest, final frame)
        when cachedPicture == picture && cachedRequest == request) {
      return frame;
    }
    final frame = layoutWallpaper(picture, request);
    _frames[effect] = (picture, request, frame);
    return frame;
  }

  String _labelOf(WallpaperEffect effect) => switch (effect) {
    WallpaperEffect.clear => appLocalizations.wallpaperClear,
    WallpaperEffect.muted => appLocalizations.wallpaperMuted,
    WallpaperEffect.blur => appLocalizations.wallpaperBlur,
    WallpaperEffect.fade => appLocalizations.wallpaperFadeOut,
    WallpaperEffect.top => appLocalizations.wallpaperTop,
    WallpaperEffect.original => appLocalizations.wallpaperOriginal,
  };

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final aspectRatio = wallpaperAreaOf(window).aspectRatio;
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 10,
          children: [
            for (final effect in WallpaperEffect.values)
              SizedBox(
                key: effect == widget.selected ? _selectedKey : null,
                width: math.sqrt(_previewArea * aspectRatio),
                child: _WallpaperEffectOption(
                  label: _labelOf(effect),
                  aspectRatio: aspectRatio,
                  frame: _frameOf(effect, window, ratio),
                  isSelected: effect == widget.selected,
                  onPressed: () => widget.onSelected(effect),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WallpaperEffectOption extends StatelessWidget {
  final String label;
  final double aspectRatio;
  final WallpaperFrame? frame;
  final bool isSelected;
  final VoidCallback onPressed;

  const _WallpaperEffectOption({
    required this.label,
    required this.aspectRatio,
    required this.frame,
    required this.isSelected,
    required this.onPressed,
  });

  Widget _buildSample(ColorScheme colorScheme, double opacity) {
    final color = colorScheme.cardColor.withValues(alpha: opacity);
    Widget card(int flex) => Expanded(
      flex: flex,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
    return FractionallySizedBox(
      widthFactor: 0.82,
      heightFactor: 0.72,
      alignment: const Alignment(0, 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          card(3),
          Expanded(
            flex: 4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [card(1), card(1)],
            ),
          ),
          card(3),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final frame = this.frame;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          AspectRatio(
            aspectRatio: aspectRatio,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: ShapeDecoration(
                color: colorScheme.pageColor,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              foregroundDecoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isSelected
                      ? BorderSide(color: colorScheme.primary, width: 2)
                      : BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: frame == null
                  ? null
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: WallpaperPainter(frame)),
                        _buildSample(colorScheme, frame.opacity),
                      ],
                    ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelMedium?.copyWith(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
