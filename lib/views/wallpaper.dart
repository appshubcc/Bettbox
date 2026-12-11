import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' show join;

void _updateProps(
  WidgetRef ref,
  WallpaperProps Function(WallpaperProps props) builder,
) {
  ref
      .read(themeSettingProvider.notifier)
      .updateState(
        (state) => state.copyWith(wallpaper: builder(state.wallpaper)),
      );
}

extension on WallpaperProps {
  bool get isAdjusted =>
      [fade, blur, title, opacity, sidebar, navBar, veil].nonNulls.isNotEmpty;

  WallpaperProps resetLook() =>
      copyWith(fade: null, blur: null, title: null, opacity: null);
}

enum _WallpaperPreview { navBar, veil }

// The wallpaper directory is stable for the lifetime of the app. Caching it
// avoids a frame with an empty gallery row right after entering the page.
String? _wallpaperDirectory;

class WallpaperView extends ConsumerStatefulWidget {
  const WallpaperView({super.key});

  @override
  ConsumerState<WallpaperView> createState() => _WallpaperViewState();
}

class _WallpaperViewState extends ConsumerState<WallpaperView> {
  _WallpaperPreview? _preview;
  bool _isPicking = false;
  String? _directory = _wallpaperDirectory;
  final _thumbs = _WallpaperThumbs();

  @override
  void initState() {
    super.initState();
    unawaited(_loadDirectory());
  }

  @override
  void dispose() {
    _thumbs.dispose();
    super.dispose();
  }

  Future<void> _loadDirectory() async {
    final directory = await appPath.wallpaperPath;
    _wallpaperDirectory = directory;
    if (!mounted || _directory == directory) return;
    setState(() => _directory = directory);
  }

  Future<void> _handlePick() async {
    if (_isPicking) return;
    _isPicking = true;
    final view = View.of(context);
    final display = view.display.size;
    final size = display.isEmpty ? view.physicalSize : display;
    final appController = globalState.appController;
    final path = await appController.safeRun(picker.pickerImage);
    if (path != null && mounted) {
      await appController.safeRun(
        () => _import(path, Size(size.shortestSide, size.longestSide)),
        needLoading: true,
      );
    }
    _isPicking = false;
  }

  Future<void> _import(String path, Size display) async {
    final name = await importWallpaper(path, display);
    if (mounted) {
      _updateProps(ref, (props) => props.showFile(name));
      _retainThumbs();
      await ref.read(wallpaperProvider.notifier).settle();
    }
    await cleanWallpapers(keep: globalState.config.themeProps.wallpaper.files);
  }

  void _retainThumbs() {
    final directory = _directory;
    if (directory == null) return;
    _thumbs.retain({
      for (final name in globalState.config.themeProps.wallpaper.files)
        join(directory, name),
    });
  }

  void _handleSelect(String file) {
    if (_isPicking) return;
    _updateProps(ref, (props) => props.showFile(file));
  }

  Future<bool> _handleForget(Set<String> files) async {
    if (_isPicking) return false;
    final isConfirmed = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: appLocalizations.deleteMultipTip(
          appLocalizations.wallpaperImages,
        ),
      ),
    );
    if (isConfirmed != true || !mounted) return false;
    _updateProps(
      ref,
      (props) => files.fold(props, (props, file) => props.forget(file)),
    );
    _retainThumbs();
    await globalState.appController.safeRun(
      () => Future.wait(files.map(deleteWallpaper)),
    );
    return true;
  }

  void _openGallery() {
    showSheet(
      context: context,
      props: const SheetProps(expandable: false),
      builder: (_, type) => _WallpaperGallery(
        type: type,
        directory: _directory,
        thumbs: _thumbs,
        onPick: _handlePick,
        onSelect: _handleSelect,
        onForget: _handleForget,
      ),
    );
  }

  void _handleRemove() {
    if (_isPicking) return;
    _updateProps(ref, (props) => props.hide());
  }

  void _setPreview(_WallpaperPreview? preview) {
    setState(() => _preview = preview);
  }

  Widget _buildNavBar() {
    final (navigationItems, currentIndex) = ref.watch(
      navigationStateProvider.select(
        (state) => (state.navigationItems, state.currentIndex),
      ),
    );
    return IgnorePointer(
      child: Material(
        type: MaterialType.transparency,
        child: GoogleBottomNavBar(
          navigationItems: navigationItems,
          selectedIndex: currentIndex,
          onTabChange: (_) {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (file, isAdjusted, hasHistory) = ref.watch(
      themeSettingProvider.select(
        (state) => (
          state.wallpaper.file,
          state.wallpaper.isAdjusted,
          state.wallpaper.history.isNotEmpty,
        ),
      ),
    );
    final veil = ref.watch(wallpaperProvider.select((state) => state?.veil));
    final isMobileView = ref.watch(isMobileViewProvider);
    final isEmpty = file == null || veil == null;
    final images = _WallpaperGalleryItem(
      directory: _directory,
      thumbs: _thumbs,
      onOpen: _openGallery,
    );
    return WallpaperBackdrop(
      isEnabled: isMobileView,
      child: Stack(
        fit: StackFit.expand,
        children: [
          WallpaperScope(
            child: WallpaperVeil(
              alpha: _preview == _WallpaperPreview.veil ? veil ?? 0 : 0,
              isRounded: system.isDesktop && !isMobileView,
              child: CommonScaffold(
                title: appLocalizations.wallpaper,
                actions: [
                  if (isAdjusted && !isEmpty)
                    IconButton(
                      onPressed: () => _updateProps(
                        ref,
                        (props) => props.resetLook().copyWith(
                          sidebar: null,
                          navBar: null,
                          veil: null,
                        ),
                      ),
                      icon: const AppIcon(Icons.replay),
                      tooltip: appLocalizations.reset,
                    ),
                ],
                body: isEmpty
                    ? NullStatus(
                        icon: Icons.image_outlined,
                        label: appLocalizations.wallpaperEmpty,
                        description: appLocalizations.wallpaperDesc,
                        action: file != null || hasHistory
                            ? FilledButton.tonalIcon(
                                onPressed: _openGallery,
                                icon: const AppIcon(
                                  Icons.photo_library_outlined,
                                  size: 18,
                                ),
                                label: Text(appLocalizations.wallpaperGallery),
                              )
                            : FilledButton.tonalIcon(
                                onPressed: _handlePick,
                                icon: const AppIcon(Icons.add, size: 18),
                                label: Text(appLocalizations.wallpaperPick),
                              ),
                      )
                    : _WallpaperSettings(
                        key: ValueKey(file),
                        file: file,
                        images: images,
                        onPreview: _setPreview,
                        onRemove: _handleRemove,
                      ),
              ),
            ),
          ),
          if (isMobileView)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedSwitcher(
                duration: commonDuration,
                child: _preview == _WallpaperPreview.navBar
                    ? _buildNavBar()
                    : const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );
  }
}

class _WallpaperSettings extends ConsumerStatefulWidget {
  final String file;
  final Widget images;
  final ValueChanged<_WallpaperPreview?> onPreview;
  final VoidCallback onRemove;

  const _WallpaperSettings({
    super.key,
    required this.file,
    required this.images,
    required this.onPreview,
    required this.onRemove,
  });

  @override
  ConsumerState<_WallpaperSettings> createState() => _WallpaperSettingsState();
}

class _WallpaperSettingsState extends ConsumerState<_WallpaperSettings> {
  static const _fullFraction = 0.97;

  final Map<(double, double), WallpaperPicture> _pictures = {};
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is an inherited widget and must not be read from initState.
    // didChangeDependencies runs after initState but before the first build,
    // so the cache can still be applied synchronously for the first frame.
    if (_initialized) return;
    _initialized = true;
    final cached = _cachedPictures();
    if (cached != null && cached.isNotEmpty) {
      // Prepared by the wallpaper provider or a previous visit. Populate
      // before the first build so the effect cards and framing box are
      // already correct in the very first frame.
      _pictures.addAll(cached);
      return;
    }
    // Decode immediately instead of waiting for the route transition to end:
    // the work now overlaps the transition and the page arrives with content.
    unawaited(_load());
  }

  Map<(double, double), WallpaperPicture>? _cachedPictures() {
    final ratio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
    return WallpaperPreviewCache.of(widget.file, ratio);
  }

  Future<void> _load() async {
    if (!mounted || _isLoading) return;
    _isLoading = true;
    try {
      final ratio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
      final pictures = await WallpaperPreviewCache.prepare(
        widget.file,
        ratio,
        bounds: wallpaperPreviewBoundsOf(ratio),
      );
      if (!mounted) return;
      // Commit every effect at once, avoiding half-filled cards and a late
      // framing-section insertion that shift the layout mid-transition.
      setState(() => _pictures.addAll(pictures));
    } catch (e) {
      commonPrint.warn('Render wallpaper preview failed: $e');
    } finally {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    // Pictures belong to WallpaperPreviewCache, which disposes evicted
    // entries after the frame that still references them has been painted.
    _pictures.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (effect, focus, legible, hasVeil) = ref.watch(
      themeSettingProvider.select((state) {
        final WallpaperProps(:effect, :focus, :legible, :hiddenPages) =
            state.wallpaper;
        return (
          effect,
          focus,
          legible,
          WallpaperPage.values.any(
            (page) =>
                page != WallpaperPage.toolbox &&
                !WallpaperPage.tabs.contains(page) &&
                !hiddenPages.contains(page),
          ),
        );
      }),
    );
    final size = wallpaperAreaOf(MediaQuery.sizeOf(context));
    // Already-decoded applied wallpaper keeps the effect cards filled while
    // the per-effect previews are still being prepared (cold cache path).
    final fallbackFrame = ref.watch(wallpaperProvider);
    final source =
        _pictures[(
          WallpaperEffect.clear.blur,
          WallpaperEffect.clear.saturation,
        )];
    final sourceSize = source?.sourceSize ?? size;
    final view = wallpaperSourceRect(sourceSize, size, focus);
    final fraction =
        view.width * view.height / (sourceSize.width * sourceSize.height);
    return generateListView([
      ...generateSection(
        title: appLocalizations.wallpaperImages,
        items: [widget.images, const _WallpaperSeparate()],
      ),
      ...generateSection(
        title: appLocalizations.wallpaperEffect,
        items: [
          _WallpaperEffects(
            pictures: _pictures,
            fallbackFrame: fallbackFrame,
            selected: effect,
            focus: focus,
            legible: legible,
            onSelected: (effect) => _updateProps(
              ref,
              (props) => props.resetLook().copyWith(effect: effect),
            ),
          ),
        ],
      ),
      if (source != null && fraction < _fullFraction)
        ...generateSection(
          title: appLocalizations.wallpaperFocus,
          items: [
            _WallpaperFocus(
              picture: source,
              target: size,
              focus: focus,
              onChanged: (focus) => _updateProps(
                ref,
                (props) => props.copyWith(focusX: focus.dx, focusY: focus.dy),
              ),
            ),
          ],
        ),
      ...generateSection(
        title: appLocalizations.wallpaperAdjust,
        items: [const _WallpaperAdjust()],
      ),
      ...generateSection(
        title: appLocalizations.wallpaperOpacity,
        items: [_WallpaperOpacity(onPreview: widget.onPreview)],
      ),
      ...generateSection(
        title: appLocalizations.wallpaperPages,
        items: [
          const _WallpaperShownPages(),
          if (hasVeil) _WallpaperVeilSlider(onPreview: widget.onPreview),
        ],
      ),
      ...generateSection(items: [const _WallpaperLegible()]),
      ...generateSection(
        items: [
          ListItem(
            leading: const AppIcon(Icons.hide_image_outlined),
            title: Text(appLocalizations.wallpaperRemove),
            onTap: widget.onRemove,
          ),
        ],
      ),
    ]);
  }
}

String _percentOf(double value) => '${(value * 100).round()}%';

double? _limit(double? value, double floor) =>
    value == null ? null : math.max(value, floor);

class _WallpaperAdjust extends ConsumerWidget {
  const _WallpaperAdjust();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final props = ref.watch(
      themeSettingProvider.select((state) => state.wallpaper),
    );
    final frame = ref.watch(
      wallpaperProvider.select(
        (state) => state == null
            ? null
            : (title: state.title, floor: state.floors.title),
      ),
    );
    if (frame == null) return const SizedBox.shrink();
    final fade = props.fadeOf(context.colorScheme.brightness);
    final title = _limit(props.title, frame.floor) ?? frame.title;
    final blur = props.blurValue;
    return _WallpaperSliders(
      children: [
        _WallpaperSlider(
          label: appLocalizations.wallpaperFade,
          value: fade,
          text: _percentOf(fade),
          isCustom: props.fade != null,
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(fade: value)),
        ),
        _WallpaperSlider(
          label: appLocalizations.wallpaperTitleFade,
          value: title,
          text: _percentOf(title),
          hint: appLocalizations.auto,
          isCustom: props.title != null,
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(title: value)),
        ),
        _WallpaperSlider(
          label: appLocalizations.wallpaperBlur,
          value: blur,
          max: maxWallpaperBlur,
          divisions: maxWallpaperBlur.round(),
          text: '${blur.round()}',
          isCustom: props.blur != null,
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(blur: value)),
        ),
      ],
    );
  }
}

class _WallpaperOpacity extends ConsumerWidget {
  final ValueChanged<_WallpaperPreview?> onPreview;

  const _WallpaperOpacity({required this.onPreview});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final props = ref.watch(
      themeSettingProvider.select((state) => state.wallpaper),
    );
    final frame = ref.watch(
      wallpaperProvider.select(
        (state) => state == null
            ? null
            : (
                opacity: state.opacity,
                sidebar: state.sidebar.opacity,
                limit: state.sidebar.limit,
                navBar: state.navBar,
                floor: state.floors.opacity,
              ),
      ),
    );
    final isMobileView = ref.watch(isMobileViewProvider);
    if (frame == null) return const SizedBox.shrink();
    final min = props.legible ? minWallpaperOpacity : 0.0;
    final custom = isMobileView ? props.navBar : props.sidebar;
    final opacity = _limit(props.opacity, frame.floor) ?? frame.opacity;
    final bar = isMobileView
        ? _limit(custom, frame.floor) ?? frame.navBar
        : frame.sidebar;
    return _WallpaperSliders(
      children: [
        _WallpaperSlider(
          label: appLocalizations.wallpaperCards,
          value: opacity,
          min: min,
          text: _percentOf(opacity),
          isCustom: props.opacity != null,
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(opacity: value)),
        ),
        _WallpaperSlider(
          label: switch (isMobileView) {
            true => appLocalizations.wallpaperNavBar,
            false when system.isDesktop =>
              appLocalizations.wallpaperSidebarTitleBar,
            false => appLocalizations.wallpaperSidebar,
          },
          value: bar,
          min: isMobileView ? min : 0,
          text: _percentOf(bar),
          hint: appLocalizations.wallpaperFollow,
          isCustom: custom != null,
          onActive: (isActive) => onPreview(
            isActive && isMobileView ? _WallpaperPreview.navBar : null,
          ),
          onChanged: (value) => _updateProps(
            ref,
            (props) => isMobileView
                ? props.copyWith(navBar: value)
                : props.copyWith(sidebar: value),
          ),
        ),
        if (!isMobileView && custom != null && custom < frame.limit)
          _WallpaperSidebarStyle(props: props),
      ],
    );
  }
}

class _WallpaperSidebarStyle extends ConsumerWidget {
  final WallpaperProps props;

  const _WallpaperSidebarStyle({required this.props});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            appLocalizations.wallpaperSidebarStyle,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          SegmentButtonGroup<WallpaperSidebar>(
            maxWidth: 480,
            options: [
              SegmentOption(
                value: WallpaperSidebar.card,
                label: appLocalizations.wallpaperSidebarCard,
              ),
              SegmentOption(
                value: WallpaperSidebar.fade,
                label: appLocalizations.wallpaperSidebarFade,
              ),
              if (!props.legible)
                SegmentOption(
                  value: WallpaperSidebar.none,
                  label: appLocalizations.none,
                ),
            ],
            selected: props.sidebarLook,
            onSelected: (style) => _updateProps(
              ref,
              (props) => props.copyWith(sidebarStyle: style),
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperPageItem extends ConsumerWidget {
  final WallpaperPage page;

  const _WallpaperPageItem({required this.page});

  IconData get _icon => switch (page) {
    WallpaperPage.dashboard => Icons.home_outlined,
    WallpaperPage.proxyTab => Icons.explore_outlined,
    WallpaperPage.profileTab => Icons.folder_shared_outlined,
    WallpaperPage.toolTab => Icons.construction_outlined,
    WallpaperPage.connections => Icons.cable_rounded,
    WallpaperPage.logs => Icons.adb_rounded,
    WallpaperPage.toolbox => Icons.handyman_outlined,
    WallpaperPage.tools => Icons.speed_rounded,
    WallpaperPage.proxies => Icons.article_outlined,
    WallpaperPage.profiles => Icons.folder_outlined,
    WallpaperPage.settings => Icons.settings_outlined,
    WallpaperPage.editor => Icons.edit_outlined,
  };

  String _titleOf(bool isMobileView) => switch (page) {
    WallpaperPage.dashboard => appLocalizations.dashboard,
    WallpaperPage.proxyTab => appLocalizations.proxies,
    WallpaperPage.profileTab => appLocalizations.profiles,
    WallpaperPage.toolTab =>
      isMobileView ? appLocalizations.navTools : appLocalizations.settings,
    WallpaperPage.connections => appLocalizations.connections,
    WallpaperPage.logs => appLocalizations.logs,
    WallpaperPage.toolbox => appLocalizations.toolbox,
    WallpaperPage.tools => appLocalizations.wallpaperToolPages,
    WallpaperPage.proxies => appLocalizations.wallpaperProxyPages,
    WallpaperPage.profiles => appLocalizations.wallpaperProfilePages,
    WallpaperPage.settings => appLocalizations.wallpaperSettingPages,
    WallpaperPage.editor => appLocalizations.wallpaperEditor,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShown = ref.watch(
      themeSettingProvider.select(
        (state) => !state.wallpaper.hiddenPages.contains(page),
      ),
    );
    return ListItem.switchItem(
      leading: AppIcon(_icon),
      title: Text(_titleOf(ref.watch(isMobileViewProvider))),
      delegate: SwitchDelegate(
        value: isShown,
        onChanged: (value) => _updateProps(
          ref,
          (props) => props.copyWith(
            hiddenPages: value
                ? props.hiddenPages.difference({page})
                : {...props.hiddenPages, page},
          ),
        ),
      ),
    );
  }
}

class _WallpaperShownPages extends ConsumerWidget {
  const _WallpaperShownPages();

  void _open(BuildContext context) {
    showSheet(
      context: context,
      props: const SheetProps(expandable: false),
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.wallpaperShownPages,
        body: generateListView(
          shrinkWrap: true,
          generateSection(
            items: [
              for (final page in WallpaperPage.values)
                _WallpaperPageItem(page: page),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      themeSettingProvider.select(
        (state) =>
            WallpaperPage.values.length - state.wallpaper.hiddenPages.length,
      ),
    );
    final colorScheme = context.colorScheme;
    return ListItem(
      leading: const AppIcon(Icons.layers_outlined),
      title: Text(appLocalizations.wallpaperShownPages),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Text(
            '$count/${WallpaperPage.values.length}',
            style: context.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          AppIcon(
            Icons.chevron_right_rounded,
            size: 20,
            color: colorScheme.onSurfaceVariant.opacity60,
          ),
        ],
      ),
      onTap: () => _open(context),
    );
  }
}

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
    final fallback = ref.watch(
      wallpaperProvider.select((state) => state?.image),
    );
    final colorScheme = context.colorScheme;
    final aspectRatio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
    final size = Size(_height * aspectRatio, _height);
    final decode = _thumbSizeOf(context);
    final files = [
      ?file,
      for (final item in history) ?item.file,
    ].take(3).toList();
    final borderRadius = BorderRadius.circular(6);
    // The number of files is known synchronously, so reserve the trailing
    // area before the directory/path is resolved. Otherwise the row collapses
    // on the first frame and pops open a moment later.
    final stack = files.isEmpty
        ? const SizedBox.shrink()
        : SizedBox(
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
                          fallbackImage: name == file ? fallback : null,
                        ),
                        _ => const SizedBox.expand(),
                      },
                    ),
                  ),
              ],
            ),
          );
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
    final fallback = ref.watch(
      wallpaperProvider.select((state) => state?.image),
    );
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
                fallbackImage: name == file ? fallback : null,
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
  final ui.Image? fallbackImage;

  const _WallpaperThumb({
    super.key,
    required this.thumbs,
    required this.path,
    required this.size,
    this.fallbackImage,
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
    final image = thumbs[widget.path];
    if (image != null) return RawImage(image: image, fit: BoxFit.cover);
    if (!thumbs.contains(widget.path)) {
      // Keep the thumbnail card's size stable from the very first frame:
      // a shrink-wrapped placeholder used to pop the row open once decoded.
      final fallback = widget.fallbackImage;
      if (fallback != null) {
        return RawImage(image: fallback, fit: BoxFit.cover);
      }
      return const SizedBox.expand();
    }
    return Center(
      child: AppIcon(
        Icons.broken_image_outlined,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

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
  final WallpaperPicture picture;
  final Size target;
  final Offset focus;
  final ValueChanged<Offset> onChanged;

  const _WallpaperFocus({
    required this.picture,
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
    final source = widget.picture.sourceSize;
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
                          scrim: colorScheme.scrim.withValues(alpha: 0.5),
                          border: colorScheme.brightness == Brightness.light
                              ? colorScheme.surfaceContainerLowest
                              : colorScheme.onSurface,
                        ),
                        child: RawImage(
                          image: widget.picture.image,
                          fit: BoxFit.fill,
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

class _WallpaperEffects extends StatefulWidget {
  final Map<(double, double), WallpaperPicture> pictures;
  final WallpaperFrame? fallbackFrame;
  final WallpaperEffect selected;
  final Offset focus;
  final bool legible;
  final ValueChanged<WallpaperEffect> onSelected;

  const _WallpaperEffects({
    required this.pictures,
    required this.fallbackFrame,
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
  static const _spacing = 10.0;
  static const _padding = 16.0;

  final Map<
    WallpaperEffect,
    (WallpaperPicture, WallpaperRequest, WallpaperFrame)
  >
  _frames = {};
  ScrollController? _controller;

  /// Compute the selected effect's centered offset before the first frame so
  /// the list never has to jump after it has already been shown.
  void _ensureController(double viewportWidth, double aspectRatio) {
    if (_controller != null) return;
    final width = math.sqrt(_previewArea * aspectRatio);
    final count = WallpaperEffect.values.length;
    final content = 2 * _padding + count * width + (count - 1) * _spacing;
    final max = math.max(0.0, content - viewportWidth);
    final index = WallpaperEffect.values.indexOf(widget.selected);
    final offset =
        (_padding + index * (width + _spacing) + width / 2 - viewportWidth / 2)
            .clamp(0.0, max);
    _controller = ScrollController(initialScrollOffset: offset);
  }

  @override
  void dispose() {
    _controller?.dispose();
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : window.width;
        _ensureController(viewport, aspectRatio);
        return SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(_padding),
            child: Row(
              spacing: _spacing,
              children: [
                for (final effect in WallpaperEffect.values)
                  SizedBox(
                    width: math.sqrt(_previewArea * aspectRatio),
                    child: _WallpaperEffectOption(
                      label: _labelOf(effect),
                      aspectRatio: aspectRatio,
                      frame:
                          _frameOf(effect, window, ratio) ??
                          widget.fallbackFrame,
                      isSelected: effect == widget.selected,
                      onPressed: () => widget.onSelected(effect),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
    final opacity =
        frame?.opacity ?? WallpaperEffect.clear.opacity(colorScheme.brightness);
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
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // The sample layout is always present, so an effect picture
                  // that is still decoding only fills the background instead
                  // of turning an empty card into a populated one.
                  if (frame != null)
                    CustomPaint(painter: WallpaperPainter(frame)),
                  _buildSample(colorScheme, opacity),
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
