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

part 'wallpaper/controls.dart';
part 'wallpaper/gallery.dart';
part 'wallpaper/sliders.dart';
part 'wallpaper/effects.dart';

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

class WallpaperView extends ConsumerStatefulWidget {
  const WallpaperView({super.key});

  @override
  ConsumerState<WallpaperView> createState() => _WallpaperViewState();
}

class _WallpaperViewState extends ConsumerState<WallpaperView> {
  _WallpaperPreview? _preview;
  bool _isPicking = false;
  String? _directory;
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
    if (!mounted) return;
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
      confirmText: appLocalizations.delete,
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
  static const _previewArea = 512 * 512;
  static const _fullFraction = 0.97;

  final Map<(double, double), WallpaperPicture> _pictures = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() => unawaited(_load()));
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    final path = join(await appPath.wallpaperPath, widget.file);
    if (!mounted) return;
    final ratio = wallpaperAreaOf(MediaQuery.sizeOf(context)).aspectRatio;
    final bounds = Size(
      math.sqrt(_previewArea * ratio),
      math.sqrt(_previewArea / ratio),
    );
    try {
      for (final effect in WallpaperEffect.values) {
        final key = (effect.blur, effect.saturation);
        if (_pictures.containsKey(key)) continue;
        final picture = await prepareWallpaper((
          path: path,
          blur: effect.blur,
          saturation: effect.saturation,
          bounds: bounds,
          crop: false,
          focus: const Offset(0.5, 0.5),
        ));
        if (!mounted) {
          picture.image.dispose();
          return;
        }
        setState(() => _pictures[key] = picture);
      }
    } catch (e) {
      commonPrint.warn('Render wallpaper preview failed: $e');
    }
  }

  @override
  void dispose() {
    for (final picture in _pictures.values) {
      picture.image.dispose();
    }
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
    final source =
        _pictures[(
          WallpaperEffect.clear.blur,
          WallpaperEffect.clear.saturation,
        )];
    ref.watch(wallpaperProvider.select((frame) => frame?.image));
    final applied = ref
        .read(wallpaperProvider.notifier)
        .sourceSizeOf(widget.file);
    final hasSource = applied != null || source != null;
    final sourceSize = applied ?? source?.sourceSize ?? size;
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
      if (hasSource && fraction < _fullFraction)
        ...generateSection(
          title: appLocalizations.wallpaperFocus,
          items: [
            _WallpaperFocus(
              source: sourceSize,
              image: source?.image,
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
