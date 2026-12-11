part of '../wallpaper.dart';

const _thumbRadius = 12.0;

double _thumbExtentOf(double aspectRatio) => aspectRatio < 1 ? 90 : 180;

Size _thumbSizeOf(BuildContext context) {
  final aspectRatio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
  final extent = _thumbExtentOf(aspectRatio);
  return Size(extent, extent / aspectRatio) *
      MediaQuery.devicePixelRatioOf(context);
}

class _WallpaperGalleryItem extends ConsumerWidget {
  static const _height = 40.0;
  static const _shift = 12.0;

  final String? directory;
  final _WallpaperThumbs thumbs;
  final VoidCallback onOpen;

  const _WallpaperGalleryItem({
    required this.directory,
    required this.thumbs,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (file, history) = ref.watch(
      themeSettingProvider.select(
        (state) => (state.wallpaper.file, state.wallpaper.history),
      ),
    );
    final colorScheme = context.colorScheme;
    final aspectRatio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
    final size = Size(_height * aspectRatio, _height);
    final decode = _thumbSizeOf(context);
    final files = [?file, for (final item in history) ?item.file].take(3);
    final borderRadius = BorderRadius.circular(6);
    final stack = switch (directory) {
      _ when files.isNotEmpty => SizedBox(
        width: size.width + (files.length - 1) * _shift,
        height: size.height,
        child: Stack(
          children: [
            for (final (index, name) in files.indexed.toList().reversed)
              Positioned(
                left: index * _shift,
                width: size.width,
                height: size.height,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: ShapeDecoration(
                    color: colorScheme.pageColor,
                    shape: RoundedSuperellipseBorder(
                      borderRadius: borderRadius,
                    ),
                  ),
                  foregroundDecoration: ShapeDecoration(
                    shape: RoundedSuperellipseBorder(
                      borderRadius: borderRadius,
                      side: BorderSide(
                        color: colorScheme.surfaceContainerLowest,
                        width: 1.5,
                      ),
                    ),
                  ),
                  child: switch (directory) {
                    final directory? => _WallpaperThumb(
                      key: ValueKey(name),
                      thumbs: thumbs,
                      path: join(directory, name),
                      size: decode,
                    ),
                    null => null,
                  },
                ),
              ),
          ],
        ),
      ),
      _ => const SizedBox.shrink(),
    };
    return ListItem(
      leading: const AppIcon(Icons.photo_library_outlined),
      title: Text(appLocalizations.wallpaperGallery),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          stack,
          AppIcon(
            Icons.chevron_right_rounded,
            size: 20,
            color: colorScheme.onSurfaceVariant.opacity60,
          ),
        ],
      ),
      onTap: onOpen,
    );
  }
}

class _WallpaperGallery extends ConsumerStatefulWidget {
  final SheetType type;
  final String? directory;
  final _WallpaperThumbs thumbs;
  final VoidCallback onPick;
  final ValueChanged<String> onSelect;
  final Future<bool> Function(Set<String> files) onForget;

  const _WallpaperGallery({
    required this.type,
    required this.directory,
    required this.thumbs,
    required this.onPick,
    required this.onSelect,
    required this.onForget,
  });

  @override
  ConsumerState<_WallpaperGallery> createState() => _WallpaperGalleryState();
}

class _WallpaperGalleryState extends ConsumerState<_WallpaperGallery> {
  List<String> _order = const [];
  Set<String>? _selected;

  List<String> _arrange(List<String> files) => [
    for (final name in files)
      if (!_order.contains(name)) name,
    for (final name in _order)
      if (files.contains(name)) name,
  ];

  void _handleTap(String name, String? file) {
    final selected = _selected;
    if (selected != null) {
      setState(
        () => _selected = selected.contains(name)
            ? selected.difference({name})
            : {...selected, name},
      );
      return;
    }
    if (name != file) widget.onSelect(name);
  }

  void _handleLongPress(String name) {
    final isEnabled = ref.read(
      appSettingProvider.select((state) => state.enableNavBarHapticFeedback),
    );
    if (system.isAndroid && isEnabled) HapticFeedback.mediumImpact();
    setState(() => _selected = {name});
  }

  Future<void> _handleDelete(Set<String> files) async {
    if (files.isEmpty) return;
    final isDeleted = await widget.onForget(files);
    if (!isDeleted || !mounted) return;
    setState(() => _selected = null);
  }

  double get _bottom => widget.type == SheetType.bottomSheet
      ? MediaQuery.paddingOf(context).bottom
      : 0;

  Widget _buildGrid(List<String> files, String? file, String? current) {
    final selected = _selected;
    final directory = widget.directory;
    final colorScheme = context.colorScheme;
    final aspectRatio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
    final decode = _thumbSizeOf(context);
    final grid = GridView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        selected == null ? 16 + _bottom : 8,
      ),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _thumbExtentOf(aspectRatio),
        childAspectRatio: aspectRatio,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      children: [
        if (selected == null) _WallpaperAddTile(onTap: widget.onPick),
        if (directory != null)
          for (final name in files)
            _WallpaperTile(
              key: ValueKey(name),
              thumb: _WallpaperThumb(
                thumbs: widget.thumbs,
                path: join(directory, name),
                size: decode,
              ),
              isCurrent: name == current,
              isChecked: selected?.contains(name),
              onTap: () => _handleTap(name, file),
              onLongPress: selected == null
                  ? () => _handleLongPress(name)
                  : null,
            ),
      ],
    );
    if (selected == null) return grid;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: grid),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + _bottom),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error.withValues(alpha: 0.12),
                foregroundColor: colorScheme.error,
              ),
              onPressed: selected.isEmpty
                  ? null
                  : () => _handleDelete(selected),
              icon: const AppIcon(Icons.delete_outline, size: 18),
              label: Text(appLocalizations.delete),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final (file, history) = ref.watch(
      themeSettingProvider.select(
        (state) => (state.wallpaper.file, state.wallpaper.history),
      ),
    );
    final isLoaded = ref.watch(
      wallpaperProvider.select((state) => state != null),
    );
    final current = isLoaded ? file : null;
    final files = _order = _arrange([
      ?file,
      for (final item in history) ?item.file,
    ]);
    final selected = _selected;
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: selected == null
          ? appLocalizations.wallpaperGallery
          : appLocalizations.selectedCountTitle(selected.length),
      badge: selected == null ? '${files.length}/$maxWallpaperImages' : null,
      actions: selected == null
          ? [
              if (files.isNotEmpty)
                IconButton(
                  onPressed: () => setState(() => _selected = {}),
                  tooltip: appLocalizations.edit,
                  icon: const AppIcon(Icons.edit_outlined),
                ),
            ]
          : [
              IconButton(
                onPressed: () => setState(
                  () => _selected = selected.length == files.length
                      ? {}
                      : files.toSet(),
                ),
                tooltip: appLocalizations.selectAll,
                icon: const AppIcon(Icons.select_all_rounded),
              ),
              IconButton(
                onPressed: () => setState(() => _selected = null),
                tooltip: appLocalizations.cancel,
                icon: const AppIcon(Icons.close_rounded),
              ),
            ],
      body: _buildGrid(files, file, current),
    );
  }
}

class _WallpaperAddTile extends StatelessWidget {
  final VoidCallback onTap;

  const _WallpaperAddTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Tooltip(
      message: appLocalizations.wallpaperPick,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: ShapeDecoration(
            color: colorScheme.primary.withValues(alpha: 0.06),
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(_thumbRadius),
              side: BorderSide(
                color: colorScheme.primary.withValues(alpha: 0.3),
              ),
            ),
          ),
          child: Center(
            child: AppIcon(
              Icons.add_photo_alternate_outlined,
              color: colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  final Widget thumb;
  final bool isCurrent;
  final bool? isChecked;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _WallpaperTile({
    super.key,
    required this.thumb,
    required this.isCurrent,
    required this.onTap,
    this.isChecked,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isChecked = this.isChecked;
    final isMarked = isChecked ?? isCurrent;
    final borderRadius = BorderRadius.circular(_thumbRadius);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: colorScheme.pageColor,
          shape: RoundedSuperellipseBorder(borderRadius: borderRadius),
        ),
        foregroundDecoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            borderRadius: borderRadius,
            side: isMarked
                ? BorderSide(color: colorScheme.primary, width: 2)
                : BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            thumb,
            if (isCurrent)
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: ShapeDecoration(
                      color: colorScheme.surfaceContainerLowest.withValues(
                        alpha: 0.9,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      appLocalizations.inUse,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            if (isChecked != null)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isChecked
                        ? colorScheme.primary
                        : colorScheme.scrim.withValues(alpha: 0.2),
                    border: Border.all(
                      color: isChecked ? colorScheme.primary : Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: isChecked
                      ? AppIcon(
                          Icons.check_rounded,
                          size: 14,
                          color: colorScheme.onPrimary,
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WallpaperThumbs {
  final Map<String, ui.Image?> _images = {};
  final Map<String, Future<void>> _pending = {};
  bool _isDisposed = false;

  bool contains(String path) => _images.containsKey(path);

  void retain(Set<String> paths) {
    final removed = [
      for (final path in _images.keys)
        if (!paths.contains(path)) path,
    ];
    final images = [for (final path in removed) _images.remove(path)];
    _pending.removeWhere((path, _) => !paths.contains(path));
    if (images.nonNulls.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final image in images) {
        image?.dispose();
      }
    });
  }

  ui.Image? operator [](String path) => _images[path];

  Future<void> load(String path, Size size) =>
      _pending[path] ??= _decode(path, size);

  Future<void> _decode(String path, Size size) async {
    ui.Image? image;
    try {
      image = await decodeWallpaper(path, size, crop: true);
    } catch (e) {
      commonPrint.warn('Load wallpaper thumbnail failed: $e');
    }
    if (_isDisposed || !_pending.containsKey(path)) {
      image?.dispose();
      return;
    }
    _images[path] = image;
  }

  void dispose() {
    _isDisposed = true;
    for (final image in _images.values) {
      image?.dispose();
    }
    _images.clear();
  }
}

class _WallpaperThumb extends StatefulWidget {
  final _WallpaperThumbs thumbs;
  final String path;
  final Size size;

  const _WallpaperThumb({
    super.key,
    required this.thumbs,
    required this.path,
    required this.size,
  });

  @override
  State<_WallpaperThumb> createState() => _WallpaperThumbState();
}

class _WallpaperThumbState extends State<_WallpaperThumb> {
  @override
  void initState() {
    super.initState();
    if (widget.thumbs.contains(widget.path)) return;
    unawaited(_load());
  }

  Future<void> _load() async {
    await widget.thumbs.load(widget.path, widget.size);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final thumbs = widget.thumbs;
    if (!thumbs.contains(widget.path)) return const SizedBox.shrink();
    final image = thumbs[widget.path];
    if (image != null) return RawImage(image: image, fit: BoxFit.cover);
    return Center(
      child: AppIcon(
        Icons.broken_image_outlined,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
