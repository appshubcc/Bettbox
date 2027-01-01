import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:bett_box/models/models.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'js_runtime_manager.dart';
import 'path.dart';
import 'request.dart';
import 'route_icon.dart';
import 'string.dart';

const managedScriptId = 'managed';
const managedAnchorGroup = 'AdBlock';
const managedDefaultGroup = '默认代理';
const managedManualGroup = '手动选择';
const managedDirectGroup = '直连';
const managedRateGroupOption = '生成高低倍率组';
const managedFilterLowRateOption = '过滤低倍率节点';
const managedFilterHighRateOption = '过滤高倍率节点';
const managedLowRateGroup = '低倍率节点';
const managedHighRateGroup = '高倍率节点';
const managedOtherRegionGroup = '其他节点';
const managedOtherRegionIcon = 'common/WorldMap.svg';
const managedRateGroupIcons = {
  managedLowRateGroup: 'common/Available.svg',
  managedHighRateGroup: 'common/Airport.svg',
};
const managedBuiltinRuleSets = <String, List<String>>{
  'AI': ['geosite:category-ai-!cn', 'geoip:openai'],
  'YouTube': ['geosite:youtube'],
  'FCM': ['geosite:googlefcm'],
  'Google': ['geosite:google', 'geoip:google'],
  'Telegram': ['geosite:telegram', 'geoip:telegram'],
  'GitHub': ['geosite:github'],
  'Microsoft': ['geosite:microsoft', 'geoip:microsoft'],
  'Apple': ['geosite:apple', 'geoip:apple'],
  'Steam': ['geosite:steam', 'geoip:steam'],
  'TikTok': ['geosite:tiktok', 'geoip:tiktok'],
  'Twitter': ['geosite:twitter', 'geoip:twitter'],
  'Meta': ['geosite:meta', 'geoip:facebook'],
  'Netflix': ['geosite:netflix', 'geoip:netflix'],
  'PikPak': ['geosite:pikpak'],
  'Spotify': ['geosite:spotify', 'geoip:spotify'],
  'Crypto': ['geosite:category-cryptocurrency'],
  'AdBlock': ['geosite:category-ads'],
};
const managedDirectRuleSets = <String, List<String>>{
  'RULE-SET,geolocation-cn,直连': ['geosite:geolocation-cn'],
  'RULE-SET,microsoft_cn,直连': ['geosite:microsoft@cn'],
  'RULE-SET,games_cn,直连': ['geosite:category-games@cn'],
  'RULE-SET,games_download_cn,直连': [
    'geosite:category-game-platforms-download@cn',
  ],
  'RULE-SET,apple_cn,直连': ['geosite:apple@cn'],
  'RULE-SET,nvidia_cn,直连': ['geosite:nvidia@cn'],
  'RULE-SET,synology,直连': ['geosite:synology'],
  'RULE-SET,cn_ip,直连': ['geoip:cn'],
};
final _managedChinaDnsSets = {
  'geosite:cn',
  for (final sets in managedDirectRuleSets.values)
    for (final key in sets)
      if (key.startsWith('geosite:')) key,
};
const _managedScriptAsset = 'assets/scripts/managed.js';
const _routeCatalogAsset = 'assets/scripts/routing.json';
const _routeIconBaseUrl =
    'https://cdn.jsdelivr.net/gh/appshubcc/Qure_Style_SVG@main/icon/svg/';
const _routeIconCommonDir = 'common/';
const _routeIconAssetDir = 'assets/route_svg/';
final _catalogSetPattern = RegExp(r'^(geosite|geoip):(.+)$');
Set<String> _bundledRouteIcons = const {};
Future<void>? _bundledRouteIconsLoad;

Future<void> loadBundledRouteIcons() => _bundledRouteIconsLoad ??= () async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  _bundledRouteIcons = {
    for (final asset in manifest.listAssets())
      if (asset.startsWith(_routeIconAssetDir))
        asset.substring(_routeIconAssetDir.length),
  };
}();

String? routeIconAsset(String? url) {
  if (url == null || !url.startsWith(_routeIconBaseUrl)) return null;
  final icon = Uri.tryParse(url)?.pathSegments.lastOrNull;
  if (icon == null || !_bundledRouteIcons.contains(icon)) return null;
  return '$_routeIconAssetDir$icon';
}

final _prefixStart = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _prefixPattern = RegExp(
  r'^(?:\p{Script=Han}{1,2}|(?:(?!\p{Script=Han})[\p{L}\p{N}])+)',
  unicode: true,
);

String bundlePrefixOf(String label) {
  final text = label.trim();
  final start = text.indexOf(_prefixStart);
  if (start < 0) return text;
  return _prefixPattern.firstMatch(text.substring(start))?.group(0) ?? text;
}

const _mirrorHost = 'cdn.jsdelivr.net';
const _jsdelivrHosts = {
  'cdn.jsdelivr.net',
  'fastly.jsdelivr.net',
  'gcore.jsdelivr.net',
  'testingcf.jsdelivr.net',
  'cdn.jsdmirror.com',
};

String mirrorUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return url;
  if (_jsdelivrHosts.contains(uri.host)) {
    return uri.replace(scheme: 'https', host: _mirrorHost).toString();
  }
  final segments = uri.pathSegments;
  final (owner, repo, rest) = switch (uri.host) {
    'raw.githubusercontent.com' when segments.length >= 4 => (
      segments[0],
      segments[1],
      segments.sublist(2),
    ),
    'github.com'
        when segments.length >= 5 &&
            (segments[2] == 'blob' || segments[2] == 'raw') =>
      (segments[0], segments[1], segments.sublist(3)),
    _ => (null, null, const <String>[]),
  };
  if (owner == null || repo == null) return url;
  final heads = rest.length >= 4 && rest[0] == 'refs' && rest[1] == 'heads';
  final branch = heads ? rest[2] : rest[0];
  final path = (heads ? rest.sublist(3) : rest.sublist(1)).join('/');
  return 'https://$_mirrorHost/gh/$owner/$repo@$branch/$path';
}

String? routeIconUrl(String? icon) {
  if (icon == null || icon.isEmpty) return null;
  if (icon.startsWith('http://') || icon.startsWith('https://')) {
    return mirrorUrl(icon);
  }
  final path = icon.contains('/') ? icon : '$_routeIconCommonDir$icon';
  return '$_routeIconBaseUrl${path.split('/').map(Uri.encodeComponent).join('/')}';
}

const builtInIconSetId = 'qure';

IconSet routeIconSet(RouteCatalog catalog) => IconSet(
  id: builtInIconSetId,
  name: 'Qure Style SVG',
  icons: [
    for (final icon in catalog.icons)
      if (routeIconUrl(icon) case final url?) IconSetIcon(name: icon, url: url),
  ],
);

String routeIconValue(String url) {
  if (!url.startsWith(_routeIconBaseUrl)) return url;
  final path = Uri.decodeComponent(url.substring(_routeIconBaseUrl.length));
  return path.startsWith(_routeIconCommonDir)
      ? path.substring(_routeIconCommonDir.length)
      : path;
}

List<String> managedRegions(
  RouteCatalog catalog,
  List<String>? enabled, [
  List<CustomRegion> customRegions = const [],
]) => [
  for (final region in catalog.regions)
    if (enabled?.contains(region.name) ?? region.preset) region.name,
  for (final region in customRegions)
    if (enabled?.contains(region.name) ?? true) region.name,
];

List<String> managedRateGroups(Map<String, bool> options) {
  if (options[managedRateGroupOption] != true) return const [];
  return [
    if (options[managedFilterLowRateOption] != true) managedLowRateGroup,
    if (options[managedFilterHighRateOption] != true) managedHighRateGroup,
  ];
}

List<String> orderManagedGroups({
  required List<String> presets,
  required List<String> customs,
  required List<String> saved,
  List<String> regions = const [],
  List<String> tail = const [],
}) {
  final groups = [...presets];
  final anchor = groups.indexOf(managedAnchorGroup);
  groups.insertAll(anchor < 0 ? groups.length : anchor, customs);
  groups.addAll(regions);
  final bodyCount = groups.length;
  groups.addAll(tail);
  if (saved.isEmpty) return groups;
  final rank = {for (final (index, name) in saved.indexed) name: index};
  final tailKey = saved.length.toDouble();
  var last = -1.0;
  final keyed = <({String name, int index, double key})>[];
  for (final (index, name) in groups.indexed) {
    final order = rank[name];
    if (index < bodyCount) {
      if (order != null) last = order.toDouble();
      keyed.add((
        name: name,
        index: index,
        key: order?.toDouble() ?? last + 0.5,
      ));
    } else {
      keyed.add((name: name, index: index, key: order?.toDouble() ?? tailKey));
    }
  }
  keyed.sort(
    (a, b) => a.key != b.key ? a.key.compareTo(b.key) : a.index - b.index,
  );
  return [for (final entry in keyed) entry.name];
}

class CustomRuleSet {
  static const domain = 'domain';
  static const ipcidr = 'ipcidr';
  static const classical = 'classical';
  static const behaviors = [domain, ipcidr, classical];
  static final _ipPattern = RegExp(
    r'geoip|ipcidr|(^|[/_.-])ip([/_.-]|$)',
    caseSensitive: false,
  );
  static final _extensionPattern = RegExp(
    r'\.(mrs|ya?ml|txt|list|conf)$',
    caseSensitive: false,
  );
  static final _tagPattern = RegExp(r'[^\p{L}\p{N}_-]', unicode: true);

  final String behavior;
  final String url;

  const CustomRuleSet({required this.behavior, required this.url});

  static CustomRuleSet? parse(String key) {
    for (final behavior in behaviors) {
      if (key.startsWith('$behavior:')) {
        return CustomRuleSet(
          behavior: behavior,
          url: key.substring(behavior.length + 1),
        );
      }
    }
    return null;
  }

  static List<String> extensionsOf(String behavior) => [
    if (behavior != classical) '.mrs',
    '.yaml',
    '.list',
    '.txt',
  ];

  static bool isValidUrl(String value) {
    if (value.trim().isFileUrl) return true;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static String guessBehavior(String url) =>
      _ipPattern.hasMatch(Uri.tryParse(url.trim())?.path ?? '')
      ? ipcidr
      : domain;

  bool get ip => behavior == ipcidr;

  bool get supported => behavior != classical || format != 'mrs';

  String get key => '$behavior:$url';

  String get format {
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    if (path.endsWith('.mrs')) return 'mrs';
    if (path.endsWith('.yaml') || path.endsWith('.yml')) return 'yaml';
    return 'text';
  }

  String get name {
    final uri = Uri.tryParse(url);
    final file =
        uri?.pathSegments.lastWhere(
          (segment) => segment.isNotEmpty,
          orElse: () => '',
        ) ??
        '';
    final name = file.replaceFirst(_extensionPattern, '');
    return name.isEmpty ? uri?.host ?? url : name;
  }

  String get tag => name.replaceAll(_tagPattern, '_');
}

class RouteCatalogIndex {
  final RouteCatalog catalog;
  final Map<String, RouteRuleSet> sets;
  final Map<String, String> icons;
  final Map<String, int> _setIndices;
  final Map<int, Set<int>> _ancestorsCache = {};
  final Set<String> _names;
  final Map<String, String> _aliases;
  final List<String> _sortedAliasKeys;
  final Map<String, String> _serviceSets;

  RouteCatalogIndex(this.catalog)
    : sets = {for (final set in catalog.sets) set.key: set},
      icons = routeIconIndex(catalog.icons),
      _setIndices = {
        for (final (index, set) in catalog.sets.indexed) set.key: index,
      },
      _names = catalog.icons.toSet(),
      _aliases = _buildAliases(catalog, catalog.icons.toSet()),
      _sortedAliasKeys = _buildSortedAliasKeys(
        _buildAliases(catalog, catalog.icons.toSet()),
      ),
      _serviceSets = {
        for (final service in catalog.services)
          if (service.icon case final icon? when icon.isNotEmpty)
            for (final key in service.sets) key: icon,
      };

  Set<int> _ancestors(int index) {
    final cached = _ancestorsCache[index];
    if (cached != null) return cached;
    final result = <int>{};
    for (final parent in catalog.sets[index].parents) {
      if (parent >= 0 && parent < catalog.sets.length && result.add(parent)) {
        result.addAll(_ancestors(parent));
      }
    }
    return _ancestorsCache[index] = result;
  }

  bool _setBefore(int aIndex, int bIndex, {bool broad = true}) {
    if (aIndex == bIndex) return false;
    final a = catalog.sets[aIndex];
    final b = catalog.sets[bIndex];
    if (a.type != b.type) return false;
    if (a.type == 'geoip') {
      return a.tag.length > 2 && b.tag.length == 2;
    }
    if (broad && !a.broad && b.broad) return true;
    if (_ancestors(aIndex).contains(bIndex)) return true;
    for (final mid in a.under) {
      if (mid == bIndex || _ancestors(mid).contains(bIndex)) return true;
    }
    return false;
  }

  List<({String name, List<int> sets})> _ruleEntries(
    Map<String, List<String>> groupSets,
  ) => [
    for (final MapEntry(:key, :value) in groupSets.entries)
      if ([for (final setKey in value) ?_setIndices[setKey]] case final indices
          when indices.isNotEmpty)
        (name: key, sets: indices),
  ];

  List<String>? _ruleDependency(
    ({String name, List<int> sets}) a,
    ({String name, List<int> sets}) b, {
    bool broad = true,
  }) {
    var aBeforeB = false;
    var bBeforeA = false;
    for (final ai in a.sets) {
      for (final bi in b.sets) {
        if (!aBeforeB && _setBefore(ai, bi, broad: broad)) aBeforeB = true;
        if (!bBeforeA && _setBefore(bi, ai, broad: broad)) bBeforeA = true;
        if (aBeforeB && bBeforeA) return null;
      }
    }
    if (aBeforeB && !bBeforeA) return [a.name, b.name];
    if (bBeforeA && !aBeforeB) return [b.name, a.name];
    return null;
  }

  List<List<String>> ruleDependencies(
    Map<String, List<String>> groupSets, {
    Set<String> builtinNames = const {},
    Map<String, List<String>> fixedSets = const {},
  }) {
    final entries = _ruleEntries(groupSets);
    final fixed = _ruleEntries(fixedSets);
    final deps = <List<String>>[];
    for (var i = 0; i < entries.length; i++) {
      final a = entries[i];
      for (var j = i + 1; j < entries.length; j++) {
        final b = entries[j];
        if (builtinNames.contains(a.name) && builtinNames.contains(b.name)) {
          continue;
        }
        if (_ruleDependency(a, b) case final dep?) deps.add(dep);
      }
      if (builtinNames.contains(a.name)) continue;
      for (final b in fixed) {
        if (a.sets.any(b.sets.contains)) {
          deps.add([a.name, b.name]);
        } else if (_ruleDependency(a, b, broad: false) case final dep?) {
          deps.add(dep);
        }
      }
    }
    return deps;
  }

  static Map<String, String> _buildAliases(
    RouteCatalog catalog,
    Set<String> names,
  ) {
    final map = <String, String>{};
    void put(String key, String? icon) {
      if (icon == null || icon.isEmpty || !names.contains(icon)) return;
      final clean = key.trim().toLowerCase();
      if (clean.isNotEmpty) map.putIfAbsent(clean, () => icon);
    }

    for (final region in catalog.regions) {
      put(region.name, region.icon);
    }
    for (final service in catalog.services) {
      put(service.name, service.icon);
      for (final keyword in service.keywords) {
        put(keyword, service.icon);
      }
    }
    for (final MapEntry(:key, :value) in defaultRouteAliases.entries) {
      put(key, value);
    }
    return map;
  }

  static List<String> _buildSortedAliasKeys(Map<String, String> aliases) =>
      aliases.keys.toList()..sort((a, b) => b.length.compareTo(a.length));

  String? _matchName(String name) {
    final clean = name.trim().toLowerCase();
    if (clean.isEmpty) return null;
    if (_aliases[clean] case final icon?) return icon;
    final tokens = routeWordPattern
        .allMatches(clean)
        .map((m) => m.group(0) ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    for (final key in _sortedAliasKeys) {
      if (routeHanPattern.hasMatch(key)) {
        if (clean.contains(key)) return _aliases[key];
      } else {
        if (tokens.contains(key)) return _aliases[key];
      }
    }
    for (final token in tokens) {
      if (_aliases[token] case final icon?) return icon;
    }
    if (matchRouteIcon(clean, icons) case final icon?) return icon;
    for (final token in tokens) {
      if (token.length < 2) continue;
      if (matchRouteIcon(token, icons) case final icon?) return icon;
    }
    return null;
  }

  String? autoIcon(String name, Iterable<String> keys) {
    if (_matchName(name) case final icon?) return icon;
    for (final key in keys) {
      if (CustomRuleSet.parse(key) case final custom?) {
        if (_matchName(custom.name) case final icon?) return icon;
      }
      if (_serviceSets[key] case final icon?) return icon;
      if (sets[key]?.icon case final icon? when icon.isNotEmpty) return icon;
      if (_catalogSetPattern.firstMatch(key) case final match?) {
        if (match.group(2) case final tag? when tag.isNotEmpty) {
          if (_matchName(tag) case final icon?) return icon;
        }
      }
    }
    return null;
  }

  String? iconOf(CustomRoute route) {
    final icon = route.icon;
    if (icon == null) return autoIcon(route.name, route.sets);
    if (icon.isEmpty) return null;
    if (icon.isHttpUrl || _names.contains(icon)) return icon;
    final name = icon.substring(icon.lastIndexOf('/') + 1);
    return matchRouteIcon(
          name.endsWith('.svg') ? name.substring(0, name.length - 4) : name,
          icons,
        ) ??
        autoIcon(route.name, route.sets);
  }

  String? iconUrlOf(CustomRoute route) => routeIconUrl(iconOf(route));

  bool chinaDns(String key) {
    final index = _setIndices[key];
    if (index == null || !key.startsWith('geosite:')) return false;
    return _managedChinaDnsSets.any((scope) {
      final scopeIndex = _setIndices[scope];
      return scopeIndex == index || _ancestors(index).contains(scopeIndex);
    });
  }
}

class ManagedScript {
  const ManagedScript._();

  static Future<File> _catalogFile() async {
    final script = await appPath.getScriptPath(managedScriptId);
    return File(p.join(p.dirname(script), '$managedScriptId.routing.json'));
  }

  static Future<RouteCatalogIndex> _parseCatalog(String text) => Isolate.run(
    () => RouteCatalogIndex(
      RouteCatalog.fromJson(jsonDecode(text) as Map<String, Object?>),
    ),
  );

  static Future<RouteCatalogIndex> catalog() async {
    final (index, _) = await (
      rootBundle
          .loadString(_routeCatalogAsset, cache: false)
          .then(_parseCatalog),
      loadBundledRouteIcons(),
    ).wait;
    return index;
  }

  static Future<String> _localRuleSetPath(CustomRuleSet custom) async {
    final ext = custom.format == 'text' ? 'list' : custom.format;
    final path = 'ruleset/custom/${custom.url.toMd5()}.$ext';
    final target = File(p.join(await appPath.homeDirPath, path));
    await target.parent.create(recursive: true);
    await request.copyFileUrl(custom.url, target.path);
    return './$path';
  }

  static Future<({List<Map<String, Object?>> routes, List<List<String>> deps})>
  _routesAndDeps(ManagedProps props) async {
    final enabled = [
      for (final route in props.routes)
        if (route.enabled && route.sets.isNotEmpty) route,
    ];
    if (enabled.isEmpty) {
      return (
        routes: const <Map<String, Object?>>[],
        deps: const <List<String>>[],
      );
    }
    final needCatalog = enabled.any(
      (route) =>
          route.icon?.isHttpUrl != true ||
          route.sets.any(_catalogSetPattern.hasMatch),
    );
    final index = needCatalog ? await catalog() : null;
    final routes = [
      for (final route in enabled)
        {
          'name': route.name,
          'icon': ?routeIconUrl(index?.iconOf(route) ?? route.icon),
          'target': ?route.target,
          'sets': [
            for (final key in route.sets)
              if (_catalogSetPattern.firstMatch(key) case final match?)
                {
                  'type': match.group(1),
                  'tag': match.group(2),
                  if (index?.chinaDns(key) == true) 'cn': true,
                }
              else if (CustomRuleSet.parse(key) case final custom?)
                {
                  'type': switch (custom.behavior) {
                    CustomRuleSet.ipcidr => 'geoip',
                    CustomRuleSet.classical => CustomRuleSet.classical,
                    _ => 'geosite',
                  },
                  'tag': custom.tag,
                  if (custom.url.isFileUrl)
                    'path': await _localRuleSetPath(custom)
                  else
                    'url': mirrorUrl(custom.url),
                  'format': custom.format,
                },
          ],
        },
    ];
    final deps = index == null
        ? const <List<String>>[]
        : index.ruleDependencies(
            {
              for (final MapEntry(:key, :value)
                  in managedBuiltinRuleSets.entries)
                if (props.options[key] != false && !props.removed.contains(key))
                  key: value,
              for (final route in enabled)
                if (!managedBuiltinRuleSets.containsKey(route.name))
                  route.name: route.sets,
            },
            builtinNames: managedBuiltinRuleSets.keys.toSet(),
            fixedSets: managedDirectRuleSets,
          );
    return (routes: routes, deps: deps);
  }

  static const _customVersionPrefix = 'custom:';

  static String _bundledDigest = '';

  static String get bundledDigest => _bundledDigest;

  static Future<String> readBundled() =>
      rootBundle.loadString(_managedScriptAsset);

  static Future<void> loadBundledDigest() async {
    _bundledDigest = (await readBundled()).toMd5();
  }

  static bool isCustom(ManagedProps props) =>
      props.syncedVersion?.startsWith(_customVersionPrefix) ?? false;

  static String scriptContext(
    ManagedProps props,
    List<Profile> profiles,
    List<BundleMember>? members,
  ) => isCustom(props)
      ? profiles.scriptContext(
          members ?? profiles.bundleMembersWhere((bundle) => bundle.isManaged),
        )
      : JavaScriptRuntimeManager.emptyContext;

  static String? syncedVersion(ManagedProps props) =>
      isCustom(props) ? props.syncedVersion : null;

  static String version(ManagedProps props) =>
      syncedVersion(props) ?? _bundledDigest;

  static Future<String> read(ManagedProps props) async {
    if (syncedVersion(props) != null) {
      final file = File(await appPath.getScriptPath(managedScriptId));
      if (await file.exists()) return file.readAsString();
    }
    return readBundled();
  }

  static Script? cachedOptionsScript(ManagedProps props) {
    if (isCustom(props) || _bundledDigest.isEmpty) return null;
    return Script(
      id: managedScriptId,
      label: managedScriptId,
      customOptions: props.options,
      digest: _bundledDigest,
    );
  }

  static Future<Script> optionsScript(ManagedProps props) async {
    if (!isCustom(props)) {
      final content = await readBundled();
      if (_bundledDigest.isEmpty) _bundledDigest = content.toMd5();
      return Script(
        id: managedScriptId,
        label: managedScriptId,
        content: content,
        customOptions: props.options,
        digest: _bundledDigest,
      );
    }
    final content = await read(props);
    return Script(
      id: managedScriptId,
      label: managedScriptId,
      content: content,
      customOptions: props.options,
      digest: content.toMd5(),
    );
  }

  static Future<Script> script(
    ManagedProps props, {
    String? raw,
    bool bundled = false,
    List<String> nodeNames = const [],
  }) async {
    final source = raw ?? (bundled ? await readBundled() : await read(props));
    final (:routes, :deps) = await _routesAndDeps(props);
    final prelude = [
      if (routes.isNotEmpty) 'const bettboxRoutes = ${jsonEncode(routes)};',
      if (deps.isNotEmpty) 'const bettboxRuleDeps = ${jsonEncode(deps)};',
      if (props.regions case final regions?)
        'const bettboxRegions = ${jsonEncode(regions)};',
      if (props.customRegions.isNotEmpty)
        'const bettboxCustomRegions = ${jsonEncode([
          for (final cr in props.customRegions) {'name': cr.name, 'regex': cr.regex, 'icon': ?routeIconUrl(defaultRouteAliases[cr.name.trim().toLowerCase()] ?? defaultRouteAliases[cr.name.trim()])},
        ])};',
      if (props.order.isNotEmpty)
        'const bettboxOrder = ${jsonEncode(props.order)};',
      if (nodeNames.isNotEmpty)
        'const bettboxNodeNames = ${jsonEncode(nodeNames)};',
    ];
    final content = prelude.isEmpty ? source : '${prelude.join('\n')}\n$source';
    return Script(
      id: managedScriptId,
      label: managedScriptId,
      content: content,
      customOptions: props.options,
      digest: content.toMd5(),
      volatile: volatileScriptPattern.hasMatch(source),
    );
  }

  static Future<String?> save(String content) async {
    final normalized = content.replaceAll(RegExp(r'\r\n?'), '\n');
    final bundled = (await readBundled()).replaceAll(RegExp(r'\r\n?'), '\n');
    if (normalized == bundled) {
      await restore();
      return null;
    }
    await _write(File(await appPath.getScriptPath(managedScriptId)), content);
    return '$_customVersionPrefix${normalized.toMd5()}';
  }

  static Future<void> _write(File file, String content) async {
    final temp = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    await temp.parent.create(recursive: true);
    await temp.writeAsString(content, flush: true);
    await temp.rename(file.path);
  }

  static Future<void> restore() async {
    for (final file in [
      File(await appPath.getScriptPath(managedScriptId)),
      await _catalogFile(),
    ]) {
      if (await file.exists()) await file.delete();
    }
  }
}
