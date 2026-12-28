// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettingProps _$AppSettingPropsFromJson(
  Map<String, dynamic> json,
) => _AppSettingProps(
  locale: json['locale'] as String?,
  dashboardWidgets: json['dashboardWidgets'] == null
      ? defaultDashboardWidgets
      : dashboardWidgetsSafeFromJson(json['dashboardWidgets'] as List?),
  mobileDashboardWidgets: json['mobileDashboardWidgets'] == null
      ? defaultAndroidDashboardWidgets
      : mobileDashboardWidgetsSafeFromJson(
          json['mobileDashboardWidgets'] as List?,
        ),
  desktopDashboardWidgets: json['desktopDashboardWidgets'] == null
      ? defaultDashboardWidgets
      : desktopDashboardWidgetsSafeFromJson(
          json['desktopDashboardWidgets'] as List?,
        ),
  pinnedMediaPlatforms: json['pinnedMediaPlatforms'] == null
      ? defaultPinnedMediaPlatforms
      : pinnedMediaPlatformsSafeFromJson(json['pinnedMediaPlatforms'] as List?),
  mediaUnlockMoreStreamingPlatforms:
      json['mediaUnlockMoreStreamingPlatforms'] as bool? ?? false,
  mediaUnlockExtraDetails: json['mediaUnlockExtraDetails'] as bool? ?? false,
  mediaUnlockRefreshOnNodeChange:
      json['mediaUnlockRefreshOnNodeChange'] as bool? ?? true,
  mediaUnlockColorfulIcons: json['mediaUnlockColorfulIcons'] as bool? ?? true,
  mediaUnlockRefreshByCategory:
      json['mediaUnlockRefreshByCategory'] as bool? ?? true,
  onlyStatisticsProxy: json['onlyStatisticsProxy'] as bool? ?? true,
  autoLaunch: json['autoLaunch'] as bool? ?? false,
  silentLaunch: json['silentLaunch'] as bool? ?? false,
  smartDelayLaunch: json['smartDelayLaunch'] as bool? ?? false,
  autoRun: json['autoRun'] as bool? ?? false,
  openLogs: json['openLogs'] as bool? ?? true,
  closeConnections: json['closeConnections'] as bool? ?? true,
  logAiSearch: json['logAiSearch'] as bool? ?? true,
  testUrl: json['testUrl'] as String? ?? defaultTestUrl,
  overrideTestUrl: json['overrideTestUrl'] as bool? ?? false,
  showStartSwitch: json['showStartSwitch'] as bool? ?? true,
  startSwitchStyle:
      $enumDecodeNullable(
        _$StartSwitchStyleEnumMap,
        json['startSwitchStyle'],
      ) ??
      StartSwitchStyle.outlined,
  startSwitchOnLabel: json['startSwitchOnLabel'] as String?,
  startSwitchOffLabel: json['startSwitchOffLabel'] as String?,
  enableNavBarHapticFeedback:
      json['enableNavBarHapticFeedback'] as bool? ?? true,
  autoCheckUpdate: json['autoCheckUpdate'] as bool? ?? true,
  autoDownloadUpdate: json['autoDownloadUpdate'] as bool? ?? true,
  showLabel: json['showLabel'] as bool? ?? false,
  disclaimerAccepted: json['disclaimerAccepted'] as bool? ?? false,
  minimizeOnExit: json['minimizeOnExit'] as bool? ?? true,
  hidden: json['hidden'] as bool? ?? false,
  keepDockIcon: json['keepDockIcon'] as bool? ?? true,
  developerMode: json['developerMode'] as bool? ?? false,
  recoveryStrategy:
      $enumDecodeNullable(
        _$RecoveryStrategyEnumMap,
        json['recoveryStrategy'],
      ) ??
      RecoveryStrategy.compatible,
  backupPassword: json['backupPassword'] as String? ?? '',
  enableHighPriority: json['enableHighPriority'] as bool? ?? false,
  sidebarCollapsed: json['sidebarCollapsed'] as bool? ?? true,
  sidebarFlyout: json['sidebarFlyout'] as bool? ?? false,
  sidebarFlyoutOutsideTools:
      json['sidebarFlyoutOutsideTools'] as bool? ?? false,
  sidebarFlyoutDelay:
      $enumDecodeNullable(
        _$SidebarFlyoutDelayEnumMap,
        json['sidebarFlyoutDelay'],
      ) ??
      SidebarFlyoutDelay.standard,
  sidebarFlyoutEntries: json['sidebarFlyoutEntries'] == null
      ? defaultSidebarFlyoutEntries
      : sidebarFlyoutEntriesSafeFromJson(json['sidebarFlyoutEntries'] as List?),
  dashboardTitle: json['dashboardTitle'] as String?,
  dashboardWatermark: json['dashboardWatermark'] as bool? ?? false,
  dashboardPanel:
      $enumDecodeNullable(
        _$DashboardPanelEnumMap,
        json['dashboardPanel'],
        unknownValue: DashboardPanel.zashboard,
      ) ??
      DashboardPanel.zashboard,
  dashboardPanelHttps: json['dashboardPanelHttps'] as bool? ?? true,
  toolboxTiles:
      (json['toolboxTiles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  mrsTapAction:
      $enumDecodeNullable(
        _$MrsTapActionEnumMap,
        json['mrsTapAction'],
        unknownValue: MrsTapAction.viewRules,
      ) ??
      MrsTapAction.viewRules,
  mrsResolveDns: json['mrsResolveDns'] as bool? ?? true,
  ipRiskDetail: json['ipRiskDetail'] as bool? ?? false,
  ipRiskAlert: json['ipRiskAlert'] as bool? ?? true,
  iperfOptions: json['iperfOptions'] == null
      ? const IperfOptions()
      : IperfOptions.fromJson(json['iperfOptions'] as Map<String, dynamic>),
  localPingOptions: json['localPingOptions'] == null
      ? const LocalPingOptions()
      : LocalPingOptions.fromJson(
          json['localPingOptions'] as Map<String, dynamic>,
        ),
  tracerouteOptions: json['tracerouteOptions'] == null
      ? const TracerouteOptions()
      : TracerouteOptions.fromJson(
          json['tracerouteOptions'] as Map<String, dynamic>,
        ),
  mobileDashboardSizes:
      (json['mobileDashboardSizes'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      defaultAndroidDashboardSizes,
  desktopDashboardSizes:
      (json['desktopDashboardSizes'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      defaultDesktopDashboardSizes,
);

Map<String, dynamic> _$AppSettingPropsToJson(_AppSettingProps instance) =>
    <String, dynamic>{
      'locale': instance.locale,
      'dashboardWidgets': instance.dashboardWidgets
          .map((e) => _$DashboardWidgetEnumMap[e]!)
          .toList(),
      'mobileDashboardWidgets': instance.mobileDashboardWidgets
          .map((e) => _$DashboardWidgetEnumMap[e]!)
          .toList(),
      'desktopDashboardWidgets': instance.desktopDashboardWidgets
          .map((e) => _$DashboardWidgetEnumMap[e]!)
          .toList(),
      'pinnedMediaPlatforms': instance.pinnedMediaPlatforms
          .map((e) => _$MediaPlatformEnumMap[e]!)
          .toList(),
      'mediaUnlockMoreStreamingPlatforms':
          instance.mediaUnlockMoreStreamingPlatforms,
      'mediaUnlockExtraDetails': instance.mediaUnlockExtraDetails,
      'mediaUnlockRefreshOnNodeChange': instance.mediaUnlockRefreshOnNodeChange,
      'mediaUnlockColorfulIcons': instance.mediaUnlockColorfulIcons,
      'mediaUnlockRefreshByCategory': instance.mediaUnlockRefreshByCategory,
      'onlyStatisticsProxy': instance.onlyStatisticsProxy,
      'autoLaunch': instance.autoLaunch,
      'silentLaunch': instance.silentLaunch,
      'smartDelayLaunch': instance.smartDelayLaunch,
      'autoRun': instance.autoRun,
      'openLogs': instance.openLogs,
      'closeConnections': instance.closeConnections,
      'logAiSearch': instance.logAiSearch,
      'testUrl': instance.testUrl,
      'overrideTestUrl': instance.overrideTestUrl,
      'showStartSwitch': instance.showStartSwitch,
      'startSwitchStyle': _$StartSwitchStyleEnumMap[instance.startSwitchStyle]!,
      'startSwitchOnLabel': instance.startSwitchOnLabel,
      'startSwitchOffLabel': instance.startSwitchOffLabel,
      'enableNavBarHapticFeedback': instance.enableNavBarHapticFeedback,
      'autoCheckUpdate': instance.autoCheckUpdate,
      'autoDownloadUpdate': instance.autoDownloadUpdate,
      'showLabel': instance.showLabel,
      'disclaimerAccepted': instance.disclaimerAccepted,
      'minimizeOnExit': instance.minimizeOnExit,
      'hidden': instance.hidden,
      'keepDockIcon': instance.keepDockIcon,
      'developerMode': instance.developerMode,
      'recoveryStrategy': _$RecoveryStrategyEnumMap[instance.recoveryStrategy]!,
      'backupPassword': instance.backupPassword,
      'enableHighPriority': instance.enableHighPriority,
      'sidebarCollapsed': instance.sidebarCollapsed,
      'sidebarFlyout': instance.sidebarFlyout,
      'sidebarFlyoutOutsideTools': instance.sidebarFlyoutOutsideTools,
      'sidebarFlyoutDelay':
          _$SidebarFlyoutDelayEnumMap[instance.sidebarFlyoutDelay]!,
      'sidebarFlyoutEntries': instance.sidebarFlyoutEntries
          .map((e) => _$SidebarFlyoutEntryEnumMap[e]!)
          .toList(),
      'dashboardTitle': instance.dashboardTitle,
      'dashboardWatermark': instance.dashboardWatermark,
      'dashboardPanel': _$DashboardPanelEnumMap[instance.dashboardPanel]!,
      'dashboardPanelHttps': instance.dashboardPanelHttps,
      'toolboxTiles': instance.toolboxTiles,
      'mrsTapAction': _$MrsTapActionEnumMap[instance.mrsTapAction]!,
      'mrsResolveDns': instance.mrsResolveDns,
      'ipRiskDetail': instance.ipRiskDetail,
      'ipRiskAlert': instance.ipRiskAlert,
      'iperfOptions': instance.iperfOptions,
      'localPingOptions': instance.localPingOptions,
      'tracerouteOptions': instance.tracerouteOptions,
      'mobileDashboardSizes': instance.mobileDashboardSizes,
      'desktopDashboardSizes': instance.desktopDashboardSizes,
    };

const _$StartSwitchStyleEnumMap = {
  StartSwitchStyle.tonal: 'tonal',
  StartSwitchStyle.outlined: 'outlined',
};

const _$RecoveryStrategyEnumMap = {
  RecoveryStrategy.compatible: 'compatible',
  RecoveryStrategy.override: 'override',
};

const _$SidebarFlyoutDelayEnumMap = {
  SidebarFlyoutDelay.fast: 'fast',
  SidebarFlyoutDelay.standard: 'standard',
  SidebarFlyoutDelay.slow: 'slow',
};

const _$DashboardPanelEnumMap = {
  DashboardPanel.zashboard: 'zashboard',
  DashboardPanel.metacubexd: 'metacubexd',
  DashboardPanel.yacd: 'yacd',
};

const _$MrsTapActionEnumMap = {
  MrsTapAction.viewRules: 'viewRules',
  MrsTapAction.copyUrl: 'copyUrl',
};

const _$DashboardWidgetEnumMap = {
  DashboardWidget.networkSpeed: 'networkSpeed',
  DashboardWidget.networkSpeedSmall: 'networkSpeedSmall',
  DashboardWidget.outboundModeV2: 'outboundModeV2',
  DashboardWidget.outboundMode: 'outboundMode',
  DashboardWidget.profileInfo: 'profileInfo',
  DashboardWidget.trafficUsage: 'trafficUsage',
  DashboardWidget.networkDetection: 'networkDetection',
  DashboardWidget.tunButton: 'tunButton',
  DashboardWidget.vpnButton: 'vpnButton',
  DashboardWidget.systemProxyButton: 'systemProxyButton',
  DashboardWidget.intranetIp: 'intranetIp',
  DashboardWidget.memoryInfo: 'memoryInfo',
  DashboardWidget.connectionsCount: 'connectionsCount',
  DashboardWidget.ipv6Switch: 'ipv6Switch',
  DashboardWidget.wakelockSwitch: 'wakelockSwitch',
  DashboardWidget.snifferOverride: 'snifferOverride',
  DashboardWidget.ntpOverride: 'ntpOverride',
  DashboardWidget.providersInfo: 'providersInfo',
  DashboardWidget.fcmStatus: 'fcmStatus',
  DashboardWidget.onlinePanel: 'onlinePanel',
  DashboardWidget.mediaUnlock: 'mediaUnlock',
  DashboardWidget.mediaUnlockSmall: 'mediaUnlockSmall',
  DashboardWidget.toolboxShortcut: 'toolboxShortcut',
  DashboardWidget.startButton: 'startButton',
};

const _$MediaPlatformEnumMap = {
  MediaPlatform.openai: 'openai',
  MediaPlatform.claude: 'claude',
  MediaPlatform.gemini: 'gemini',
  MediaPlatform.grok: 'grok',
  MediaPlatform.openrouter: 'openrouter',
  MediaPlatform.opencode: 'opencode',
  MediaPlatform.suno: 'suno',
  MediaPlatform.cloudflare: 'cloudflare',
  MediaPlatform.perplexity: 'perplexity',
  MediaPlatform.netflix: 'netflix',
  MediaPlatform.disney: 'disney',
  MediaPlatform.youtube: 'youtube',
  MediaPlatform.youtubemusic: 'youtubemusic',
  MediaPlatform.spotify: 'spotify',
  MediaPlatform.tiktok: 'tiktok',
  MediaPlatform.iqiyi: 'iqiyi',
  MediaPlatform.crunchyroll: 'crunchyroll',
  MediaPlatform.tencent: 'tencent',
  MediaPlatform.alibaba: 'alibaba',
  MediaPlatform.netease: 'netease',
  MediaPlatform.douyin: 'douyin',
  MediaPlatform.bilibili: 'bilibili',
  MediaPlatform.reddit: 'reddit',
  MediaPlatform.x: 'x',
  MediaPlatform.discord: 'discord',
  MediaPlatform.v2ex: 'v2ex',
  MediaPlatform.medium: 'medium',
  MediaPlatform.stackoverflow: 'stackoverflow',
  MediaPlatform.quora: 'quora',
  MediaPlatform.telegram: 'telegram',
  MediaPlatform.github: 'github',
  MediaPlatform.wikipedia: 'wikipedia',
  MediaPlatform.apple: 'apple',
  MediaPlatform.onetrust: 'onetrust',
  MediaPlatform.gitlab: 'gitlab',
  MediaPlatform.npm: 'npm',
  MediaPlatform.cdnjs: 'cdnjs',
  MediaPlatform.unpkg: 'unpkg',
  MediaPlatform.nodejs: 'nodejs',
  MediaPlatform.steam: 'steam',
  MediaPlatform.epic: 'epic',
  MediaPlatform.ubisoft: 'ubisoft',
  MediaPlatform.humblebundle: 'humblebundle',
  MediaPlatform.coinbase: 'coinbase',
  MediaPlatform.okx: 'okx',
  MediaPlatform.kraken: 'kraken',
  MediaPlatform.cryptocom: 'cryptocom',
  MediaPlatform.phantom: 'phantom',
  MediaPlatform.paypal: 'paypal',
  MediaPlatform.mytvsuper: 'mytvsuper',
  MediaPlatform.viutv: 'viutv',
  MediaPlatform.hoytv: 'hoytv',
  MediaPlatform.rthk: 'rthk',
};

const _$SidebarFlyoutEntryEnumMap = {
  SidebarFlyoutEntry.resources: 'resources',
  SidebarFlyoutEntry.script: 'script',
  SidebarFlyoutEntry.toolbox: 'toolbox',
  SidebarFlyoutEntry.theme: 'theme',
  SidebarFlyoutEntry.backupAndRecovery: 'backupAndRecovery',
  SidebarFlyoutEntry.hotkeyManagement: 'hotkeyManagement',
  SidebarFlyoutEntry.loopback: 'loopback',
  SidebarFlyoutEntry.basicConfig: 'basicConfig',
  SidebarFlyoutEntry.otherSettings: 'otherSettings',
  SidebarFlyoutEntry.application: 'application',
  SidebarFlyoutEntry.about: 'about',
};

_AccessControl _$AccessControlFromJson(Map<String, dynamic> json) =>
    _AccessControl(
      enable: json['enable'] as bool? ?? false,
      mode:
          $enumDecodeNullable(_$AccessControlModeEnumMap, json['mode']) ??
          AccessControlMode.rejectSelected,
      acceptList:
          (json['acceptList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      rejectList:
          (json['rejectList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      manualList:
          (json['manualList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      sort:
          $enumDecodeNullable(
            _$AccessSortTypeEnumMap,
            json['sort'],
            unknownValue: AccessSortType.none,
          ) ??
          AccessSortType.none,
      isFilterSystemApp: json['isFilterSystemApp'] as bool? ?? false,
      isFilterNonInternetApp: json['isFilterNonInternetApp'] as bool? ?? false,
    );

Map<String, dynamic> _$AccessControlToJson(_AccessControl instance) =>
    <String, dynamic>{
      'enable': instance.enable,
      'mode': _$AccessControlModeEnumMap[instance.mode]!,
      'acceptList': instance.acceptList,
      'rejectList': instance.rejectList,
      'manualList': instance.manualList,
      'sort': _$AccessSortTypeEnumMap[instance.sort]!,
      'isFilterSystemApp': instance.isFilterSystemApp,
      'isFilterNonInternetApp': instance.isFilterNonInternetApp,
    };

const _$AccessControlModeEnumMap = {
  AccessControlMode.acceptSelected: 'acceptSelected',
  AccessControlMode.rejectSelected: 'rejectSelected',
};

const _$AccessSortTypeEnumMap = {
  AccessSortType.none: 'none',
  AccessSortType.installTime: 'installTime',
  AccessSortType.updateTime: 'updateTime',
};

_WindowProps _$WindowPropsFromJson(Map<String, dynamic> json) => _WindowProps(
  width: (json['width'] as num?)?.toDouble() ?? 1080,
  height: (json['height'] as num?)?.toDouble() ?? 680,
  top: (json['top'] as num?)?.toDouble(),
  left: (json['left'] as num?)?.toDouble(),
  isPinned: json['isPinned'] as bool? ?? false,
  scaleFactor: (json['scaleFactor'] as num?)?.toDouble() ?? 1.0,
);

Map<String, dynamic> _$WindowPropsToJson(_WindowProps instance) =>
    <String, dynamic>{
      'width': instance.width,
      'height': instance.height,
      'top': instance.top,
      'left': instance.left,
      'isPinned': instance.isPinned,
      'scaleFactor': instance.scaleFactor,
    };

_VpnProps _$VpnPropsFromJson(Map<String, dynamic> json) => _VpnProps(
  enable: json['enable'] as bool? ?? true,
  systemProxy: json['systemProxy'] as bool? ?? true,
  allowBypass: json['allowBypass'] as bool? ?? false,
  bypassPrivateRoute: json['bypassPrivateRoute'] as bool? ?? true,
  dozeSuspend: json['dozeSuspend'] as bool? ?? true,
  smartAutoStop: json['smartAutoStop'] as bool? ?? false,
  smartAutoStopNetworks: json['smartAutoStopNetworks'] as String? ?? '',
  storeFix: json['storeFix'] as bool? ?? false,
  networkFix: json['networkFix'] as bool? ?? false,
  disableQuic: json['disableQuic'] as bool? ?? true,
  disableQuicBypassDirect: json['disableQuicBypassDirect'] as bool? ?? false,
  highPriorityNotification: json['highPriorityNotification'] as bool? ?? false,
  networkSpeedNotification: json['networkSpeedNotification'] as bool? ?? false,
  trayEnhancement: json['trayEnhancement'] as bool? ?? false,
  trayLeftClickBehavior:
      $enumDecodeNullable(
        _$TrayClickBehaviorEnumMap,
        json['trayLeftClickBehavior'],
      ) ??
      TrayClickBehavior.showPanel,
  trayRightClickBehavior:
      $enumDecodeNullable(
        _$TrayClickBehaviorEnumMap,
        json['trayRightClickBehavior'],
      ) ??
      TrayClickBehavior.showMenu,
  enableTraySpeed: json['enableTraySpeed'] as bool? ?? false,
  alwaysShowTitleBar: json['alwaysShowTitleBar'] as bool? ?? true,
  quickResponse: json['quickResponse'] as bool? ?? true,
  accessControl: json['accessControl'] == null
      ? defaultAccessControl
      : AccessControl.fromJson(json['accessControl'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VpnPropsToJson(_VpnProps instance) => <String, dynamic>{
  'enable': instance.enable,
  'systemProxy': instance.systemProxy,
  'allowBypass': instance.allowBypass,
  'bypassPrivateRoute': instance.bypassPrivateRoute,
  'dozeSuspend': instance.dozeSuspend,
  'smartAutoStop': instance.smartAutoStop,
  'smartAutoStopNetworks': instance.smartAutoStopNetworks,
  'storeFix': instance.storeFix,
  'networkFix': instance.networkFix,
  'disableQuic': instance.disableQuic,
  'disableQuicBypassDirect': instance.disableQuicBypassDirect,
  'highPriorityNotification': instance.highPriorityNotification,
  'networkSpeedNotification': instance.networkSpeedNotification,
  'trayEnhancement': instance.trayEnhancement,
  'trayLeftClickBehavior':
      _$TrayClickBehaviorEnumMap[instance.trayLeftClickBehavior]!,
  'trayRightClickBehavior':
      _$TrayClickBehaviorEnumMap[instance.trayRightClickBehavior]!,
  'enableTraySpeed': instance.enableTraySpeed,
  'alwaysShowTitleBar': instance.alwaysShowTitleBar,
  'quickResponse': instance.quickResponse,
  'accessControl': instance.accessControl,
};

const _$TrayClickBehaviorEnumMap = {
  TrayClickBehavior.showPanel: 'showPanel',
  TrayClickBehavior.showMenu: 'showMenu',
};

_NetworkProps _$NetworkPropsFromJson(Map<String, dynamic> json) =>
    _NetworkProps(
      systemProxy: json['systemProxy'] as bool? ?? true,
      bypassDomain: json['bypassDomain'] == null
          ? defaultBypassDomain
          : bypassDomainSafeFromJson(json['bypassDomain'] as List?),
      bypassPrivateRoute: json['bypassPrivateRoute'] as bool? ?? true,
      bypassPrivateRouteAddress:
          (json['bypassPrivateRouteAddress'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      profileSwitchMode:
          $enumDecodeNullable(
            _$ProfileSwitchModeEnumMap,
            json['profileSwitchMode'],
          ) ??
          ProfileSwitchMode.hotReload,
      bypassDomainRevision:
          (json['bypassDomainRevision'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$NetworkPropsToJson(
  _NetworkProps instance,
) => <String, dynamic>{
  'systemProxy': instance.systemProxy,
  'bypassDomain': instance.bypassDomain,
  'bypassPrivateRoute': instance.bypassPrivateRoute,
  'bypassPrivateRouteAddress': instance.bypassPrivateRouteAddress,
  'profileSwitchMode': _$ProfileSwitchModeEnumMap[instance.profileSwitchMode]!,
  'bypassDomainRevision': instance.bypassDomainRevision,
};

const _$ProfileSwitchModeEnumMap = {
  ProfileSwitchMode.hotReload: 'hotReload',
  ProfileSwitchMode.fullRestart: 'fullRestart',
};

_ProxiesStyle _$ProxiesStyleFromJson(Map<String, dynamic> json) =>
    _ProxiesStyle(
      type:
          $enumDecodeNullable(_$ProxiesTypeEnumMap, json['type']) ??
          ProxiesType.tab,
      sortType:
          $enumDecodeNullable(_$ProxiesSortTypeEnumMap, json['sortType']) ??
          ProxiesSortType.none,
      layout:
          $enumDecodeNullable(_$ProxiesLayoutEnumMap, json['layout']) ??
          ProxiesLayout.standard,
      iconStyle:
          $enumDecodeNullable(_$ProxiesIconStyleEnumMap, json['iconStyle']) ??
          ProxiesIconStyle.none,
      cardType:
          $enumDecodeNullable(_$ProxyCardTypeEnumMap, json['cardType']) ??
          ProxyCardType.expand,
      delayAnimation:
          $enumDecodeNullable(
            _$DelayAnimationTypeEnumMap,
            json['delayAnimation'],
          ) ??
          DelayAnimationType.pulse,
      delayChartMode:
          $enumDecodeNullable(
            _$DelayChartModeEnumMap,
            json['delayChartMode'],
          ) ??
          DelayChartMode.scatter,
      delayStability: json['delayStability'] as bool? ?? false,
      smartTakeover: json['smartTakeover'] as bool? ?? false,
      smartNetwork: json['smartNetwork'] as bool? ?? true,
      smartSensitivity:
          $enumDecodeNullable(
            _$SmartSensitivityEnumMap,
            json['smartSensitivity'],
          ) ??
          SmartSensitivity.balanced,
      syncDelayAnimation: json['syncDelayAnimation'] as bool? ?? true,
      iconMap:
          (json['iconMap'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
      concurrencyLimit: json['concurrencyLimit'] == null
          ? defaultDelayTestConcurrency
          : concurrencyLimitFromJson(json['concurrencyLimit']),
      autoStickyHeader: json['autoStickyHeader'] as bool? ?? false,
      showHiddenItems: json['showHiddenItems'] as bool? ?? false,
      hideTimeoutProxies: json['hideTimeoutProxies'] as bool? ?? false,
      hasCustomizedStyle: json['hasCustomizedStyle'] as bool? ?? false,
    );

Map<String, dynamic> _$ProxiesStyleToJson(_ProxiesStyle instance) =>
    <String, dynamic>{
      'type': _$ProxiesTypeEnumMap[instance.type]!,
      'sortType': _$ProxiesSortTypeEnumMap[instance.sortType]!,
      'layout': _$ProxiesLayoutEnumMap[instance.layout]!,
      'iconStyle': _$ProxiesIconStyleEnumMap[instance.iconStyle]!,
      'cardType': _$ProxyCardTypeEnumMap[instance.cardType]!,
      'delayAnimation': _$DelayAnimationTypeEnumMap[instance.delayAnimation]!,
      'delayChartMode': _$DelayChartModeEnumMap[instance.delayChartMode]!,
      'delayStability': instance.delayStability,
      'smartTakeover': instance.smartTakeover,
      'smartNetwork': instance.smartNetwork,
      'smartSensitivity': _$SmartSensitivityEnumMap[instance.smartSensitivity]!,
      'syncDelayAnimation': instance.syncDelayAnimation,
      'iconMap': instance.iconMap,
      'concurrencyLimit': instance.concurrencyLimit,
      'autoStickyHeader': instance.autoStickyHeader,
      'showHiddenItems': instance.showHiddenItems,
      'hideTimeoutProxies': instance.hideTimeoutProxies,
      'hasCustomizedStyle': instance.hasCustomizedStyle,
    };

const _$ProxiesTypeEnumMap = {ProxiesType.tab: 'tab', ProxiesType.list: 'list'};

const _$ProxiesSortTypeEnumMap = {
  ProxiesSortType.none: 'none',
  ProxiesSortType.delay: 'delay',
  ProxiesSortType.stability: 'stability',
  ProxiesSortType.name: 'name',
};

const _$ProxiesLayoutEnumMap = {
  ProxiesLayout.loose: 'loose',
  ProxiesLayout.standard: 'standard',
  ProxiesLayout.tight: 'tight',
};

const _$ProxiesIconStyleEnumMap = {
  ProxiesIconStyle.standard: 'standard',
  ProxiesIconStyle.none: 'none',
  ProxiesIconStyle.icon: 'icon',
};

const _$ProxyCardTypeEnumMap = {
  ProxyCardType.expand: 'expand',
  ProxyCardType.shrink: 'shrink',
  ProxyCardType.min: 'min',
};

const _$DelayAnimationTypeEnumMap = {
  DelayAnimationType.none: 'none',
  DelayAnimationType.rotatingCircle: 'rotatingCircle',
  DelayAnimationType.pulse: 'pulse',
  DelayAnimationType.spinningLines: 'spinningLines',
  DelayAnimationType.threeInOut: 'threeInOut',
  DelayAnimationType.threeBounce: 'threeBounce',
  DelayAnimationType.circle: 'circle',
  DelayAnimationType.fadingCircle: 'fadingCircle',
  DelayAnimationType.fadingFour: 'fadingFour',
  DelayAnimationType.wave: 'wave',
  DelayAnimationType.doubleBounce: 'doubleBounce',
  DelayAnimationType.chasingDots: 'chasingDots',
  DelayAnimationType.cubeGrid: 'cubeGrid',
  DelayAnimationType.dancingSquare: 'dancingSquare',
  DelayAnimationType.dualRing: 'dualRing',
  DelayAnimationType.fadingCube: 'fadingCube',
  DelayAnimationType.fadingGrid: 'fadingGrid',
  DelayAnimationType.foldingCube: 'foldingCube',
  DelayAnimationType.hourGlass: 'hourGlass',
  DelayAnimationType.pianoWave: 'pianoWave',
  DelayAnimationType.pouringHourGlass: 'pouringHourGlass',
  DelayAnimationType.pouringHourGlassRefined: 'pouringHourGlassRefined',
  DelayAnimationType.pulsingGrid: 'pulsingGrid',
  DelayAnimationType.pumpingHeart: 'pumpingHeart',
  DelayAnimationType.ring: 'ring',
  DelayAnimationType.ripple: 'ripple',
  DelayAnimationType.rotatingPlain: 'rotatingPlain',
  DelayAnimationType.spinningCircle: 'spinningCircle',
  DelayAnimationType.squareCircle: 'squareCircle',
  DelayAnimationType.wanderingCubes: 'wanderingCubes',
  DelayAnimationType.waveSpinner: 'waveSpinner',
};

const _$DelayChartModeEnumMap = {
  DelayChartMode.bars: 'bars',
  DelayChartMode.scatter: 'scatter',
};

const _$SmartSensitivityEnumMap = {
  SmartSensitivity.lazy: 'lazy',
  SmartSensitivity.balanced: 'balanced',
  SmartSensitivity.active: 'active',
};

_TextScale _$TextScaleFromJson(Map<String, dynamic> json) => _TextScale(
  enable: json['enable'] as bool? ?? false,
  scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
);

Map<String, dynamic> _$TextScaleToJson(_TextScale instance) =>
    <String, dynamic>{'enable': instance.enable, 'scale': instance.scale};

_WallpaperProps _$WallpaperPropsFromJson(Map<String, dynamic> json) =>
    _WallpaperProps(
      file: json['file'] as String?,
      effect:
          $enumDecodeNullable(
            _$WallpaperEffectEnumMap,
            json['effect'],
            unknownValue: WallpaperEffect.top,
          ) ??
          WallpaperEffect.top,
      fade: (json['fade'] as num?)?.toDouble(),
      blur: (json['blur'] as num?)?.toDouble(),
      title: (json['title'] as num?)?.toDouble(),
      opacity: (json['opacity'] as num?)?.toDouble(),
      sidebar: (json['sidebar'] as num?)?.toDouble(),
      sidebarStyle:
          $enumDecodeNullable(
            _$WallpaperSidebarEnumMap,
            json['sidebarStyle'],
            unknownValue: WallpaperSidebar.card,
          ) ??
          WallpaperSidebar.card,
      navBar: (json['navBar'] as num?)?.toDouble(),
      veil: (json['veil'] as num?)?.toDouble(),
      legible: json['legible'] as bool? ?? true,
      hiddenPages:
          (json['hiddenPages'] as List<dynamic>?)
              ?.map(
                (e) => $enumDecode(
                  _$WallpaperPageEnumMap,
                  e,
                  unknownValue: WallpaperPage.editor,
                ),
              )
              .toSet() ??
          const {WallpaperPage.editor},
      focusX: (json['focusX'] as num?)?.toDouble() ?? 0.5,
      focusY: (json['focusY'] as num?)?.toDouble() ?? 0.5,
      separate: json['separate'] as bool? ?? false,
      history:
          (json['history'] as List<dynamic>?)
              ?.map((e) => WallpaperProps.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$WallpaperPropsToJson(_WallpaperProps instance) =>
    <String, dynamic>{
      'file': instance.file,
      'effect': _$WallpaperEffectEnumMap[instance.effect]!,
      'fade': instance.fade,
      'blur': instance.blur,
      'title': instance.title,
      'opacity': instance.opacity,
      'sidebar': instance.sidebar,
      'sidebarStyle': _$WallpaperSidebarEnumMap[instance.sidebarStyle]!,
      'navBar': instance.navBar,
      'veil': instance.veil,
      'legible': instance.legible,
      'hiddenPages': instance.hiddenPages
          .map((e) => _$WallpaperPageEnumMap[e]!)
          .toList(),
      'focusX': instance.focusX,
      'focusY': instance.focusY,
      'separate': instance.separate,
      'history': instance.history,
    };

const _$WallpaperEffectEnumMap = {
  WallpaperEffect.top: 'top',
  WallpaperEffect.clear: 'clear',
  WallpaperEffect.muted: 'muted',
  WallpaperEffect.blur: 'blur',
  WallpaperEffect.fade: 'fade',
  WallpaperEffect.original: 'original',
};

const _$WallpaperSidebarEnumMap = {
  WallpaperSidebar.card: 'card',
  WallpaperSidebar.fade: 'fade',
  WallpaperSidebar.none: 'none',
};

const _$WallpaperPageEnumMap = {
  WallpaperPage.dashboard: 'dashboard',
  WallpaperPage.proxyTab: 'proxyTab',
  WallpaperPage.profileTab: 'profileTab',
  WallpaperPage.toolTab: 'toolTab',
  WallpaperPage.connections: 'connections',
  WallpaperPage.logs: 'logs',
  WallpaperPage.toolbox: 'toolbox',
  WallpaperPage.tools: 'tools',
  WallpaperPage.proxies: 'proxies',
  WallpaperPage.profiles: 'profiles',
  WallpaperPage.settings: 'settings',
  WallpaperPage.editor: 'editor',
};

_ThemeProps _$ThemePropsFromJson(Map<String, dynamic> json) => _ThemeProps(
  primaryColor: (json['primaryColor'] as num?)?.toInt(),
  primaryColors:
      (json['primaryColors'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      defaultPrimaryColors,
  themeMode:
      $enumDecodeNullable(_$ThemeModeEnumMap, json['themeMode']) ??
      ThemeMode.system,
  schemeVariant:
      $enumDecodeNullable(
        _$DynamicSchemeVariantEnumMap,
        json['schemeVariant'],
      ) ??
      DynamicSchemeVariant.content,
  textScale: json['textScale'] == null
      ? const TextScale()
      : TextScale.fromJson(json['textScale'] as Map<String, dynamic>),
  useHarmonyFont: json['useHarmonyFont'] as bool? ?? false,
  usePhosphorIcons: json['usePhosphorIcons'] as bool? ?? true,
  invertTrayIcon: json['invertTrayIcon'] as bool? ?? false,
  wallpaper: json['wallpaper'] == null
      ? const WallpaperProps()
      : WallpaperProps.fromJson(json['wallpaper'] as Map<String, dynamic>),
  actionStyle:
      $enumDecodeNullable(
        _$ActionStyleEnumMap,
        json['actionStyle'],
        unknownValue: ActionStyle.plain,
      ) ??
      ActionStyle.capsule,
);

Map<String, dynamic> _$ThemePropsToJson(_ThemeProps instance) =>
    <String, dynamic>{
      'primaryColor': instance.primaryColor,
      'primaryColors': instance.primaryColors,
      'themeMode': _$ThemeModeEnumMap[instance.themeMode]!,
      'schemeVariant': _$DynamicSchemeVariantEnumMap[instance.schemeVariant]!,
      'textScale': instance.textScale,
      'useHarmonyFont': instance.useHarmonyFont,
      'usePhosphorIcons': instance.usePhosphorIcons,
      'invertTrayIcon': instance.invertTrayIcon,
      'wallpaper': instance.wallpaper,
      'actionStyle': _$ActionStyleEnumMap[instance.actionStyle]!,
    };

const _$ThemeModeEnumMap = {
  ThemeMode.system: 'system',
  ThemeMode.light: 'light',
  ThemeMode.dark: 'dark',
};

const _$DynamicSchemeVariantEnumMap = {
  DynamicSchemeVariant.tonalSpot: 'tonalSpot',
  DynamicSchemeVariant.fidelity: 'fidelity',
  DynamicSchemeVariant.monochrome: 'monochrome',
  DynamicSchemeVariant.neutral: 'neutral',
  DynamicSchemeVariant.vibrant: 'vibrant',
  DynamicSchemeVariant.expressive: 'expressive',
  DynamicSchemeVariant.content: 'content',
  DynamicSchemeVariant.rainbow: 'rainbow',
  DynamicSchemeVariant.fruitSalad: 'fruitSalad',
};

const _$ActionStyleEnumMap = {
  ActionStyle.plain: 'plain',
  ActionStyle.circle: 'circle',
  ActionStyle.group: 'group',
  ActionStyle.capsule: 'capsule',
};

_ScriptProps _$ScriptPropsFromJson(Map<String, dynamic> json) => _ScriptProps(
  scripts:
      (json['scripts'] as List<dynamic>?)
          ?.map((e) => Script.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ScriptPropsToJson(_ScriptProps instance) =>
    <String, dynamic>{'scripts': instance.scripts};

_CustomRoute _$CustomRouteFromJson(Map<String, dynamic> json) => _CustomRoute(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String?,
  sets:
      (json['sets'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  target: json['target'] as String?,
  enabled: json['enabled'] as bool? ?? true,
);

Map<String, dynamic> _$CustomRouteToJson(_CustomRoute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'icon': instance.icon,
      'sets': instance.sets,
      'target': instance.target,
      'enabled': instance.enabled,
    };

_CustomRegion _$CustomRegionFromJson(Map<String, dynamic> json) =>
    _CustomRegion(name: json['name'] as String, regex: json['regex'] as String);

Map<String, dynamic> _$CustomRegionToJson(_CustomRegion instance) =>
    <String, dynamic>{'name': instance.name, 'regex': instance.regex};

_ManagedProps _$ManagedPropsFromJson(Map<String, dynamic> json) =>
    _ManagedProps(
      options:
          (json['options'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const {},
      syncedVersion: json['syncedVersion'] as String?,
      routes:
          (json['routes'] as List<dynamic>?)
              ?.map((e) => CustomRoute.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      order:
          (json['order'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      removed:
          (json['removed'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      regions: (json['regions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      customRegions:
          (json['customRegions'] as List<dynamic>?)
              ?.map((e) => CustomRegion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      rules:
          (json['rules'] as List<dynamic>?)
              ?.map((e) => Rule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      globalRules:
          (json['globalRules'] as List<dynamic>?)
              ?.map((e) => Rule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ManagedPropsToJson(_ManagedProps instance) =>
    <String, dynamic>{
      'options': instance.options,
      'syncedVersion': instance.syncedVersion,
      'routes': instance.routes,
      'order': instance.order,
      'removed': instance.removed,
      'regions': instance.regions,
      'customRegions': instance.customRegions,
      'rules': instance.rules,
      'globalRules': instance.globalRules,
    };

_Config _$ConfigFromJson(Map<String, dynamic> json) => _Config(
  appSetting: json['appSetting'] == null
      ? defaultAppSettingProps
      : AppSettingProps.safeFromJson(
          json['appSetting'] as Map<String, Object?>?,
        ),
  profiles:
      (json['profiles'] as List<dynamic>?)
          ?.map((e) => Profile.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  hotKeyActions:
      (json['hotKeyActions'] as List<dynamic>?)
          ?.map((e) => HotKeyAction.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  currentProfileId: json['currentProfileId'] as String?,
  overrideDns: json['overrideDns'] as bool? ?? false,
  nodeDns: json['nodeDns'] as bool? ?? true,
  overrideNtp: json['overrideNtp'] as bool? ?? false,
  overrideSniffer: json['overrideSniffer'] as bool? ?? false,
  overrideTunnel: json['overrideTunnel'] as bool? ?? false,
  overrideExperimental: json['overrideExperimental'] as bool? ?? false,
  dav: json['dav'] == null
      ? null
      : DAV.fromJson(json['dav'] as Map<String, dynamic>),
  networkProps: json['networkProps'] == null
      ? defaultNetworkProps
      : NetworkProps.fromJson(json['networkProps'] as Map<String, dynamic>?),
  vpnProps: json['vpnProps'] == null
      ? defaultVpnProps
      : VpnProps.safeFromJson(json['vpnProps'] as Map<String, Object?>?),
  themeProps: ThemeProps.safeFromJson(
    json['themeProps'] as Map<String, Object?>?,
  ),
  proxiesStyle: json['proxiesStyle'] == null
      ? defaultProxiesStyle
      : ProxiesStyle.fromJson(json['proxiesStyle'] as Map<String, dynamic>?),
  trafficStatsProps: json['trafficStatsProps'] == null
      ? defaultTrafficStatsProps
      : TrafficStatsProps.fromJson(
          json['trafficStatsProps'] as Map<String, dynamic>,
        ),
  windowProps: json['windowProps'] == null
      ? defaultWindowProps
      : WindowProps.fromJson(json['windowProps'] as Map<String, dynamic>?),
  patchClashConfig: json['patchClashConfig'] == null
      ? defaultClashConfig
      : ClashConfig.safeFormJson(
          json['patchClashConfig'] as Map<String, Object?>?,
        ),
  scriptProps: json['scriptProps'] == null
      ? const ScriptProps()
      : ScriptProps.fromJson(json['scriptProps'] as Map<String, dynamic>),
  managedProps: json['managedProps'] == null
      ? const ManagedProps()
      : ManagedProps.fromJson(json['managedProps'] as Map<String, dynamic>),
  nodes:
      (json['nodes'] as List<dynamic>?)
          ?.map((e) => ProxyNode.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nodeExcludeFilter: json['nodeExcludeFilter'] as String? ?? '',
  healthCheckTimeout: (json['healthCheckTimeout'] as num?)?.toInt() ?? 5000,
  testInterval: (json['testInterval'] as num?)?.toInt(),
  testTolerance: (json['testTolerance'] as num?)?.toInt(),
);

Map<String, dynamic> _$ConfigToJson(_Config instance) => <String, dynamic>{
  'appSetting': instance.appSetting,
  'profiles': instance.profiles,
  'hotKeyActions': instance.hotKeyActions,
  'currentProfileId': instance.currentProfileId,
  'overrideDns': instance.overrideDns,
  'nodeDns': instance.nodeDns,
  'overrideNtp': instance.overrideNtp,
  'overrideSniffer': instance.overrideSniffer,
  'overrideTunnel': instance.overrideTunnel,
  'overrideExperimental': instance.overrideExperimental,
  'dav': instance.dav,
  'networkProps': instance.networkProps,
  'vpnProps': instance.vpnProps,
  'themeProps': instance.themeProps,
  'proxiesStyle': instance.proxiesStyle,
  'trafficStatsProps': instance.trafficStatsProps,
  'windowProps': instance.windowProps,
  'patchClashConfig': instance.patchClashConfig,
  'scriptProps': instance.scriptProps,
  'managedProps': instance.managedProps,
  'nodes': instance.nodes,
  'nodeExcludeFilter': instance.nodeExcludeFilter,
  'healthCheckTimeout': instance.healthCheckTimeout,
  'testInterval': instance.testInterval,
  'testTolerance': instance.testTolerance,
};
