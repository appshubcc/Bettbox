import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/clash/interface.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:intl/intl.dart';
import 'package:bett_box/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:synchronized/synchronized.dart';

@visibleForTesting
List<Group> buildGroups(String proxiesRaw) {
  final decoded = json.decode(proxiesRaw);
  if (decoded is! Map) return [];
  final names = (decoded['names'] as List? ?? const []).cast<String>();
  final types = (decoded['types'] as List? ?? const []).cast<String>();
  final rawGroups = (decoded['groups'] as List? ?? const [])
      .whereType<Map<dynamic, dynamic>>()
      .toList();
  final nows = <String, String>{
    for (final group in rawGroups)
      if (group['now'] case final String now) group['name'] as String: now,
  };
  final members = <int, Proxy>{};
  return [
    for (final group in rawGroups)
      if (GroupTypeExtension.getGroupType(group['type'] as String? ?? '')
          case final type?)
        Group(
          type: type,
          name: group['name'] as String,
          now: group['now'] as String?,
          hidden: group['hidden'] as bool?,
          testUrl: group['testUrl'] as String?,
          icon: group['icon'] as String? ?? '',
          all: [
            for (final index in (group['all'] as List? ?? const []).cast<int>())
              if (index >= 0 && index < names.length)
                members[index] ??= Proxy(
                  name: names[index],
                  type: types[index],
                  now: nows[names[index]],
                ),
          ],
        ),
  ];
}

class ClashCore {
  static ClashCore? _instance;
  late ClashHandlerInterface clashInterface;

  ClashCore._internal() {
    if (system.isAndroid) {
      clashInterface = clashLib!;
    } else {
      clashInterface = clashService!;
    }
  }

  factory ClashCore() {
    _instance ??= ClashCore._internal();
    return _instance!;
  }

  Future<bool> preload() {
    return clashInterface.preload();
  }

  static Future<void> initGeo() async {
    final homePath = await appPath.homeDirPath;
    final homeDir = Directory(homePath);
    if (!await homeDir.exists()) {
      await homeDir.create(recursive: true);
    }
    const geoFileNameList = [mmdbFileName, geoSiteFileName, asnFileName];
    try {
      for (final geoFileName in geoFileNameList) {
        final geoFile = File(join(homePath, geoFileName));
        if (await geoFile.exists()) continue;
        final data = await rootBundle.load('assets/data/$geoFileName');
        await geoFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      }
      await syncBundleMRS(homePath);
    } catch (e) {
      commonPrint.error('Init geo files failed: $e');
      exit(0);
    }
    try {
      final legacyConfigFile = File(join(homePath, 'config.yaml'));
      if (await legacyConfigFile.exists()) {
        await legacyConfigFile.delete();
      }
    } catch (_) {}
  }

  @visibleForTesting
  static Future<void> syncBundleMRS(String homePath) async {
    final bundleFile = File(join(homePath, bundleMRSFileName));
    final versionFile = File(join(homePath, '$bundleMRSFileName.version'));
    final packageInfo = globalState.packageInfo;
    final version = '${packageInfo.version}+${packageInfo.buildNumber}';
    final exists = await bundleFile.exists();
    if (exists &&
        await versionFile.exists() &&
        await versionFile.readAsString() == version) {
      return;
    }
    final tempFile = File(
      '${bundleFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    try {
      final data = await rootBundle.load('assets/data/$bundleMRSFileName');
      await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await tempFile.rename(bundleFile.path);
      await versionFile.writeAsString(version, flush: true);
    } catch (e) {
      if (!exists) rethrow;
      commonPrint.warn('Refresh $bundleMRSFileName failed: $e');
    } finally {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<bool> init() async {
    await initGeo();
    final homeDirPath = await appPath.homeDirPath;
    return await clashInterface.init(
      InitParams(homeDir: homeDirPath, version: globalState.appState.version),
    );
  }

  Future<bool> setState(CoreState state) async {
    return await clashInterface.setState(state);
  }

  Future<void> shutdown() async {
    await clashInterface.shutdown();
  }

  FutureOr<bool> get isInit => clashInterface.isInit;

  FutureOr<String> validateConfig(
    String data, {
    String? ageSecretKey,
    SetupParams? setup,
  }) {
    return clashInterface.validateConfig(
      data,
      ageSecretKey: ageSecretKey,
      setup: setup,
    );
  }

  Future<String> importProfile({
    required String source,
    required String output,
    List<String>? encodings,
    required String ageSecretKey,
    required bool validate,
    SetupParams? setup,
  }) {
    return clashInterface.importProfile(
      json.encode({
        'source': source,
        'output': output,
        'decompress': encodings != null,
        'encodings': encodings ?? const <String>[],
        'age-secret-key': ageSecretKey,
        'validate': validate,
        'setup': ?setup,
      }),
    );
  }

  Future<String> getRuntimeConfig(SetupParams setupParams) async {
    final res = await clashInterface.getRuntimeConfig(setupParams);
    if (res.isError) {
      throw res.message;
    }
    return res.data?.toString() ?? '';
  }

  Future<({String yaml, String uri})> getProxyConfig(
    SetupParams setupParams,
    String name,
  ) async {
    final res = await clashInterface.getProxyConfig(setupParams, name);
    if (res.isError) {
      throw res.message;
    }
    final data = json.decode(res.data as String) as Map<String, Object?>;
    return (
      yaml: data['yaml'] as String? ?? '',
      uri: data['uri'] as String? ?? '',
    );
  }

  Future<bool> updateExpandedProvider(
    Profile profile,
    String name, {
    String? content,
  }) async {
    final res = await clashInterface.updateExpandedProvider(
      json.encode({
        'path': await appPath.getProfilePath(profile.id),
        'age-secret-key': profile.ageSecretKey ?? '',
        'providers-path': await appPath.getProvidersDirPath(profile.id),
        'name': name,
        'content': ?content,
      }),
    );
    if (res.isError) {
      throw res.message;
    }
    final data = res.data;
    return data is Map && data['changed'] == true;
  }

  Future<void> exportConfig(
    String id,
    String output, {
    String? ageSecretKey,
    bool expandProviders = false,
    bool refresh = false,
    bool nodeDns = false,
    List<Map<String, dynamic>> nodes = const [],
  }) async {
    final res = await clashInterface.exportConfig(
      await appPath.getProfilePath(id),
      output,
      ageSecretKey: ageSecretKey,
      providersPath: expandProviders
          ? await appPath.getProvidersDirPath(id)
          : null,
      refresh: refresh,
      nodeDns: nodeDns,
      nodes: nodes,
    );
    if (res.isError) {
      throw res.message;
    }
  }

  Future<BundleReport> mergeProfiles({
    required String output,
    required List<({String prefix, String path})> members,
    SetupParams? setup,
    bool nodesOnly = false,
  }) async {
    final res = await clashInterface.mergeProfiles(
      json.encode({
        'output': output,
        'members': [
          for (final member in members)
            {'prefix': member.prefix, 'path': member.path},
        ],
        'setup': ?setup,
        'nodes-only': nodesOnly,
      }),
    );
    if (res.isError) {
      throw res.message;
    }
    return BundleReport.fromJson(
      json.decode(res.data as String) as Map<String, Object?>,
    );
  }

  FutureOr<String> decryptAgeConfig(String data, String ageSecretKey) {
    return clashInterface.decryptAgeConfig(data, ageSecretKey);
  }

  Future<String> updateConfig(UpdateParams updateParams) async {
    return await clashInterface.updateConfig(updateParams);
  }

  Future<SetupResult> setupConfig(SetupParams setupParams) async {
    return await clashInterface.setupConfig(setupParams);
  }

  Future<List<Group>> getProxiesGroups() async {
    final proxiesRaw = await clashInterface.getProxies();
    if (proxiesRaw.isEmpty) return [];
    return Isolate.run<List<Group>>(() => buildGroups(proxiesRaw));
  }

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    return await clashInterface.changeProxy(changeProxyParams);
  }

  Future<Mode> getMode() async {
    final modeStr = await clashInterface.getMode();
    return Mode.values.firstWhere(
      (m) => m.name == modeStr.toLowerCase(),
      orElse: () => Mode.rule,
    );
  }

  Future<List<TrackerInfo>?> getConnections() async {
    final res = await clashInterface.getConnections();
    if (res.isEmpty) {
      return null;
    }
    try {
      return await Isolate.run<List<TrackerInfo>>(() {
        final connectionsRaw = json.decode(res) as List? ?? [];
        return connectionsRaw
            .map((e) => TrackerInfo.fromJson(e as Map<String, Object?>))
            .toList();
      });
    } catch (e) {
      commonPrint.warn('Parse connections failed: $e');
      return null;
    }
  }

  ConnectionsSummary _connectionsSummary = const ConnectionsSummary();
  DateTime? _connectionsSummaryAt;

  Future<ConnectionsSummary> getConnectionsSummary({Duration? maxAge}) async {
    final at = _connectionsSummaryAt;
    if (maxAge != null &&
        at != null &&
        DateTime.now().difference(at) < maxAge) {
      return _connectionsSummary;
    }
    final res = await clashInterface.getConnectionsSummary();
    var summary = const ConnectionsSummary();
    if (res.isNotEmpty) {
      final decoded = json.decode(res);
      if (decoded is Map) {
        summary = ConnectionsSummary.fromJson(
          Map<String, Object?>.from(decoded),
        );
      }
    }
    _connectionsSummary = summary;
    _connectionsSummaryAt = DateTime.now();
    return summary;
  }

  void _forget(FutureOr<Object?> request, String name) {
    Future.value(request).then<void>(
      (_) {},
      onError: (Object e) => commonPrint.debug('$name ignored: $e'),
    );
  }

  void setForeground(bool value) {
    _forget(clashInterface.setForeground(value), 'setForeground');
  }

  void closeConnection(String id) {
    _forget(clashInterface.closeConnection(id), 'closeConnection');
  }

  Future<void> closeConnections() async {
    await clashInterface.closeConnections();
  }

  Future<void> closeGroupConnections(String groupName) async {
    await clashInterface.closeGroupConnections(groupName);
  }

  Future<bool> checkDialerUdp(String name) async =>
      await clashInterface.checkDialerUdp(name);

  void resetConnections() {
    _forget(clashInterface.resetConnections(), 'resetConnections');
  }

  Future<List<ExternalProvider>> getExternalProviders() async {
    final externalProvidersRawString = await clashInterface
        .getExternalProviders();
    if (externalProvidersRawString.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<ExternalProvider>>(() {
        final externalProviders =
            (json.decode(externalProvidersRawString) as List<dynamic>)
                .map(
                  (item) =>
                      ExternalProvider.fromJson(item as Map<String, Object?>),
                )
                .toList();
        return externalProviders;
      });
    } catch (e) {
      commonPrint.warn('Parse providers failed: $e');
      return [];
    }
  }

  Future<ExternalProvider?> getExternalProvider(
    String externalProviderName,
  ) async {
    final externalProvidersRawString = await clashInterface.getExternalProvider(
      externalProviderName,
    );
    if (externalProvidersRawString.isEmpty) {
      return null;
    }
    try {
      return ExternalProvider.fromJson(
        json.decode(externalProvidersRawString) as Map<String, Object?>,
      );
    } catch (e) {
      commonPrint.warn('Parse provider failed: $e');
      return null;
    }
  }

  Future<String> updateGeoData(UpdateGeoDataParams params) {
    return clashInterface.updateGeoData(params);
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return clashInterface.sideLoadExternalProvider(
      providerName: providerName,
      data: data,
    );
  }

  Future<String> updateExternalProvider({required String providerName}) async {
    return clashInterface.updateExternalProvider(providerName);
  }

  Future<String> parseExternalProviderContent(String providerName) {
    return clashInterface.parseExternalProviderContent(providerName);
  }

  Future<bool> startListener() => clashInterface.startListener();

  Future<void> stopListener() async {
    await clashInterface.stopListener();
  }

  Future<Delay> getDelay(String url, String proxyName) async {
    final data = await clashInterface.asyncTestDelay(url, proxyName);
    if (data.isEmpty) {
      throw Exception('Empty delay response');
    }
    try {
      return Delay.fromJson(json.decode(data) as Map<String, Object?>);
    } catch (e) {
      commonPrint.warn('Parse delay failed: $e');
      rethrow;
    }
  }

  Future<List<Delay>> getDelays(
    List<({String name, String url})> targets, {
    required int concurrency,
  }) async {
    if (targets.isEmpty) return const [];
    final effective = concurrency.clamp(1, maxDelayTestConcurrency);
    final rounds = (targets.length / effective).ceil();
    final data = await clashInterface.asyncTestDelays(
      json.encode({
        'targets': [
          for (final target in targets)
            {'name': target.name, 'url': target.url},
        ],
        'timeout': httpTimeoutDuration.inMilliseconds,
        'concurrency': effective,
      }),
      (httpTimeoutDuration + const Duration(seconds: 1)) * rounds +
          const Duration(seconds: 10),
    );
    if (data.isEmpty) return const [];
    final decoded = json.decode(data);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map) Delay.fromJson(Map<String, Object?>.from(item)),
    ];
  }

  Future<int> getProxyCount(String id, {String? ageSecretKey}) async {
    final profilePath = await appPath.getProfilePath(id);
    final res = await clashInterface.getConfig(
      profilePath,
      ageSecretKey: ageSecretKey,
      count: true,
      providersPath: await appPath.getProvidersDirPath(id),
    );
    if (!res.isSuccess) {
      throw res.message;
    }
    return switch (res.data) {
      final int count => count,
      _ => throw 'Invalid proxy count: ${res.data}',
    };
  }

  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
    List<String> disabledGroups = const [],
    bool snippet = false,
  }) async {
    final profilePath = await appPath.getProfilePath(id);
    final res = await clashInterface.getConfig(
      profilePath,
      ageSecretKey: ageSecretKey,
      disabledGroups: disabledGroups,
      snippet: snippet,
    );
    if (res.isSuccess) {
      final data = res.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return <String, dynamic>{};
    } else {
      throw res.message;
    }
  }

  Future<Traffic> getTraffic() async {
    final trafficString = await clashInterface.getTraffic();
    if (trafficString.isEmpty) {
      return Traffic();
    }
    try {
      return Traffic.fromMap(
        json.decode(trafficString) as Map<String, dynamic>,
      );
    } catch (e) {
      commonPrint.warn('Parse traffic failed: $e');
      return Traffic();
    }
  }

  Future<IpInfo?> getCountryCode(String ip) async {
    final countryCode = await clashInterface.getCountryCode(ip);
    if (countryCode.isEmpty) {
      return null;
    }
    return IpInfo(ip: ip, countryCode: countryCode);
  }

  Future<({Traffic now, Traffic total})> getTrafficSnapshot() async {
    final value = await clashInterface.getTrafficSnapshot();
    if (value.isNotEmpty) {
      try {
        final decoded = json.decode(value) as Map<String, dynamic>;
        return (
          now: Traffic.fromMap(decoded['now'] as Map<String, dynamic>),
          total: Traffic.fromMap(decoded['total'] as Map<String, dynamic>),
        );
      } catch (e) {
        commonPrint.warn('Parse traffic snapshot failed: $e');
      }
    }
    return (now: Traffic(), total: Traffic());
  }

  Future<int> getMemory() async {
    final value = await clashInterface.getMemory();
    if (value.isEmpty) {
      return 0;
    }
    return int.parse(value);
  }

  Future<CoreStatus?> getCoreStatus() async {
    final value = await clashInterface.getCoreStatus();
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return CoreStatus.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<List<CoreInterface>> getInterfaces() async {
    final value = await clashInterface.getInterfaces();
    if (value.isEmpty) {
      return [];
    }
    final decoded = json.decode(value);
    if (decoded is! List) {
      return [];
    }
    return [
      for (final item in decoded)
        if (item is Map)
          CoreInterface.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  SpeedTestState? _decodeSpeedTestState(String value) {
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return SpeedTestState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<SpeedTestState?> startSpeedTest({
    required SpeedTestSettings settings,
    required String proxy,
  }) async {
    final value = await clashInterface.startSpeedTest(
      json.encode(settings.toParams(proxy)),
    );
    return _decodeSpeedTestState(value);
  }

  Future<SpeedTestState?> probeSpeedTest({
    required SpeedTestSettings settings,
    required String proxy,
  }) async {
    final isZh = Intl.getCurrentLocale().toLowerCase().startsWith('zh');
    final value = await clashInterface.probeSpeedTest(
      json.encode({...settings.toParams(proxy), 'lang': isZh ? 'zh-CN' : ''}),
    );
    return _decodeSpeedTestState(value);
  }

  Future<List<SpeedTestNode>> getSpeedTestServers({
    required String proxy,
    String search = '',
  }) async {
    final value = await clashInterface.getSpeedTestServers(
      json.encode({'proxy': proxy, 'search': search}),
    );
    if (value.isEmpty) return const [];
    final decoded = json.decode(value);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map)
          SpeedTestNode.fromJson(Map<String, Object?>.from(item)),
    ];
  }

  Future<void> cancelSpeedTest() async {
    await clashInterface.cancelSpeedTest();
  }

  Future<StunTestState?> startStunTest({
    required String server,
    required String proxy,
  }) async {
    final value = await clashInterface.startStunTest(
      json.encode({'server': server, 'proxy': proxy}),
    );
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return StunTestState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelStunTest() async {
    await clashInterface.cancelStunTest();
  }

  Future<IperfServerInfo> startIperfServer(int port) async {
    final value = await clashInterface.startIperfServer(
      json.encode({'port': port}),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return const IperfServerInfo(error: 'listen');
    return IperfServerInfo.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> stopIperfServer() async {
    await clashInterface.stopIperfServer();
  }

  Future<IperfState?> startIperfClient({
    required List<String> hosts,
    required int port,
    required IperfOptions options,
  }) async {
    final value = await clashInterface.startIperfClient(
      json.encode({
        'hosts': hosts,
        'port': port,
        'protocol': options.protocol.name,
        'direction': options.direction.name,
        'parallel': options.parallel,
        'duration': options.duration,
        'bandwidth': options.protocol == IperfProtocol.udp
            ? options.bandwidth * 1e6
            : 0,
      }),
      Duration(seconds: options.duration + 45),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return null;
    return IperfState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelIperfClient() async {
    await clashInterface.cancelIperfClient();
  }

  Future<LocalPingState?> startLocalPing({
    required String target,
    required LocalPingOptions options,
  }) async {
    final value = await clashInterface.startLocalPing(
      json.encode({
        'target': target,
        'protocol': options.protocol.name,
        'port': options.port,
        'count': options.count,
        'interval': options.interval,
        'size': options.size,
      }),
      Duration(milliseconds: options.count * options.interval) +
          const Duration(seconds: 30),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return null;
    return LocalPingState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelLocalPing() async {
    await clashInterface.cancelLocalPing();
  }

  Future<TracerouteState?> startTraceroute({
    required String target,
    required TracerouteOptions options,
  }) async {
    final value = await clashInterface.startTraceroute(
      json.encode({'target': target, 'count': options.count}),
      Duration(seconds: options.count + 30),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return null;
    return TracerouteState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelTraceroute() async {
    await clashInterface.cancelTraceroute();
  }

  Future<Map<String, Object?>> _toolboxJson(
    ActionMethod method, {
    String data = '',
  }) async {
    final value = await clashInterface.toolboxInvoke(method, data: data);
    if (value.isEmpty) return {};
    final decoded = json.decode(value);
    return decoded is Map ? Map<String, Object?>.from(decoded) : {};
  }

  Future<Map<String, Object?>> parseNodes(String text) =>
      _toolboxJson(ActionMethod.parseNodes, data: text);

  Future<Map<String, Object?>> testNode(
    Map<String, dynamic> proxy, {
    String? dialer,
  }) => _toolboxJson(
    ActionMethod.testNode,
    data: json.encode({'proxy': proxy, 'dialer': ?dialer}),
  );

  Future<Map<String, Object?>> registerWarp() =>
      _toolboxJson(ActionMethod.registerWarp);

  Future<DelayHistory> getDelayHistory({
    required String name,
    required String url,
    String? member,
    List<DelayRankTarget> members = const [],
  }) async => DelayHistory.fromJson(
    await _toolboxJson(
      ActionMethod.getDelayHistory,
      data: json.encode({
        'name': name,
        'url': url,
        'member': ?member,
        'members': members,
      }),
    ),
  );

  Future<List<DelayRankItem>> getDelayRanking(
    List<DelayRankTarget> members,
  ) async {
    if (members.isEmpty) return const [];
    final value = await clashInterface.toolboxInvoke(
      ActionMethod.getDelayRanking,
      data: json.encode({'members': members}),
    );
    if (value.isEmpty) return const [];
    final decoded = json.decode(value);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map)
          DelayRankItem.fromJson(Map<String, Object?>.from(item)),
    ];
  }

  Future<DelayHistoryUsage> getDelayHistoryUsage() async =>
      DelayHistoryUsage.fromJson(
        await _toolboxJson(ActionMethod.getDelayHistoryUsage),
      );

  Future<void> clearDelayHistory() async {
    await clashInterface.toolboxInvoke(ActionMethod.clearDelayHistory);
  }

  Future<void> clearDelayScope(String profilePath) async {
    await clashInterface.toolboxInvoke(
      ActionMethod.clearDelayScope,
      data: profilePath,
    );
  }

  Future<OverlayStatus> getOverlayStatus(
    String id, {
    bool activate = false,
  }) async => OverlayStatus.fromJson(
    await _toolboxJson(
      ActionMethod.getOverlayStatus,
      data: json.encode({'id': id, 'activate': activate}),
    ),
  );

  Future<void> pruneOverlay(List<String> ids) => clashInterface.toolboxInvoke(
    ActionMethod.pruneOverlay,
    data: json.encode(ids),
  );

  Future<RouteTraceResult> routeTrace({
    required String target,
    required String network,
    required int port,
  }) async => RouteTraceResult.fromJson(
    await _toolboxJson(
      ActionMethod.routeTrace,
      data: json.encode({'target': target, 'network': network, 'port': port}),
    ),
  );

  Future<DnsQueryResult> dnsQuery({
    required String domain,
    required String type,
    required String mode,
    String server = '',
  }) async => DnsQueryResult.fromJson(
    await _toolboxJson(
      ActionMethod.dnsQuery,
      data: json.encode({
        'domain': domain,
        'type': type,
        'mode': mode,
        'server': server,
      }),
    ),
  );

  Future<DnsTraceResult> dnsTrace(String domain) async =>
      DnsTraceResult.fromJson(
        await _toolboxJson(ActionMethod.dnsTrace, data: domain),
      );

  Future<MrsPrepareResult> mrsPrepare() async =>
      MrsPrepareResult.fromJson(await _toolboxJson(ActionMethod.mrsPrepare));

  Future<MrsLookupResult> mrsLookup(
    String target, {
    bool resolve = true,
  }) async => MrsLookupResult.fromJson(
    await _toolboxJson(
      ActionMethod.mrsLookup,
      data: json.encode({'target': target, 'resolve': resolve}),
    ),
  );

  Future<String> mrsDump(String file) =>
      clashInterface.toolboxInvoke(ActionMethod.mrsDump, data: file);

  Future<void> cancelMrsLookup() async {
    await clashInterface.toolboxInvoke(ActionMethod.cancelMrsLookup);
  }

  Future<TrafficStatsResult> getTrafficStats({
    required String start,
    required String end,
    int top = 50,
    String host = '',
  }) async => TrafficStatsResult.fromJson(
    await _toolboxJson(
      ActionMethod.getTrafficStats,
      data: json.encode({'start': start, 'end': end, 'top': top, 'host': host}),
    ),
  );

  Future<void> clearTrafficStats() async {
    await clashInterface.toolboxInvoke(ActionMethod.clearTrafficStats);
  }

  Future<String> storeGet(StoreSpace space, String key) =>
      clashInterface.toolboxInvoke(
        ActionMethod.storeGet,
        data: json.encode({'ns': space.name, 'key': key}),
      );

  Future<bool> storeSet(
    StoreSpace space,
    String key,
    Object data, {
    int? time,
  }) async =>
      await clashInterface.toolboxInvoke(
        ActionMethod.storeSet,
        data: json.encode({
          'ns': space.name,
          'key': key,
          'data': data,
          'time': ?time,
        }),
      ) ==
      'true';

  Future<String> storeList(StoreSpace space) =>
      clashInterface.toolboxInvoke(ActionMethod.storeList, data: space.name);

  Future<void> storeClear(StoreSpace space) async {
    await clashInterface.toolboxInvoke(
      ActionMethod.storeClear,
      data: space.name,
    );
  }

  int _toolProxyUsers = 0;
  final Lock _toolProxyLock = Lock();

  Future<int> startToolProxy({bool acquire = true}) {
    if (acquire) _toolProxyUsers++;
    return _toolProxyLock.synchronized(() async {
      final value = await clashInterface.toolboxInvoke(
        ActionMethod.startToolProxy,
      );
      return int.tryParse(value) ?? 0;
    });
  }

  String toolProxyRoute(String proxyName, int port) {
    final user = utf8
        .encode(proxyName)
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'PROXY $user:x@127.0.0.1:$port';
  }

  Future<void> stopToolProxy() {
    if (_toolProxyUsers > 0) _toolProxyUsers--;
    return _toolProxyLock.synchronized(() async {
      if (_toolProxyUsers > 0) return;
      await clashInterface
          .toolboxInvoke(ActionMethod.stopToolProxy)
          .timeout(const Duration(seconds: 1), onTimeout: () => '');
    });
  }

  Future<AgeCryptResult> ageCrypt({
    required bool encrypt,
    required String data,
    required List<String> keys,
  }) async => AgeCryptResult.fromJson(
    await _toolboxJson(
      ActionMethod.ageCrypt,
      data: json.encode({
        'mode': encrypt ? 'encrypt' : 'decrypt',
        'data': data,
        'keys': keys,
      }),
    ),
  );

  void resetTraffic() {
    clashInterface.resetTraffic();
  }

  void startLog() {
    clashInterface.startLog();
  }

  void stopLog() {
    clashInterface.stopLog();
  }

  Future<List<Log>> getLogs() async {
    final res = await clashInterface.getLogs();
    if (res.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<Log>>(() {
        final logsRaw = json.decode(res) as List? ?? [];
        return logsRaw.map((e) => Log.core(e as Map<String, Object?>)).toList();
      });
    } catch (e) {
      commonPrint.warn('Parse logs failed: $e');
      return [];
    }
  }

  void clearLogs() {
    _forget(clashInterface.clearLogs(), 'clearLogs');
  }

  Future<List<TrackerInfo>> getRequests() async {
    final res = await clashInterface.getRequests();
    if (res.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<TrackerInfo>>(() {
        final requestsRaw = json.decode(res) as List? ?? [];
        return requestsRaw
            .map((e) => TrackerInfo.fromJson(e as Map<String, Object?>))
            .toList();
      });
    } catch (e) {
      commonPrint.warn('Parse requests failed: $e');
      return [];
    }
  }

  void startTrackRequests() {
    clashInterface.startTrackRequests();
  }

  void stopTrackRequests() {
    clashInterface.stopTrackRequests();
  }

  void clearRequests() {
    _forget(clashInterface.clearRequests(), 'clearRequests');
  }

  Future<bool> requestGc({bool forceFreeOSMemory = false, bool purge = true}) {
    return clashInterface.forceGc(
      forceFreeOSMemory: forceFreeOSMemory,
      purge: purge,
    );
  }

  Future<void> flushFakeIP() async {
    await clashInterface.flushFakeIP();
  }

  Future<void> flushDnsCache() async {
    await clashInterface.flushDnsCache();
  }

  Future<Map<String, String>> generateAgeKeyPair({bool hybrid = false}) {
    return clashInterface.generateAgeKeyPair(hybrid: hybrid);
  }

  Future<Result<String>> convertAgeSecretKeyToPublicKey(String secretKey) {
    return clashInterface.convertAgeSecretKeyToPublicKey(secretKey);
  }

  Future<void> destroy() async {
    await clashInterface.destroy();
  }
}

final clashCore = ClashCore();
