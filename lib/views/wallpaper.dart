import 'dart:async';
import 'dart:math' as math;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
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
  bool get isAdjusted => [
    fade,
    blur,
    saturation,
    title,
    opacity,
    sidebar,
    navBar,
    veil,
  ].nonNulls.isNotEmpty;

  WallpaperProps resetLook() => copyWith(
    fade: null,
    blur: null,
    saturation: null,
    title: null,
    opacity: null,
  );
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

  Future<void> _handlePick() async {
    if (_isPicking) return;
    _isPicking = true;
    final size = View.of(context).display.size;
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
    if (!mounted) {
      await cleanWallpapers(keep: globalState.config.themeProps.wallpaper.file);
      return;
    }
    _updateProps(
      ref,
      (props) => props.copyWith(file: name, focusX: 0.5, focusY: 0.5),
    );
    await ref.read(wallpaperProvider.notifier).settle();
    await cleanWallpapers(keep: name);
  }

  void _handleRemove() {
    if (_isPicking) return;
    _updateProps(ref, (_) => const WallpaperProps());
    unawaited(globalState.appController.safeRun(cleanWallpapers));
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
    final (file, isAdjusted) = ref.watch(
      themeSettingProvider.select(
        (state) => (state.wallpaper.file, state.wallpaper.isAdjusted),
      ),
    );
    final veil = ref.watch(wallpaperProvider.select((state) => state?.veil));
    final isMobileView = ref.watch(isMobileViewProvider);
    final isEmpty = file == null || veil == null;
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
                        action: FilledButton.tonalIcon(
                          onPressed: _handlePick,
                          icon: const AppIcon(Icons.add, size: 18),
                          label: Text(appLocalizations.wallpaperPick),
                        ),
                      )
                    : _WallpaperSettings(
                        key: ValueKey(file),
                        file: file,
                        onPreview: _setPreview,
                        onPick: _handlePick,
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
  final ValueChanged<_WallpaperPreview?> onPreview;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _WallpaperSettings({
    super.key,
    required this.file,
    required this.onPreview,
    required this.onPick,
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
    unawaited(_load());
  }

  Future<void> _load() async {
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
        final WallpaperProps(:effect, :focus, :legible, :pages) =
            state.wallpaper;
        return (
          effect,
          focus,
          legible,
          pages.any((page) => page != WallpaperPage.toolbox),
        );
      }),
    );
    final size = wallpaperAreaOf(MediaQuery.sizeOf(context));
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
          _WallpaperPageItem(
            page: WallpaperPage.connections,
            icon: Icons.cable_rounded,
            title: appLocalizations.connections,
          ),
          _WallpaperPageItem(
            page: WallpaperPage.logs,
            icon: Icons.adb_rounded,
            title: appLocalizations.logs,
          ),
          const _WallpaperOtherPages(),
          if (hasVeil) _WallpaperVeilSlider(onPreview: widget.onPreview),
        ],
      ),
      ...generateSection(items: [const _WallpaperLegible()]),
      ...generateSection(
        items: [
          ListItem(
            leading: const AppIcon(Icons.image_outlined),
            title: Text(appLocalizations.wallpaperChange),
            onTap: widget.onPick,
          ),
          ListItem(
            leading: const AppIcon(Icons.delete_outline),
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
    final saturation = props.saturationValue;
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
          text: '${blur.round()}',
          isCustom: props.blur != null,
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(blur: value)),
        ),
        _WallpaperSlider(
          label: appLocalizations.wallpaperSaturation,
          value: saturation,
          max: maxWallpaperSaturation,
          text: _percentOf(saturation),
          isCustom: props.saturation != null,
          onChanged: (value) =>
              _updateProps(ref, (props) => props.copyWith(saturation: value)),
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
  final IconData icon;
  final String title;

  const _WallpaperPageItem({
    required this.page,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShown = ref.watch(
      themeSettingProvider.select(
        (state) => state.wallpaper.pages.contains(page),
      ),
    );
    return ListItem.switchItem(
      leading: AppIcon(icon),
      title: Text(title),
      delegate: SwitchDelegate(
        value: isShown,
        onChanged: (value) => _updateProps(
          ref,
          (props) => props.copyWith(
            pages: value
                ? {...props.pages, page}
                : props.pages.difference({page}),
          ),
        ),
      ),
    );
  }
}

class _WallpaperOtherPages extends ConsumerWidget {
  const _WallpaperOtherPages();

  void _open(BuildContext context) {
    showSheet(
      context: context,
      props: const SheetProps(expandable: false),
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.wallpaperOtherPages,
        body: generateListView(
          shrinkWrap: true,
          generateSection(
            items: [
              for (final page in WallpaperPage.others)
                _WallpaperPageItem(
                  page: page,
                  icon: switch (page) {
                    WallpaperPage.toolbox => Icons.handyman_outlined,
                    WallpaperPage.tools => Icons.speed_rounded,
                    WallpaperPage.proxies => Icons.article_outlined,
                    WallpaperPage.profiles => Icons.folder_outlined,
                    WallpaperPage.editor => Icons.edit_outlined,
                    _ => Icons.settings_outlined,
                  },
                  title: switch (page) {
                    WallpaperPage.toolbox => appLocalizations.toolbox,
                    WallpaperPage.tools => appLocalizations.wallpaperToolPages,
                    WallpaperPage.proxies =>
                      appLocalizations.wallpaperProxyPages,
                    WallpaperPage.profiles =>
                      appLocalizations.wallpaperProfilePages,
                    WallpaperPage.editor => appLocalizations.wallpaperEditor,
                    _ => appLocalizations.wallpaperSettingPages,
                  },
                ),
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
            WallpaperPage.others.where(state.wallpaper.pages.contains).length,
      ),
    );
    final colorScheme = context.colorScheme;
    return ListItem(
      leading: const AppIcon(Icons.layers_outlined),
      title: Text(appLocalizations.wallpaperOtherPages),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Text(
            '$count/${WallpaperPage.others.length}',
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
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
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
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: colorScheme.primary,
              inactiveTrackColor: colorScheme.primary.withValues(alpha: 0.2),
              thumbColor: colorScheme.primary,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 10,
                elevation: 0,
                pressedElevation: 0,
              ),
              trackShape: const RoundedRectSliderTrackShape(),
            ),
            child: Slider(
              padding: EdgeInsets.zero,
              min: min,
              max: max,
              value: value.clamp(min, max),
              onChanged: onChanged,
              onChangeStart: (_) => onActive?.call(true),
              onChangeEnd: (_) => onActive?.call(false),
            ),
          ),
        ],
      ),
    );
  }
}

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selected = _selectedKey.currentContext;
      if (selected != null) Scrollable.ensureVisible(selected, alignment: 0.5);
    });
  }

  WallpaperFrame? _frameOf(WallpaperEffect effect, Size window, double ratio) {
    final picture = widget.pictures[(effect.blur, effect.saturation)];
    if (picture == null) return null;
    return layoutWallpaper(picture, (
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
    ));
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
