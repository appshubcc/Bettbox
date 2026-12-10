part of '../wallpaper.dart';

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
