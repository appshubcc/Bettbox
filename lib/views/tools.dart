import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/about.dart';
import 'package:bett_box/views/access.dart';
import 'package:bett_box/views/application_setting.dart';
import 'package:bett_box/views/config/config.dart';
import 'package:bett_box/views/config/experimental.dart';
import 'package:bett_box/views/config/general.dart';
import 'package:bett_box/views/config/network.dart';
import 'package:bett_box/views/config/dns.dart';
import 'package:bett_box/views/config/ntp.dart';
import 'package:bett_box/views/config/sniffer.dart';
import 'package:bett_box/views/config/tunnel.dart';
import 'package:bett_box/views/connection/connections.dart';
import 'package:bett_box/views/hotkey.dart';
import 'package:bett_box/views/logs.dart';
import 'package:bett_box/views/other_setting.dart';
import 'package:bett_box/views/profiles/scripts.dart';
import 'package:bett_box/views/resources.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'backup_and_recovery.dart';
import 'developer.dart';
import 'theme.dart';
import 'wallpaper.dart';
import 'webdav_sync.dart';

part 'tools_search.dart';

class _SearchItem {
  final String title;
  final String? subtitle;
  final String category;
  final Widget? leading;
  final void Function(BuildContext context, WidgetRef ref) onTap;

  const _SearchItem({
    required this.title,
    this.subtitle,
    required this.category,
    this.leading,
    required this.onTap,
  });
}

class ToolsShortcut {
  final Widget icon;
  final String title;
  final String? subtitle;
  final WidgetBuilder? builder;
  final VoidCallback? onTap;
  final bool wrap;

  const ToolsShortcut({
    required this.icon,
    required this.title,
    this.subtitle,
    this.builder,
    this.onTap,
    this.wrap = true,
  });

  void open(BuildContext context) {
    final builder = this.builder;
    if (builder == null) {
      onTap?.call();
      return;
    }
    showExtend(
      context,
      props: const ExtendProps(forceFull: true),
      builder: (_, type) {
        final child = builder(context);
        return wrap
            ? AdaptiveSheetScaffold(type: type, title: title, body: child)
            : child;
      },
    );
  }
}

List<ToolsShortcut> getToolsShortcuts(
  List<NavigationItem> moreItems,
  List<SidebarFlyoutEntry> entries,
) {
  ToolsShortcut? buildNavigationShortcut(PageLabel label) {
    final item = moreItems.where((item) => item.label == label).firstOrNull;
    if (item == null) {
      return null;
    }
    return ToolsShortcut(
      icon: item.icon,
      title: Intl.message(item.label.name),
      subtitle: switch (item.description) {
        final description? => Intl.message(description),
        null => null,
      },
      builder: item.builder,
      wrap: false,
    );
  }

  return [
    for (final entry in SidebarFlyoutEntry.supportedValues)
      if (entries.contains(entry))
        ?switch (entry) {
          SidebarFlyoutEntry.resources => ToolsShortcut(
            icon: const AppIcon(Icons.storage_outlined),
            title: appLocalizations.resources,
            subtitle: appLocalizations.resourcesDesc,
            builder: (_) => const ResourcesView(),
            wrap: false,
          ),
          SidebarFlyoutEntry.script => ToolsShortcut(
            icon: const AppIcon(Icons.terminal_outlined),
            title: appLocalizations.script,
            subtitle: appLocalizations.scriptDesc,
            builder: (_) => const ScriptsView(),
            wrap: false,
          ),
          SidebarFlyoutEntry.toolbox => buildNavigationShortcut(
            PageLabel.toolbox,
          ),
          SidebarFlyoutEntry.theme => ToolsShortcut(
            icon: const AppIcon(Icons.style_outlined),
            title: appLocalizations.theme,
            subtitle: appLocalizations.themeDesc,
            builder: (_) => const ThemeView(),
          ),
          SidebarFlyoutEntry.backupAndRecovery => ToolsShortcut(
            icon: const AppIcon(Icons.cloud_sync_outlined),
            title: appLocalizations.backupAndRecovery,
            subtitle: appLocalizations.backupAndRecoveryDesc,
            builder: (_) => const BackupAndRecovery(),
          ),
          SidebarFlyoutEntry.hotkeyManagement => ToolsShortcut(
            icon: const AppIcon(Icons.keyboard_outlined),
            title: appLocalizations.hotkeyManagement,
            subtitle: appLocalizations.hotkeyManagementDesc,
            builder: (_) => const HotKeyView(),
          ),
          SidebarFlyoutEntry.loopback => ToolsShortcut(
            icon: const AppIcon(Icons.lock_outlined),
            title: appLocalizations.loopback,
            subtitle: appLocalizations.loopbackDesc,
            onTap: () {
              windows?.openLoopbackManager();
            },
          ),
          SidebarFlyoutEntry.basicConfig => ToolsShortcut(
            icon: const AppIcon(Icons.developer_board_outlined),
            title: appLocalizations.basicConfig,
            subtitle: appLocalizations.basicConfigDesc,
            builder: (_) => const ConfigView(),
          ),
          SidebarFlyoutEntry.otherSettings => ToolsShortcut(
            icon: const AppIcon(Icons.auto_fix_high_outlined),
            title: appLocalizations.otherSettings,
            subtitle: appLocalizations.otherSettingsDesc,
            builder: (_) => const OtherSettingView(),
          ),
          SidebarFlyoutEntry.application => ToolsShortcut(
            icon: const AppIcon(Icons.settings_outlined),
            title: appLocalizations.application,
            subtitle: appLocalizations.applicationDesc,
            builder: (_) => const ApplicationSettingView(),
          ),
          SidebarFlyoutEntry.about => ToolsShortcut(
            icon: const AppIcon(Icons.info_outline),
            title: appLocalizations.about,
            builder: (_) => const AboutView(),
          ),
        },
  ];
}

class ToolsView extends ConsumerStatefulWidget {
  const ToolsView({super.key});

  @override
  ConsumerState<ToolsView> createState() => _ToolViewState();
}

class _ToolViewState extends ConsumerState<ToolsView> {
  Widget _buildNavigationPage(NavigationItem navigationItem) {
    if (navigationItem.label == PageLabel.connections) {
      return const ConnectionsView(respectCurrentPage: false);
    }
    if (navigationItem.label == PageLabel.logs) {
      return const LogsView(respectCurrentPage: false);
    }
    return navigationItem.builder(context);
  }

  Widget _buildNavigationMenuItem(NavigationItem navigationItem) {
    return ListItem.next(
      leading: navigationItem.icon,
      title: Text(Intl.message(navigationItem.label.name)),
      subtitle: navigationItem.description != null
          ? Text(Intl.message(navigationItem.description!))
          : null,
      delegate: NextDelegate(
        title: Intl.message(navigationItem.label.name),
        builder: (_) => _buildNavigationPage(navigationItem),
        wrap: false,
      ),
    );
  }

  Widget _buildModernSection(
    BuildContext context, {
    String? title,
    required List<Widget> items,
  }) {
    return SectionContainer(title: title, items: items);
  }

  String _query = '';
  List<_SearchItem>? _cachedSearchItems;
  String _cachedMoreItemsKey = '';
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchTimer?.cancel();
    if (query.isEmpty) {
      if (_query.isNotEmpty || _cachedSearchItems != null) {
        setState(() {
          _query = '';
          _cachedSearchItems = null;
          _cachedMoreItemsKey = '';
        });
      }
      return;
    }
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _query = query.toLowerCase();
      });
    });
  }

  String _moreItemsKey(List<NavigationItem> items) {
    return items
        .map((item) => '${item.label.name}\x00${item.description ?? ''}')
        .join('\x01');
  }

  List<_SearchItem> _getSearchItems(List<NavigationItem> moreItems) {
    if (_query.isEmpty) {
      return const [];
    }
    final key = '${Intl.getCurrentLocale()}\x00${_moreItemsKey(moreItems)}';
    if (_cachedSearchItems != null && _cachedMoreItemsKey == key) {
      return _cachedSearchItems!;
    }
    _cachedMoreItemsKey = key;
    _cachedSearchItems = _buildSearchItems(moreItems);
    return _cachedSearchItems!;
  }

  void _pushPage(
    BuildContext context,
    String title,
    Widget page, {
    bool forceFull = false,
  }) {
    showExtend(
      context,
      props: ExtendProps(forceFull: forceFull),
      builder: (_, type) =>
          AdaptiveSheetScaffold(type: type, title: title, body: page),
    );
  }

  List<Widget> _buildSearchResults(List<_SearchItem> items) {
    final query = _query.toLowerCase();
    final filtered = items.where((item) {
      return item.title.toLowerCase().contains(query) ||
          (item.subtitle?.toLowerCase().contains(query) ?? false) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    if (filtered.isEmpty) {
      return [Center(child: NullStatus(label: appLocalizations.noData))];
    }

    final groups = <String, List<_SearchItem>>{};
    for (final item in filtered) {
      groups.putIfAbsent(item.category, () => []).add(item);
    }

    final sections = <Widget>[];
    for (final entry in groups.entries) {
      sections.add(
        _buildModernSection(
          context,
          title: entry.key,
          items: entry.value
              .map(
                (item) => ListItem(
                  leading: item.leading,
                  title: Text(item.title),
                  subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
                  disableSplash: true,
                  onTap: () => item.onTap(context, ref),
                ),
              )
              .toList(),
        ),
      );
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final vm2 = ref.watch(
      appSettingProvider.select(
        (state) => (a: state.locale, b: state.developerMode),
      ),
    );
    final isMobileView = ref.watch(isMobileViewProvider);
    final moreItems = ref.watch(
      moreToolsSelectorStateProvider.select((state) => state.navigationItems),
    );
    final logsItem = isMobileView && !globalState.isAndroidTV
        ? moreItems.where((item) => item.label == PageLabel.logs).firstOrNull
        : null;
    final searchItems = _getSearchItems(moreItems);
    final searchResults = _query.isEmpty
        ? const <Widget>[]
        : _buildSearchResults(searchItems);

    final items = [
      Consumer(
        builder: (_, ref, _) {
          final state = ref.watch(moreToolsSelectorStateProvider);
          final navigationItems = state.navigationItems
              .where((item) => logsItem == null || item.label != logsItem.label)
              .toList();
          if (navigationItems.isEmpty) {
            return Container();
          }
          return _buildModernSection(
            context,
            items: navigationItems
                .map((item) => _buildNavigationMenuItem(item))
                .toList(),
          );
        },
      ),
      _buildModernSection(
        context,
        title: appLocalizations.settings,
        items: [
          _LocaleItem(),
          _ThemeItem(),
          _BackupItem(),
          _DeviceSyncItem(),
          if (system.isDesktop) _HotkeyItem(),
          if (system.isWindows) _LoopbackItem(),
          if (system.isAndroid) _AccessItem(),
          _ConfigItem(),
          _OtherSettingItem(),
          _SettingItem(),
        ],
      ),
      _buildModernSection(
        context,
        title: appLocalizations.other,
        items: [_DisclaimerItem(), if (vm2.b) _DeveloperItem(), _InfoItem()],
      ),
    ];

    return CommonScaffold(
      title: isMobileView ? appLocalizations.tools : appLocalizations.settings,
      searchState: AppBarSearchState(onSearch: _onSearchChanged),
      actions: [
        if (logsItem != null)
          IconButton(
            onPressed: () => showExtend(
              context,
              props: const ExtendProps(forceFull: true),
              builder: (_, _) => _buildNavigationPage(logsItem),
            ),
            icon: logsItem.icon,
            tooltip: Intl.message(logsItem.label.name),
          ),
      ],
      body: ScrollEdgeRise(
        builder: (context, rise) => ListView.builder(
          key: _query.isEmpty ? toolsStoreKey : null,
          itemCount: _query.isEmpty ? items.length : searchResults.length,
          itemBuilder: (_, index) {
            return _query.isEmpty ? items[index] : searchResults[index];
          },
          padding: EdgeInsets.only(
            bottom:
                20.0 +
                (isMobileView ? getFloatingBottomBarReserveHeight(context) : 0),
            top: 8 + rise,
          ),
        ),
      ),
    );
  }
}

class _LocaleItem extends ConsumerWidget implements HasLeadingWidget {
  const _LocaleItem();

  @override
  bool get hasLeading => true;

  static final List<Locale> _localeOptions = _getOrderedLocales();
  static const Map<String, String> _nativeLocaleNames = {
    'zh_CN': '简体中文',
    'zh_TC': '繁體中文',
    'en': 'English',
    'ru': 'Русский',
    'fa': 'فارسی',
    'ja': '日本語',
    'ko': '한국어',
  };

  static List<Locale> _getOrderedLocales() {
    final priority = ['zh_CN', 'zh_TC', 'en', 'ru', 'fa', 'ja', 'ko'];
    final locales = List<Locale>.from(
      AppLocalizations.delegate.supportedLocales,
    );
    locales.sort((a, b) {
      final aKey = a.toString();
      final bKey = b.toString();
      final aIndex = priority.indexOf(aKey);
      final bIndex = priority.indexOf(bKey);
      if (aIndex != -1 && bIndex != -1) return aIndex.compareTo(bIndex);
      if (aIndex != -1) return -1;
      if (bIndex != -1) return 1;
      return aKey.compareTo(bKey);
    });
    return locales;
  }

  String _getLocaleString(Locale locale) {
    return _nativeLocaleNames[locale.toString()] ?? locale.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    final currentLocale =
        utils.getLocaleForString(locale) ?? utils.getSystemLocale();
    return ListItem<Locale>.options(
      leading: const AppIcon(Icons.language_outlined),
      title: Text(appLocalizations.language),
      subtitle: Text(_getLocaleString(currentLocale)),
      delegate: OptionsDelegate(
        title: appLocalizations.language,
        options: _localeOptions,
        onChanged: (Locale? locale) {
          if (locale == null) return;
          ref
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(locale: locale.toString()),
              );
        },
        textBuilder: (locale) => _getLocaleString(locale),
        value: currentLocale,
      ),
    );
  }
}

abstract class _ToolsItem extends StatelessWidget implements HasLeadingWidget {
  const _ToolsItem();

  @override
  bool get hasLeading => true;
}

class _ThemeItem extends _ToolsItem {
  const _ThemeItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.style_outlined),
      title: Text(appLocalizations.theme),
      subtitle: Text(appLocalizations.themeDesc),
      delegate: NextDelegate(
        title: appLocalizations.theme,
        builder: (_) => const ThemeView(),
      ),
    );
  }
}

class _BackupItem extends _ToolsItem {
  const _BackupItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.cloud_sync_outlined),
      title: Text(appLocalizations.backupAndRecovery),
      subtitle: Text(appLocalizations.backupAndRecoveryDesc),
      delegate: NextDelegate(
        title: appLocalizations.backupAndRecovery,
        builder: (_) => const BackupAndRecovery(),
      ),
    );
  }
}

class _DeviceSyncItem extends _ToolsItem {
  const _DeviceSyncItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.devices_outlined),
      title: Text(appLocalizations.deviceSync),
      subtitle: Text(appLocalizations.deviceSyncDesc),
      delegate: NextDelegate(
        title: appLocalizations.deviceSync,
        builder: (_) =>
            WebDavSyncPage(sync: globalState.appController.deviceSync),
      ),
    );
  }
}

class _HotkeyItem extends _ToolsItem {
  const _HotkeyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.keyboard_outlined),
      title: Text(appLocalizations.hotkeyManagement),
      subtitle: Text(appLocalizations.hotkeyManagementDesc),
      delegate: NextDelegate(
        title: appLocalizations.hotkeyManagement,
        builder: (_) => const HotKeyView(),
      ),
    );
  }
}

class _LoopbackItem extends _ToolsItem {
  const _LoopbackItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const AppIcon(Icons.lock_outlined),
      title: Text(appLocalizations.loopback),
      subtitle: Text(appLocalizations.loopbackDesc),
      onTap: () {
        windows?.openLoopbackManager();
      },
    );
  }
}

class _AccessItem extends _ToolsItem {
  const _AccessItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.view_list_outlined),
      title: Text(appLocalizations.accessControl),
      subtitle: Text(appLocalizations.accessControlDesc),
      delegate: NextDelegate(
        title: appLocalizations.appAccessControl,
        builder: (_) => const AccessView(),
      ),
    );
  }
}

class _ConfigItem extends _ToolsItem {
  const _ConfigItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.developer_board_outlined),
      title: Text(appLocalizations.basicConfig),
      subtitle: Text(appLocalizations.basicConfigDesc),
      delegate: NextDelegate(
        title: appLocalizations.basicConfig,
        builder: (_) => const ConfigView(),
      ),
    );
  }
}

class _OtherSettingItem extends _ToolsItem {
  const _OtherSettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.auto_fix_high_outlined),
      title: Text(appLocalizations.otherSettings),
      subtitle: Text(appLocalizations.otherSettingsDesc),
      delegate: NextDelegate(
        title: appLocalizations.otherSettings,
        builder: (_) => const OtherSettingView(),
      ),
    );
  }
}

class _SettingItem extends _ToolsItem {
  const _SettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.settings_outlined),
      title: Text(appLocalizations.application),
      subtitle: Text(appLocalizations.applicationDesc),
      delegate: NextDelegate(
        title: appLocalizations.application,
        builder: (_) => const ApplicationSettingView(),
      ),
    );
  }
}

class _DisclaimerItem extends _ToolsItem {
  const _DisclaimerItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const AppIcon(Icons.gavel_outlined),
      title: Text(appLocalizations.disclaimer),
      onTap: () => unawaited(globalState.appController.openDisclaimer()),
    );
  }
}

class _InfoItem extends _ToolsItem {
  const _InfoItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.info_outline),
      title: Text(appLocalizations.about),
      delegate: NextDelegate(
        title: appLocalizations.about,
        builder: (_) => const AboutView(),
      ),
    );
  }
}

class _DeveloperItem extends _ToolsItem {
  const _DeveloperItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const AppIcon(Icons.developer_board_outlined),
      title: Text(appLocalizations.developerMode),
      delegate: NextDelegate(
        title: appLocalizations.developerMode,
        builder: (_) => const DeveloperView(),
      ),
    );
  }
}
