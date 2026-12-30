// ignore_for_file: constant_identifier_names

import 'dart:io';

import 'package:bett_box/common/system.dart';
import 'package:bett_box/common/app_localizations.dart';
import 'package:bett_box/views/dashboard/widgets/widgets.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

enum SupportPlatform {
  Windows,
  MacOS,
  Linux,
  Android;

  static SupportPlatform get currentPlatform {
    if (system.isWindows) {
      return SupportPlatform.Windows;
    } else if (system.isMacOS) {
      return SupportPlatform.MacOS;
    } else if (Platform.isLinux) {
      return SupportPlatform.Linux;
    } else if (system.isAndroid) {
      return SupportPlatform.Android;
    }
    throw 'invalid platform';
  }
}

const desktopPlatforms = [
  SupportPlatform.Linux,
  SupportPlatform.MacOS,
  SupportPlatform.Windows,
];

enum GroupType {
  Selector,
  URLTest,
  Fallback,
  LoadBalance;

  static GroupType parseProfileType(String type) {
    return switch (type) {
      'url-test' => URLTest,
      'select' => Selector,
      'fallback' => Fallback,
      'load-balance' => LoadBalance,
      String() => throw UnimplementedError(),
    };
  }
}

enum GroupName { GLOBAL, Proxy, Auto, Fallback }

extension GroupTypeExtension on GroupType {
  static List<String> get valueList =>
      GroupType.values.map((e) => e.toString().split('.').last).toList();

  bool get isComputedSelected {
    return [GroupType.URLTest, GroupType.Fallback].contains(this);
  }

  static GroupType? getGroupType(String value) {
    final index = GroupTypeExtension.valueList.indexOf(value);
    if (index == -1) return null;
    return GroupType.values[index];
  }

  String get value => GroupTypeExtension.valueList[index];
}

enum UsedProxy { GLOBAL, DIRECT, REJECT }

extension UsedProxyExtension on UsedProxy {
  static List<String> get valueList =>
      UsedProxy.values.map((e) => e.toString().split('.').last).toList();

  String get value => UsedProxyExtension.valueList[index];
}

enum Mode { rule, global, direct }

enum IpClickBehavior { privacyProtection, manualRefresh, switchDomestic }

enum TrayClickBehavior { showPanel, showMenu }

enum ViewMode { mobile, laptop, desktop }

enum LogLevel { debug, info, warning, error, silent }

extension LogLevelExt on LogLevel {
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

enum LogSource { core, app }

enum TransportProtocol { udp, tcp }

enum TrafficUnit { B, KB, MB, GB, TB }

enum NavigationItemMode { mobile, desktop, more }

enum Network { tcp, udp }

enum ProxiesSortType { none, delay, stability, name }

enum DelayChartMode { bars, scatter }

enum SmartSensitivity { lazy, balanced, active }

enum TunStack { gvisor, system, mixed, mips }

enum TunDnsMode { disabled, native, hijack }

enum ProfileSwitchMode { hotReload, fullRestart }

enum AccessControlMode { acceptSelected, rejectSelected }

enum AccessSortType { none, installTime, updateTime }

enum ProfileType { file, url, bundle }

enum ConnectionsSortType {
  defaultSort,
  realTimeSpeed,
  totalTraffic,
  creationTime,
}

enum ResultType {
  @JsonValue(0)
  success,
  @JsonValue(-1)
  error,
}

enum AppMessageType {
  log,
  delays,
  groupsChanged,
  request,
  speedTest,
  stunTest,
  iperf,
  localPing,
  traceroute,
  tunForwarding,
  tunFailed,
}

enum InvokeMessageType { protect, process }

enum FindProcessMode { always, strict, off }

enum BackupScope { all, onlyProfiles }

enum ChipType { action, delete }

enum CommonCardType { plain, filled }

enum ProxiesType { tab, list }

enum ProxiesLayout { loose, standard, tight }

enum ProxyCardType { expand, shrink, min }

enum DnsMode {
  normal,
  @JsonValue('fake-ip')
  fakeIp,
  @JsonValue('redir-host')
  redirHost,
  hosts,
}

enum CacheAlgorithm { arc, lru }

enum FilterMode { blacklist, whitelist, rule }

enum ExternalControllerStatus {
  @JsonValue('')
  close(''),
  @JsonValue('127.0.0.1:9090')
  open('127.0.0.1:9090');

  final String value;

  const ExternalControllerStatus(this.value);
}

enum KeyboardModifier {
  alt([PhysicalKeyboardKey.altLeft, PhysicalKeyboardKey.altRight]),
  capsLock([PhysicalKeyboardKey.capsLock]),
  control([PhysicalKeyboardKey.controlLeft, PhysicalKeyboardKey.controlRight]),
  fn([PhysicalKeyboardKey.fn]),
  meta([PhysicalKeyboardKey.metaLeft, PhysicalKeyboardKey.metaRight]),
  shift([PhysicalKeyboardKey.shiftLeft, PhysicalKeyboardKey.shiftRight]);

  final List<PhysicalKeyboardKey> physicalKeys;

  const KeyboardModifier(this.physicalKeys);
}

extension KeyboardModifierExt on KeyboardModifier {
  HotKeyModifier toHotKeyModifier() {
    return switch (this) {
      KeyboardModifier.alt => HotKeyModifier.alt,
      KeyboardModifier.capsLock => HotKeyModifier.capsLock,
      KeyboardModifier.control => HotKeyModifier.control,
      KeyboardModifier.fn => HotKeyModifier.fn,
      KeyboardModifier.meta => HotKeyModifier.meta,
      KeyboardModifier.shift => HotKeyModifier.shift,
    };
  }
}

enum HotAction { start, view, mode, proxy, tun }

enum ProxiesIconStyle { standard, none, icon }

enum FontFamily {
  twEmoji('Twemoji'),
  jetBrainsMono('JetBrainsMono'),
  icon('Icons');

  final String value;

  const FontFamily(this.value);
}

enum RouteMode { bypassPrivate, config }

enum ActionMethod {
  message,
  initClash,
  getIsInit,
  forceGc,
  shutdown,
  validateConfig,
  importProfile,
  updateConfig,
  getConfig,
  getRuntimeConfig,
  getProxyConfig,
  updateExpandedProvider,
  exportConfig,
  mergeProfiles,
  getProxies,
  changeProxy,
  getTraffic,
  getTrafficSnapshot,
  resetTraffic,
  asyncTestDelay,
  asyncTestDelays,
  setForeground,
  getConnections,
  getConnectionsSummary,
  closeConnections,
  resetConnections,
  closeConnection,
  closeGroupConnections,
  checkDialerUdp,
  getExternalProviders,
  getExternalProvider,
  updateGeoData,
  updateExternalProvider,
  sideLoadExternalProvider,
  startLog,
  stopLog,
  getLogs,
  clearLogs,
  startTrackRequests,
  stopTrackRequests,
  getRequests,
  clearRequests,
  startListener,
  stopListener,
  getCountryCode,
  getMemory,
  crash,
  setupConfig,
  flushFakeIP,
  flushDnsCache,
  generateAgeKeyPair,
  convertAgeSecretKeyToPublicKey,
  decryptAgeConfig,
  getMode,
  parseExternalProviderContent,
  getCoreStatus,
  getInterfaces,
  startSpeedTest,
  cancelSpeedTest,
  probeSpeedTest,
  getSpeedTestServers,
  startStunTest,
  cancelStunTest,
  routeTrace,
  dnsQuery,
  dnsTrace,
  mrsPrepare,
  mrsLookup,
  mrsDump,
  cancelMrsLookup,
  getTrafficStats,
  clearTrafficStats,
  storeGet,
  storeSet,
  storeList,
  storeClear,
  startToolProxy,
  stopToolProxy,
  ageCrypt,
  startIperfServer,
  stopIperfServer,
  startIperfClient,
  cancelIperfClient,
  startLocalPing,
  cancelLocalPing,
  startTraceroute,
  cancelTraceroute,
  parseNodes,
  registerWarp,
  testNode,
  getOverlayStatus,
  pruneOverlay,
  getDelayHistory,
  getDelayRanking,
  getDelayHistoryUsage,
  clearDelayHistory,
  clearDelayScope,

  ///Android,
  setState,
  startTun,
  stopTun,
  getRunTime,
  updateDns,
  getAndroidVpnOptions,
  getCurrentProfileName,
}

enum StunTestPhase { connecting, binding, filtering, mapping, done }

enum IperfRole { client, server }

enum IperfPhase { connecting, running, done }

enum IperfProtocol { tcp, udp }

enum IperfDirection { upload, download, bidir }

enum LocalPingProtocol { icmp, tcp, udp }

enum LocalPingPhase { resolving, running, done }

enum LocalPingStatus { ok, closed, timeout, unreachable, error }

@JsonEnum(fieldRename: FieldRename.kebab)
enum NatType {
  open,
  fullCone,
  restricted,
  portRestricted,
  symmetric,
  cone,
  blocked,
  unknown,
}

enum SpeedTestProvider { apple, speedtest, cloudflare }

enum SpeedTestPhase { connecting, latency, download, upload, done }

enum SpeedTestProtocol {
  http1('h1', 'HTTP/1.1'),
  http2('h2', 'HTTP/2'),
  http3('h3', 'HTTP/3');

  final String value;
  final String label;

  const SpeedTestProtocol(this.value, this.label);

  static SpeedTestProtocol fromValue(String value) =>
      values.firstWhere((item) => item.value == value, orElse: () => http1);
}

enum AuthorizeCode { none, success, error }

enum WindowsHelperServiceStatus { none, presence, running }

enum FunctionTag {
  homeWidget,
  updateClashConfig,
  setupClashConfig,
  updateStatus,
  updateGroups,
  addCheckIpNum,
  applyProfile,
  savePreferences,
  changeProxy,
  checkIp,
  checkIpRisk,
  vpnTip,
  autoLaunch,
  renderPause,
  updatePageIndex,
  pageChange,
  proxiesTabChange,
  logs,
  requests,
  autoScrollToEnd,
  autoBackup,
  generateBundles,
  delaySort,
}

enum DashboardWidget {
  networkSpeed(GridItem(crossAxisCellCount: 8, child: NetworkSpeed())),
  networkSpeedSmall(
    GridItem(crossAxisCellCount: 4, child: NetworkSpeedSmall()),
  ),
  outboundModeV2(GridItem(crossAxisCellCount: 8, child: OutboundModeV2())),
  outboundMode(GridItem(crossAxisCellCount: 4, child: OutboundMode())),
  profileInfo(GridItem(crossAxisCellCount: 8, child: ProfileInfo())),
  trafficUsage(GridItem(crossAxisCellCount: 4, child: TrafficUsage())),
  networkDetection(GridItem(crossAxisCellCount: 4, child: NetworkDetection())),
  tunButton(
    GridItem(crossAxisCellCount: 4, child: TUNButton()),
    platforms: desktopPlatforms,
  ),
  vpnButton(
    GridItem(crossAxisCellCount: 4, child: VpnButton()),
    platforms: [SupportPlatform.Android],
  ),
  systemProxyButton(
    GridItem(crossAxisCellCount: 4, child: SystemProxyButton()),
    platforms: desktopPlatforms,
  ),
  intranetIp(GridItem(crossAxisCellCount: 4, child: IntranetIP())),
  memoryInfo(GridItem(crossAxisCellCount: 4, child: MemoryInfo())),
  connectionsCount(GridItem(crossAxisCellCount: 4, child: ConnectionsCount())),
  ipv6Switch(GridItem(crossAxisCellCount: 4, child: Ipv6Switch())),
  wakelockSwitch(
    GridItem(crossAxisCellCount: 4, child: WakelockSwitch()),
    platforms: desktopPlatforms,
  ),
  snifferOverride(GridItem(crossAxisCellCount: 4, child: SnifferOverride())),
  ntpOverride(GridItem(crossAxisCellCount: 4, child: NtpOverride())),
  providersInfo(GridItem(crossAxisCellCount: 4, child: ProvidersInfo())),
  fcmStatus(GridItem(crossAxisCellCount: 4, child: FcmStatus())),
  onlinePanel(GridItem(crossAxisCellCount: 4, child: OnlinePanel())),
  mediaUnlock(GridItem(crossAxisCellCount: 8, child: MediaUnlock())),
  mediaUnlockSmall(GridItem(crossAxisCellCount: 4, child: MediaUnlockSmall())),
  toolboxShortcut(
    GridItem(crossAxisCellCount: 4, child: ToolboxShortcut()),
    platforms: [SupportPlatform.Android],
  ),
  startButton(
    GridItem(crossAxisCellCount: 4, isDeletable: false, child: StartButton()),
  );

  final GridItem widget;
  final List<SupportPlatform> platforms;

  const DashboardWidget(this.widget, {this.platforms = SupportPlatform.values});

  static const _variantGroups = [
    [networkSpeedSmall, networkSpeed],
    [outboundModeV2, outboundMode],
    [mediaUnlockSmall, mediaUnlock],
  ];

  List<DashboardWidget> get variants => _variantGroups.firstWhere(
    (group) => group.contains(this),
    orElse: () => [this],
  );

  DashboardWidget get family =>
      variants.reduce((a, b) => a.index <= b.index ? a : b);

  DashboardTileSize get nativeSize => switch (this) {
    networkSpeed || mediaUnlock => DashboardTileSize.large,
    outboundModeV2 || profileInfo => DashboardTileSize.wide,
    outboundMode || mediaUnlockSmall || trafficUsage => DashboardTileSize.tall,
    _ => DashboardTileSize.small,
  };

  List<DashboardTileSize> get sizes => switch (family) {
    networkSpeed => const [
      DashboardTileSize.small,
      DashboardTileSize.wide,
      DashboardTileSize.tall,
      DashboardTileSize.large,
    ],
    trafficUsage => const [
      DashboardTileSize.tall,
      DashboardTileSize.wide,
      DashboardTileSize.large,
    ],
    profileInfo => const [
      DashboardTileSize.wide,
      DashboardTileSize.large,
      DashboardTileSize.tall,
    ],
    networkDetection ||
    intranetIp ||
    memoryInfo ||
    connectionsCount ||
    providersInfo ||
    toolboxShortcut ||
    startButton => const [
      DashboardTileSize.small,
      DashboardTileSize.wide,
      DashboardTileSize.tall,
    ],
    _ => [for (final item in variants) item.nativeSize],
  };

  bool get resizable => sizes.length > 1;

  DashboardWidget variantFor(DashboardTileSize size) => variants.firstWhere(
    (item) => item.nativeSize == size,
    orElse: () => family,
  );
}

enum DashboardTileSize {
  small(1, 1),
  wide(2, 1),
  tall(1, 2),
  large(2, 2);

  final int cross;
  final int rows;

  const DashboardTileSize(this.cross, this.rows);
}

enum GeodataLoader { standard, memconservative }

enum PageLabel {
  dashboard,
  proxies,
  profiles,
  tools,
  logs,
  resources,
  script,
  toolbox,
  connections,
}

extension PageLabelExtension on PageLabel {
  String get localizedName {
    switch (this) {
      case PageLabel.dashboard:
        return appLocalizations.dashboard;
      case PageLabel.proxies:
        return appLocalizations.proxies;
      case PageLabel.profiles:
        return appLocalizations.profiles;
      case PageLabel.tools:
        return appLocalizations.navTools;
      case PageLabel.logs:
        return appLocalizations.logs;
      case PageLabel.resources:
        return appLocalizations.resources;
      case PageLabel.script:
        return appLocalizations.script;
      case PageLabel.toolbox:
        return appLocalizations.toolbox;
      case PageLabel.connections:
        return appLocalizations.navConnections;
    }
  }
}

enum RuleAction {
  DOMAIN('DOMAIN'),
  DOMAIN_SUFFIX('DOMAIN-SUFFIX'),
  DOMAIN_KEYWORD('DOMAIN-KEYWORD'),
  DOMAIN_REGEX('DOMAIN-REGEX'),
  DOMAIN_WILDCARD('DOMAIN-WILDCARD'),
  GEOSITE('GEOSITE'),
  IP_CIDR('IP-CIDR'),
  IP_CIDR6('IP-CIDR6'),
  IP_SUFFIX('IP-SUFFIX'),
  IP_ASN('IP-ASN'),
  GEOIP('GEOIP'),
  SRC_GEOIP('SRC-GEOIP'),
  SRC_IP_ASN('SRC-IP-ASN'),
  SRC_IP_CIDR('SRC-IP-CIDR'),
  SRC_IP_SUFFIX('SRC-IP-SUFFIX'),
  DST_PORT('DST-PORT'),
  SRC_PORT('SRC-PORT'),
  IN_PORT('IN-PORT'),
  IN_TYPE('IN-TYPE'),
  IN_USER('IN-USER'),
  IN_NAME('IN-NAME'),
  PROCESS_PATH('PROCESS-PATH'),
  PROCESS_PATH_REGEX('PROCESS-PATH-REGEX'),
  PROCESS_PATH_WILDCARD('PROCESS-PATH-WILDCARD'),
  PROCESS_NAME('PROCESS-NAME'),
  PROCESS_NAME_REGEX('PROCESS-NAME-REGEX'),
  PROCESS_NAME_WILDCARD('PROCESS-NAME-WILDCARD'),
  UID('UID'),
  NETWORK('NETWORK'),
  DSCP('DSCP'),
  RULE_SET('RULE-SET'),
  AND('AND'),
  OR('OR'),
  NOT('NOT'),
  SUB_RULE('SUB-RULE'),
  MATCH('MATCH');

  final String value;

  const RuleAction(this.value);
}

extension RuleActionExt on RuleAction {
  bool get hasParams => [
    RuleAction.GEOIP,
    RuleAction.IP_ASN,
    RuleAction.SRC_IP_ASN,
    RuleAction.IP_CIDR,
    RuleAction.IP_CIDR6,
    RuleAction.IP_SUFFIX,
    RuleAction.RULE_SET,
  ].contains(this);

  bool get isSupported => switch (this) {
    RuleAction.PROCESS_PATH ||
    RuleAction.PROCESS_PATH_REGEX ||
    RuleAction.PROCESS_PATH_WILDCARD => !system.isAndroid,
    RuleAction.UID => system.isLinux,
    _ => true,
  };

  bool get isPortable => switch (this) {
    RuleAction.RULE_SET || RuleAction.SUB_RULE || RuleAction.MATCH => false,
    _ => true,
  };

  RuleCategory get category => RuleCategory.values.firstWhere(
    (item) => item.actions.contains(this),
    orElse: () => RuleCategory.other,
  );

  String get label => appLocalizations.ruleTypeName(name);

  String get desc => appLocalizations.ruleTypeDesc(name);
}

enum RuleCategory {
  domain([
    RuleAction.DOMAIN_SUFFIX,
    RuleAction.DOMAIN,
    RuleAction.DOMAIN_KEYWORD,
    RuleAction.DOMAIN_WILDCARD,
    RuleAction.DOMAIN_REGEX,
    RuleAction.GEOSITE,
  ]),
  ip([
    RuleAction.IP_CIDR,
    RuleAction.IP_SUFFIX,
    RuleAction.IP_ASN,
    RuleAction.GEOIP,
    RuleAction.SRC_IP_CIDR,
    RuleAction.SRC_IP_SUFFIX,
    RuleAction.SRC_IP_ASN,
    RuleAction.SRC_GEOIP,
  ]),
  process([
    RuleAction.PROCESS_NAME,
    RuleAction.PROCESS_NAME_WILDCARD,
    RuleAction.PROCESS_NAME_REGEX,
    RuleAction.PROCESS_PATH,
    RuleAction.PROCESS_PATH_WILDCARD,
    RuleAction.PROCESS_PATH_REGEX,
    RuleAction.UID,
  ]),
  other([
    RuleAction.DST_PORT,
    RuleAction.SRC_PORT,
    RuleAction.NETWORK,
    RuleAction.IN_PORT,
    RuleAction.IN_TYPE,
    RuleAction.IN_NAME,
    RuleAction.IN_USER,
    RuleAction.DSCP,
    RuleAction.RULE_SET,
    RuleAction.AND,
    RuleAction.OR,
    RuleAction.NOT,
    RuleAction.SUB_RULE,
    RuleAction.MATCH,
  ]);

  final List<RuleAction> actions;

  const RuleCategory(this.actions);

  String get label => switch (this) {
    RuleCategory.domain => appLocalizations.domain,
    RuleCategory.ip => appLocalizations.ip,
    RuleCategory.process => appLocalizations.process,
    RuleCategory.other => appLocalizations.other,
  };
}

enum RuleTarget { DIRECT, REJECT }

enum RuleScope {
  profile,
  managed,
  global;

  String get label => switch (this) {
    RuleScope.profile => appLocalizations.scopeProfile,
    RuleScope.managed => appLocalizations.scopeManaged,
    RuleScope.global => appLocalizations.scopeGlobal,
  };

  String get desc => switch (this) {
    RuleScope.profile => appLocalizations.scopeProfileDesc,
    RuleScope.managed => appLocalizations.scopeManagedDesc,
    RuleScope.global => appLocalizations.scopeGlobalDesc,
  };
}

enum RecoveryStrategy { compatible, override }

enum AppUpdateStatus { available, downloading, ready }

enum StartSwitchStyle { tonal, outlined }

enum DashboardPanel {
  zashboard('Zashboard'),
  metacubexd('MetaCubeXD'),
  yacd('Yacd');

  const DashboardPanel(this.label);

  final String label;
}

enum ProfileUsageStyle { single, bar, ring, concentric }

extension ProfileUsageStyleExt on ProfileUsageStyle {
  String get localizedName => switch (this) {
    ProfileUsageStyle.single => appLocalizations.usageStyleSingle,
    ProfileUsageStyle.bar => appLocalizations.usageStyleBar,
    ProfileUsageStyle.ring => appLocalizations.usageStyleRing,
    ProfileUsageStyle.concentric => appLocalizations.usageStyleConcentric,
  };
}

enum SidebarFlyoutEntry {
  resources,
  script,
  toolbox,
  theme,
  backupAndRecovery,
  hotkeyManagement,
  loopback,
  basicConfig,
  otherSettings,
  application,
  about;

  static List<SidebarFlyoutEntry> get supportedValues =>
      values.where((entry) => entry != loopback || system.isWindows).toList();

  String get localizedName => switch (this) {
    SidebarFlyoutEntry.resources => appLocalizations.resources,
    SidebarFlyoutEntry.script => appLocalizations.script,
    SidebarFlyoutEntry.toolbox => appLocalizations.toolbox,
    SidebarFlyoutEntry.theme => appLocalizations.theme,
    SidebarFlyoutEntry.backupAndRecovery => appLocalizations.backupAndRecovery,
    SidebarFlyoutEntry.hotkeyManagement => appLocalizations.hotkeyManagement,
    SidebarFlyoutEntry.loopback => appLocalizations.loopback,
    SidebarFlyoutEntry.basicConfig => appLocalizations.basicConfig,
    SidebarFlyoutEntry.otherSettings => appLocalizations.otherSettings,
    SidebarFlyoutEntry.application => appLocalizations.application,
    SidebarFlyoutEntry.about => appLocalizations.about,
  };
}

enum SidebarFlyoutDelay {
  fast(Duration(milliseconds: 50)),
  standard(Duration(milliseconds: 150)),
  slow(Duration(milliseconds: 400));

  final Duration duration;

  const SidebarFlyoutDelay(this.duration);
}

enum CacheTag { logs, rules, requests, proxiesList }

enum Language { yaml, javaScript }

enum NodeRole { landing, regular }

enum OverlayPhase {
  unloaded,
  idle,
  starting,
  connected,
  @JsonValue('needs-login')
  needsLogin,
  @JsonValue('needs-approval')
  needsApproval,
  error,
}

enum ImportOption { code, url, file }

enum ScrollPositionCacheKeys { tools, profiles, proxiesList, proxiesTabList }

enum DelayAnimationType {
  none,
  rotatingCircle,
  pulse,
  spinningLines,
  threeInOut,
  threeBounce,
  circle,
  fadingCircle,
  fadingFour,
  wave,
  doubleBounce,
  chasingDots,
  cubeGrid,
  dancingSquare,
  dualRing,
  fadingCube,
  fadingGrid,
  foldingCube,
  hourGlass,
  pianoWave,
  pouringHourGlass,
  pouringHourGlassRefined,
  pulsingGrid,
  pumpingHeart,
  ring,
  ripple,
  rotatingPlain,
  spinningCircle,
  squareCircle,
  wanderingCubes,
  waveSpinner,
}

enum MrsTapAction { viewRules, copyUrl }

enum StoreSpace { ip, speedTest, toolbox }

enum IpRiskLevel { low, medium, high, veryHigh }

enum IpRiskGroup { datacenter, blacklist, proxy }

enum ToolHistoryKey { route, dns, traceroute, iperf, mrs, localPing, ip }

enum IpRiskAmount { low, medium, high }

enum IpRiskShare { little, some, almostAll }

enum IpRiskConnection { server, vpn, publicProxy, tor, webProxy }

enum RouteCategory {
  ai,
  streaming,
  social,
  gaming,
  developer,
  finance,
  tech,
  other,
}

enum WallpaperEffect { top, clear, muted, blur, fade, original }

enum WallpaperPage {
  dashboard,
  proxyTab,
  profileTab,
  toolTab,
  connections,
  logs,
  toolbox,
  tools,
  proxies,
  profiles,
  settings,
  editor;

  static const tabs = {dashboard, proxyTab, profileTab, toolTab};
}

enum WallpaperSidebar { card, fade, none }

enum ActionStyle { plain, circle, group, capsule }
