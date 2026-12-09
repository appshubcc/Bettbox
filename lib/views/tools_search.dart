part of 'tools.dart';

extension _ToolsSearchItems on _ToolViewState {
  List<_SearchItem> _buildSearchItems(List<NavigationItem> moreItems) {
    final items = <_SearchItem>[];
    final settingsCategory = appLocalizations.settings;
    final configCategory = '$settingsCategory/${appLocalizations.basicConfig}';
    final themeCategory = '$settingsCategory/${appLocalizations.theme}';
    final backupCategory =
        '$settingsCategory/${appLocalizations.backupAndRecovery}';
    final appCategory = '$settingsCategory/${appLocalizations.application}';
    final otherCategory = appLocalizations.other;
    final otherSettingsCategory =
        '$settingsCategory/${appLocalizations.otherSettings}';

    for (final item in moreItems) {
      items.add(
        _SearchItem(
          title: Intl.message(item.label.name),
          subtitle: item.description != null
              ? Intl.message(item.description!)
              : null,
          category: appLocalizations.more,
          leading: item.icon,
          onTap: (context, _) => _pushPage(
            context,
            Intl.message(item.label.name),
            _buildNavigationPage(item),
          ),
        ),
      );
    }

    items.addAll([
      _SearchItem(
        title: appLocalizations.language,
        subtitle: appLocalizations.language,
        category: settingsCategory,
        leading: const AppIcon(Icons.language_outlined),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.language, const _LocaleItem()),
      ),
      _SearchItem(
        title: appLocalizations.theme,
        subtitle: appLocalizations.themeDesc,
        category: settingsCategory,
        leading: const AppIcon(Icons.style_outlined),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.backupAndRecovery,
        subtitle: appLocalizations.backupAndRecoveryDesc,
        category: settingsCategory,
        leading: const AppIcon(Icons.cloud_sync_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.hotkeyManagement,
          subtitle: appLocalizations.hotkeyManagementDesc,
          category: settingsCategory,
          leading: const AppIcon(Icons.keyboard_outlined),
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.hotkeyManagement,
            const HotKeyView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.loopback,
          subtitle: appLocalizations.loopbackDesc,
          category: settingsCategory,
          leading: const AppIcon(Icons.lock_outlined),
          onTap: (context, _) {
            windows?.runas(
              '"${join(dirname(Platform.resolvedExecutable), "WindowsLoopbackManager.exe")}"',
              '',
              showWindow: true,
            );
          },
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.accessControl,
          subtitle: appLocalizations.accessControlDesc,
          category: settingsCategory,
          leading: const AppIcon(Icons.view_list_outlined),
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.appAccessControl,
            const AccessView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.basicConfig,
        subtitle: appLocalizations.basicConfigDesc,
        category: settingsCategory,
        leading: const AppIcon(Icons.developer_board_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.basicConfig,
          const ConfigView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.otherSettings,
        subtitle: appLocalizations.otherSettingsDesc,
        category: settingsCategory,
        leading: const AppIcon(Icons.auto_fix_high_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.application,
        subtitle: appLocalizations.applicationDesc,
        category: settingsCategory,
        leading: const AppIcon(Icons.settings_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disclaimer,
        category: otherCategory,
        leading: const AppIcon(Icons.gavel_outlined),
        onTap: (context, _) =>
            unawaited(globalState.appController.openDisclaimer()),
      ),
      _SearchItem(
        title: appLocalizations.about,
        category: otherCategory,
        leading: const AppIcon(Icons.info_outline),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.about, const AboutView()),
      ),
      _SearchItem(
        title: appLocalizations.developerMode,
        category: otherCategory,
        leading: const AppIcon(Icons.developer_board_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.developerMode,
          const DeveloperView(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.themeMode,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.themeColor,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.harmonyFont,
        subtitle: appLocalizations.harmonyFontDesc,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      if (isWallpaperSupported)
        _SearchItem(
          title: appLocalizations.wallpaper,
          subtitle: appLocalizations.wallpaperDesc,
          category: themeCategory,
          onTap: (context, _) => BaseNavigator.push(
            context,
            const WallpaperView(),
            isSolid: false,
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.trayIconInvert,
          subtitle: appLocalizations.trayIconInvertDesc,
          category: themeCategory,
          onTap: (context, _) =>
              _pushPage(context, appLocalizations.theme, const ThemeView()),
        ),
      _SearchItem(
        title: appLocalizations.textScale,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.remote,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.local,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.recoveryStrategy,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.autoLaunch,
        subtitle: appLocalizations.autoLaunchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.silentLaunch,
          subtitle: appLocalizations.silentLaunchDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.autoRun,
        subtitle: appLocalizations.autoRunDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.exclude,
          subtitle: appLocalizations.excludeDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isDesktop && (system.isWindows || system.isLinux))
        _SearchItem(
          title: appLocalizations.alwaysShowTitleBar,
          subtitle: appLocalizations.alwaysShowTitleBarDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isMacOS)
        _SearchItem(
          title: appLocalizations.keepDockIcon,
          subtitle: appLocalizations.keepDockIconDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.showStartSwitch,
        subtitle: appLocalizations.showStartSwitchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.sidebarFlyout,
          subtitle: appLocalizations.sidebarFlyoutDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.navBarHapticFeedback,
          subtitle: appLocalizations.navBarHapticFeedbackDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.autoCloseConnections,
          subtitle: appLocalizations.autoCloseConnectionsDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.onlyStatisticsProxy,
        subtitle: appLocalizations.onlyStatisticsProxyDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.autoCheckUpdate,
        subtitle: appLocalizations.autoCheckUpdateDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      if (appUpdater.isSupported)
        _SearchItem(
          title: appLocalizations.autoDownloadUpdate,
          subtitle: appLocalizations.autoDownloadUpdateDesc,
          category: appCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.application,
            const ApplicationSettingView(),
          ),
        ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.smartAutoStop,
        subtitle: appLocalizations.smartAutoStopDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.networkMatch,
        subtitle: appLocalizations.networkMatchHint,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.dozeSuspend,
          subtitle: appLocalizations.dozeSuspendDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.quickResponse,
          subtitle: appLocalizations.quickResponseDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.storeFix,
          subtitle: appLocalizations.storeFixDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.loopbackProtection,
        subtitle: appLocalizations.loopbackProtectionDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disableQuic,
        subtitle: appLocalizations.disableQuicDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disableQuicBypassDirect,
        subtitle: appLocalizations.disableQuicBypassDirectDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.notificationHighPriority,
          subtitle: appLocalizations.notificationHighPriorityDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.networkSpeedNotification,
          subtitle: appLocalizations.networkSpeedNotificationDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (!system.isAndroid)
        _SearchItem(
          title: appLocalizations.trayEnhancement,
          subtitle: appLocalizations.trayEnhancementDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isMacOS)
        _SearchItem(
          title: appLocalizations.enableTraySpeed,
          subtitle: appLocalizations.enableTraySpeedDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.highPriority,
          subtitle: appLocalizations.highPriorityDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.networkFix,
          subtitle: appLocalizations.networkFixDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.batteryOptimization,
          subtitle: appLocalizations.batteryOptimizationDesc,
          category: otherSettingsCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.otherSettings,
            const OtherSettingView(),
          ),
        ),
    ]);

    final generalCategory = '$configCategory/${appLocalizations.general}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.logLevel,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: 'UA',
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.keepAliveIntervalDesc,
        subtitle: appLocalizations.interval,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.testUrl,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.port,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: 'IPv6',
        subtitle: appLocalizations.ipv6Desc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.allowLan,
        subtitle: appLocalizations.allowLanDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.unifiedDelay,
        subtitle: appLocalizations.unifiedDelayDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.findProcessMode,
        subtitle: appLocalizations.findProcessModeDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.tcpConcurrent,
        subtitle: appLocalizations.tcpConcurrentDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.externalController,
        subtitle: appLocalizations.externalControllerDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.controlSecret,
        subtitle: appLocalizations.controlSecretDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
    ]);

    final networkCategory = '$configCategory/${appLocalizations.network}';
    items.addAll([
      _SearchItem(
        title: 'VPN',
        subtitle: appLocalizations.vpnEnableDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.allowBypass,
        subtitle: appLocalizations.allowBypassDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.systemProxy,
          subtitle: appLocalizations.systemProxyDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.bypassDomain,
          subtitle: appLocalizations.bypassDomainDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.tun,
          subtitle: appLocalizations.tunDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (!system.isAndroid)
        _SearchItem(
          title: appLocalizations.strictRoute,
          subtitle: appLocalizations.strictRouteDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.icmpForwarding,
        subtitle: appLocalizations.icmpForwardingDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.dnsHijack,
          subtitle: appLocalizations.dnsHijackDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.endpointIndependentNat,
        subtitle: appLocalizations.endpointIndependentNatDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.networkInterface,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      if (AppIdentity.isStandard)
        _SearchItem(
          title: appLocalizations.stackMode,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            const NetworkListView(),
          ),
        ),
      _SearchItem(
        title: 'MTU',
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.bypassPrivateRoute,
        subtitle: appLocalizations.bypassPrivateRouteDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
    ]);

    final dnsCategory = '$configCategory/DNS';
    items.addAll([
      _SearchItem(
        title: appLocalizations.dnsTrace,
        subtitle: appLocalizations.dnsTraceDesc,
        category: dnsCategory,
        onTap: (context, _) => showDnsTrace(context),
      ),
      for (final (title, subtitle) in <(String, String?)>[
        (appLocalizations.overrideDns, appLocalizations.overrideDnsDesc),
        (appLocalizations.nodeDns, appLocalizations.nodeDnsDesc),
        (appLocalizations.status, appLocalizations.statusDesc),
        (appLocalizations.listen, null),
        (appLocalizations.cacheAlgorithm, null),
        (appLocalizations.useHosts, null),
        (appLocalizations.useSystemHosts, null),
        ('IPv6', null),
        (appLocalizations.respectRules, appLocalizations.respectRulesDesc),
        ('PreferH3', appLocalizations.preferH3Desc),
        (appLocalizations.dnsMode, null),
        (appLocalizations.fakeipRange, null),
        (appLocalizations.fakeipRangeV6, null),
        (appLocalizations.fakeIpFilterMode, null),
        (appLocalizations.fakeipFilter, null),
        (appLocalizations.fakeipTtl, null),
        (
          appLocalizations.defaultNameserver,
          appLocalizations.defaultNameserverDesc,
        ),
        (
          appLocalizations.nameserverPolicy,
          appLocalizations.nameserverPolicyDesc,
        ),
        (appLocalizations.nameserver, appLocalizations.nameserverDesc),
        (appLocalizations.fallback, appLocalizations.fallbackDesc),
        (
          appLocalizations.proxyNameserver,
          appLocalizations.proxyNameserverDesc,
        ),
        (
          appLocalizations.directNameserver,
          appLocalizations.directNameserverDesc,
        ),
        (appLocalizations.directNameserverFollowPolicy, null),
        ('Geoip', null),
        (appLocalizations.geoipCode, null),
        (
          appLocalizations.fallbackConcurrent,
          appLocalizations.fallbackConcurrentDesc,
        ),
        (appLocalizations.ipcidr, null),
      ])
        _SearchItem(
          title: title,
          subtitle: subtitle,
          category: dnsCategory,
          onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
        ),
    ]);

    final ntpCategory = '$configCategory/NTP';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideNtp,
        subtitle: appLocalizations.overrideNtpDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpStatus,
        subtitle: appLocalizations.ntpStatusDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.writeToSystem,
        subtitle: appLocalizations.writeToSystemDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpServer,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpPort,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpInterval,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
    ]);

    items.add(
      _SearchItem(
        title: 'Hosts',
        subtitle: appLocalizations.hostsDesc,
        category: '$configCategory/Hosts',
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.basicConfig,
          const ConfigView(),
        ),
      ),
    );

    final snifferCategory = '$configCategory/${appLocalizations.sniffer}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideSniffer,
        subtitle: appLocalizations.overrideSnifferDesc,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.snifferStatus,
        subtitle: appLocalizations.snifferStatusDesc,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.forceDnsMapping,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.parsePureIp,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.overrideDestination,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.httpPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.tlsPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.forceDomain,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipDomain,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipSrcAddress,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipDstAddress,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
    ]);

    items.add(
      _SearchItem(
        title: appLocalizations.tunnel,
        subtitle: appLocalizations.tunnelDesc,
        category: '$configCategory/${appLocalizations.tunnel}',
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.tunnel, const TunnelListView()),
      ),
    );

    final experimentalCategory =
        '$configCategory/${appLocalizations.experimental}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideExperimental,
        subtitle: appLocalizations.overrideExperimentalDesc,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicGoDisableGso,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicGoDisableEcn,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.dialerIp4pConvert,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
    ]);

    return items;
  }
}
