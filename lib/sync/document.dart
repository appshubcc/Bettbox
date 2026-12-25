import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

typedef _Json = Map<String, dynamic>;

const syncProfileBytes = 4 * 1024 * 1024;
const syncScriptBytes = 1024 * 1024;
const syncDocumentBytes = 16 * 1024 * 1024;

const _profile = {
  'id',
  'label',
  'url',
  'autoUpdateDuration',
  'autoUpdate',
  'overrideData',
  'scriptId',
  'managed',
  'skipCertVerify',
  'userAgent',
  'group-switches',
  'bundle',
  'file',
};
const _bundle = {'members', 'collapsed'};
const _script = {'id', 'label', 'content', 'url', 'custom-options'};
const _node = {
  'id',
  'proxy',
  'enable',
  'role',
  'managedEnable',
  'managed',
  'scriptEnable',
  'script',
  'bindings',
};
const _managed = {
  'options',
  'routes',
  'order',
  'removed',
  'regions',
  'customRegions',
  'rules',
};
const _route = {'id', 'name', 'icon', 'sets', 'target', 'enabled'};
const _region = {'id', 'name', 'regex'};

const _settings = {
  'overrideDns',
  'nodeDns',
  'overrideNtp',
  'overrideSniffer',
  'nodeExcludeFilter',
  'healthCheckTimeout',
  'testInterval',
  'testTolerance',
};
const _app = {
  'locale',
  'pinnedMediaPlatforms',
  'mediaUnlockMoreStreamingPlatforms',
  'mediaUnlockExtraDetails',
  'mediaUnlockRefreshOnNodeChange',
  'mediaUnlockColorfulIcons',
  'mediaUnlockRefreshByCategory',
  'onlyStatisticsProxy',
  'testUrl',
  'overrideTestUrl',
  'startSwitchStyle',
  'startSwitchOnLabel',
  'startSwitchOffLabel',
  'dashboardTitle',
  'dashboardWatermark',
  'toolboxTiles',
  'mrsTapAction',
  'mrsResolveDns',
  'ipRiskDetail',
  'ipRiskAlert',
};
const _theme = {
  'primaryColor',
  'primaryColors',
  'themeMode',
  'schemeVariant',
  'useHarmonyFont',
  'actionStyle',
};
const _style = {
  'type',
  'sortType',
  'layout',
  'iconStyle',
  'cardType',
  'delayAnimation',
  'delayChartMode',
  'delayStability',
  'syncDelayAnimation',
  'showHiddenItems',
  'hideTimeoutProxies',
  'hasCustomizedStyle',
};
const _clash = {
  'log-level',
  'ipv6',
  'keep-alive-interval',
  'unified-delay',
  'tcp-concurrent',
  'dns',
  'ntp',
  'sniffer',
  'geox-url',
  'geodata-loader',
  'proxy-groups',
  'rule',
  'global-ua',
  'hosts',
};
const _sections = {
  'appSetting': _app,
  'themeProps': _theme,
  'proxiesStyle': _style,
  'patchClashConfig': _clash,
};
const _localOnly = {
  '': {
    'dav',
    'windowProps',
    'networkProps',
    'vpnProps',
    'trafficStatsProps',
    'hotKeyActions',
    'currentProfileId',
    'overrideTunnel',
    'overrideExperimental',
    'backupDesktop',
  },
  '/profiles/*': {
    'currentGroupName',
    'lastUpdateDate',
    'subscriptionInfo',
    'providerSubscriptions',
    'selectedMap',
    'unfoldSet',
    'isUpdating',
    'managedStyleApplied',
    'ageSecretKey',
    'sendDeviceHeaders',
    'usageStyle',
  },
  '/profiles/*/bundle': {'report', 'failures', 'scriptKey'},
  '/scriptProps/scripts/*': {'digest', 'compatible', 'volatile'},
  '/managedProps': {'syncedVersion'},
  '/nodes/*': {'warpId', 'warpToken', 'autoConnect'},
  '/nodes/*/proxy': {
    'interface-name',
    'routing-mark',
    'state-dir',
    'private-key-path',
    'certificate-path',
  },
  '/appSetting': {
    'backupPassword',
    'recoveryStrategy',
    'autoLaunch',
    'silentLaunch',
    'smartDelayLaunch',
    'autoRun',
    'openLogs',
    'closeConnections',
    'logAiSearch',
    'showStartSwitch',
    'enableNavBarHapticFeedback',
    'autoCheckUpdate',
    'autoDownloadUpdate',
    'showLabel',
    'disclaimerAccepted',
    'minimizeOnExit',
    'hidden',
    'keepDockIcon',
    'developerMode',
    'enableHighPriority',
    'sidebarCollapsed',
    'sidebarFlyout',
    'sidebarFlyoutOutsideTools',
    'sidebarFlyoutDelay',
    'sidebarFlyoutEntries',
    'dashboardPanel',
    'dashboardPanelHttps',
    'dashboardWidgets',
    'mobileDashboardWidgets',
    'desktopDashboardWidgets',
    'mobileDashboardSizes',
    'desktopDashboardSizes',
    'iperfOptions',
    'localPingOptions',
    'tracerouteOptions',
  },
  '/themeProps': {
    'textScale',
    'wallpaper',
    'invertTrayIcon',
    'usePhosphorIcons',
  },
  '/proxiesStyle': {
    'smartTakeover',
    'smartNetwork',
    'smartSensitivity',
    'iconMap',
    'concurrencyLimit',
    'autoStickyHeader',
  },
  '/patchClashConfig': {
    'mixed-port',
    'socks-port',
    'port',
    'redir-port',
    'tproxy-port',
    'mode',
    'allow-lan',
    'authentication',
    'skip-auth-prefixes',
    'find-process-mode',
    'interface-name',
    'tun',
    'tunnels',
    'experimental',
    'external-controller',
    'external-controller-port',
    'secret',
  },
  '/patchClashConfig/dns': {'listen', 'use-system-hosts'},
  '/patchClashConfig/ntp': {'write-to-system'},
};
const _opaqueMaps = {
  '/nodes/*/proxy',
  '/nodes/*/bindings',
  '/managedProps/options',
  '/scriptProps/scripts/*/custom-options',
  '/patchClashConfig/hosts',
  '/patchClashConfig/dns/nameserver-policy',
  '/patchClashConfig/sniffer/sniff',
};
const _overlayTypes = {'tailscale', 'zerotier', 'easytier'};
const _equality = DeepCollectionEquality();

bool syncDocumentsEqual(Object? a, Object? b) => _equality.equals(a, b);

// Generated toJson methods can leave nested Freezed instances in the map.
Map<String, dynamic> syncModelJson(Object model) =>
    jsonDecode(jsonEncode(model)) as Map<String, dynamic>;

_Json _map(Object? value) => value is Map ? value.cast<String, dynamic>() : {};

Iterable<_Json> _items(Object? value) sync* {
  if (value is! List) return;
  for (final item in value) {
    if (item is Map) yield _map(item);
  }
}

Map<String, _Json> _byId(Object? value) => {
  for (final row in _items(value))
    if (row['id'] case final String id) id: row,
};

_Json _pick(_Json input, Set<String> keys) => {
  for (final key in keys)
    if (input.containsKey(key)) key: input[key],
};

bool syncLocalNode(Map<String, dynamic> node) => _overlayTypes.contains(
  _map(node['proxy'])['type']?.toString().toLowerCase(),
);

bool isLocalSyncUrl(Object? value) => _localUrl(value);

bool _localUrl(Object? value) =>
    value is String &&
    (value.toLowerCase().startsWith('file:') ||
        value.toLowerCase().startsWith('content:'));

bool _localRuleSet(Object? value) =>
    value is String &&
    (value.startsWith('domain:') || value.startsWith('ipcidr:')) &&
    _localUrl(value.substring(value.indexOf(':') + 1));

_Json _withoutLocal(_Json value, String path) => {
  for (final entry in value.entries)
    if (!(_localOnly[path]?.contains(entry.key) ?? false))
      entry.key: entry.value,
};

// A local model owns known keys (including absent optional keys); only keys it
// does not understand come from the baseline. A deleted item stays deleted.
Object? _withUnknown(
  Object? value,
  Object? baseline,
  String path,
  Object? shape,
) {
  if (value is Map) {
    final local = _map(value);
    final known = switch (shape) {
      final Set<String> keys => keys,
      final Map<String, dynamic> fields => fields.keys.toSet(),
      _ => local.keys.toSet(),
    };
    final old = _map(baseline);
    return _withoutLocal({
      if (!_opaqueMaps.contains(path))
        for (final entry in old.entries)
          if (!known.contains(entry.key) && !local.containsKey(entry.key))
            entry.key: entry.value,
      for (final entry in local.entries)
        entry.key: _withUnknown(
          entry.value,
          old[entry.key],
          '$path/${entry.key}',
          _shape('$path/${entry.key}', shape is Map ? shape[entry.key] : null),
        ),
    }, path);
  }
  if (value is List &&
      value.every((item) => item is Map && item['id'] is String)) {
    final old = _byId(baseline);
    return [
      for (final row in _items(value))
        _withUnknown(row, old[row['id']], '$path/*', _shape('$path/*', null)),
    ];
  }
  return value;
}

Object? _shape(String path, Object? fallback) => switch (path) {
  '' => {
    ..._settings,
    ..._sections.keys,
    'profiles',
    'nodes',
    'scriptProps',
    'managedProps',
    'managedScript',
  },
  '/profiles/*' => _profile,
  '/profiles/*/bundle' => _bundle,
  '/profiles/*/bundle/members/*' => {'id', 'prefix'},
  '/profiles/*/overrideData' => {'enable', 'rule'},
  '/profiles/*/overrideData/rule' => {'addedRules'},
  '/profiles/*/overrideData/rule/addedRules/*' ||
  '/managedProps/rules/*' => {'id', 'value'},
  '/nodes/*' => _node,
  '/nodes/*/managed' || '/nodes/*/script' => {'front', 'groups', 'all'},
  '/scriptProps' => {'scripts', 'currentId'},
  '/scriptProps/scripts/*' => _script,
  '/managedProps' => _managed,
  '/managedProps/routes/*' => _route,
  '/managedProps/customRegions/*' => _region,
  '/appSetting' => _app,
  '/themeProps' => _theme,
  '/proxiesStyle' => _style,
  '/patchClashConfig' => _clash,
  _ => fallback,
};

Object? _nonDefault(Object? value, Object? defaults) {
  if (syncDocumentsEqual(value, defaults)) return const _DefaultValue();
  if (value is Map && defaults is Map) {
    return {
      for (final entry in _map(value).entries)
        if (!syncDocumentsEqual(entry.value, defaults[entry.key]) ||
            !defaults.containsKey(entry.key))
          entry.key: entry.value,
    };
  }
  return value;
}

class _DefaultValue {
  const _DefaultValue();
}

Object? _portableField(Object? value, String path) =>
    value is Map ? _withoutLocal(_map(value), path) : value;

/// Project serialized Config and its app-owned files into a mergeable document.
/// Ordinary proxy connection parameters and subscription URLs are intentionally
/// part of the shared resource. The transport must protect the entire document.
Map<String, dynamic> projectSyncDocument(
  Map<String, dynamic> config,
  Map<String, dynamic> defaults, {
  required Map<String, String> profileFiles,
  required Map<String, String> scriptBodies,
  String? managedScript,
  Map<String, dynamic> baseline = const {},
}) {
  final profiles = _byId(config['profiles']);
  final scripts = _byId(_map(config['scriptProps'])['scripts']);
  final managed = _pick(_map(config['managedProps']), _managed);
  final doc = <String, dynamic>{
    'profiles': [
      for (final row in _items(config['profiles']))
        {
          ..._pick(row, _profile)..remove('file'),
          if (!scripts.containsKey(row['scriptId'])) 'scriptId': null,
          if (row['bundle'] case final Map<Object?, Object?> bundle)
            'bundle': {
              ..._pick(_map(bundle), _bundle),
              'members': [
                for (final member in _items(bundle['members']))
                  if (profiles[member['id']] case final target?
                      when target['bundle'] == null)
                    member,
              ],
            }
          else if (_localUrl(row['url']))
            'url': '',
          'file': ?profileFiles[row['id']],
        },
    ],
    'nodes': [
      for (final row in _items(config['nodes']))
        if (!syncLocalNode(row))
          {
            ..._pick(row, _node),
            'proxy': _withoutLocal(_map(row['proxy']), '/nodes/*/proxy'),
            'bindings': {
              for (final entry in _map(row['bindings']).entries)
                if (profiles.containsKey(entry.key)) entry.key: entry.value,
            },
          },
    ],
    'scriptProps': {
      'scripts': [
        for (final row in _items(_map(config['scriptProps'])['scripts']))
          {
            ..._pick(row, _script),
            if (_localUrl(row['url'])) 'url': null,
            'content': scriptBodies[row['id']] ?? row['content'] ?? '',
          },
      ],
    },
    'managedProps': {
      ...managed,
      'routes': [
        for (final route in _items(managed['routes']))
          {
            ...route,
            'sets': [
              for (final value in (route['sets'] as List? ?? const []))
                if (!_localRuleSet(value)) value,
            ],
          },
      ],
      'customRegions': [
        for (final region in _items(managed['customRegions']))
          {...region, 'id': region['name']},
      ],
    },
    'managedScript': ?managedScript,
    for (final key in _settings)
      if (!syncDocumentsEqual(config[key], defaults[key])) key: config[key],
    for (final MapEntry(:key, :value) in _sections.entries)
      if (_nonDefault(
            {
              for (final entry in _pick(_map(config[key]), value).entries)
                entry.key: _portableField(entry.value, '/$key/${entry.key}'),
            },
            {
              for (final entry in _pick(_map(defaults[key]), value).entries)
                entry.key: _portableField(entry.value, '/$key/${entry.key}'),
            },
          )
          case final Map<Object?, Object?> portable when portable.isNotEmpty)
        key: portable,
  };
  final result = _map(_withUnknown(doc, baseline, '', _shape('', null)));
  // Optional portable settings are sparse. Preserve a future field even when
  // all known keys in its section have returned to their defaults.
  for (final MapEntry(:key, :value) in _sections.entries) {
    if (result.containsKey(key)) continue;
    final future = _map(
      _withUnknown(<String, dynamic>{}, baseline[key], '/$key', value),
    );
    if (future.isNotEmpty) result[key] = future;
  }
  return result;
}

/// Config.toJson retains nested model instances until JSON encoding.
Map<String, dynamic> projectSyncDocumentFromJson(
  Map<String, dynamic> config,
  Map<String, dynamic> defaults, {
  required Map<String, String> profileFiles,
  required Map<String, String> scriptBodies,
  String? managedScript,
  Map<String, dynamic> baseline = const {},
}) => projectSyncDocument(
  syncJsonMap(config),
  syncJsonMap(defaults),
  profileFiles: profileFiles,
  scriptBodies: scriptBodies,
  managedScript: managedScript,
  baseline: baseline,
);

Map<String, dynamic> syncJsonMap(Map<String, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

/// Keep existing private values in the same model records, never from remote.
/// Script and managed metadata derived from the stored bodies is set by the
/// caller after staging them.
Map<String, dynamic> restoreSyncConfig(
  Map<String, dynamic> local,
  Map<String, dynamic> next,
  Map<String, dynamic> defaults,
) {
  final oldProfiles = _byId(local['profiles']);
  final newProfiles = _items(next['profiles']).toList();
  final ids = _profileAliases(oldProfiles.values, newProfiles);
  final source = {
    for (final entry in oldProfiles.entries)
      ids[entry.key] ?? entry.key: entry.value,
  };
  final oldNodes = _byId(local['nodes']);
  final oldScripts = _byId(_map(local['scriptProps'])['scripts']);
  final oldManaged = _map(local['managedProps']);
  final oldRoutes = _byId(oldManaged['routes']);
  final managed = _pick(_map(next['managedProps']), _managed);
  final profileIds = _byId(next['profiles']).keys.toSet();
  final scripts = _items(_map(next['scriptProps'])['scripts']).toList();
  final selected = ids[local['currentProfileId']] ?? local['currentProfileId'];
  return {
    ...local,
    'profiles': [
      for (final row in newProfiles)
        _restoreProfile(row, source[row['id']] ?? {}),
    ],
    'currentProfileId': profileIds.contains(selected)
        ? selected
        : newProfiles.firstOrNull?['id'],
    'nodes': [
      for (final row in _items(next['nodes']))
        _restoreNode(row, oldNodes[row['id']] ?? {}),
      for (final row in oldNodes.values)
        if (syncLocalNode(row))
          {
            ...row,
            'bindings': _remapBindings(
              row['bindings'],
              ids,
              allowed: profileIds,
            ),
          },
    ],
    'scriptProps': {
      'scripts': [
        for (final row in scripts)
          {
            ..._pick(row, _script),
            if (row['url'] == null && _localUrl(oldScripts[row['id']]?['url']))
              'url': oldScripts[row['id']]!['url'],
          },
      ],
    },
    'managedProps': {
      ..._pick(oldManaged, _localOnly['/managedProps']!),
      ...managed,
      'routes': [
        for (final row in _items(managed['routes']))
          {
            ..._pick(row, _route),
            'sets': [
              ...row['sets'] as List? ?? const [],
              for (final value
                  in (oldRoutes[row['id']]?['sets'] as List? ?? const []))
                if (_localRuleSet(value)) value,
            ],
          },
      ],
    },
    for (final key in _settings)
      key: next.containsKey(key) ? next[key] : defaults[key],
    for (final MapEntry(:key, :value) in _sections.entries)
      key: _restoreSettings(
        _map(local[key]),
        _map(next[key]),
        _map(defaults[key]),
        value,
        '/$key',
      ),
  };
}

_Json _restoreSettings(
  _Json local,
  _Json next,
  _Json defaults,
  Set<String> keys,
  String path,
) {
  final result = {...local};
  for (final key in keys) {
    final value = next.containsKey(key) ? next[key] : defaults[key];
    final pathKey = '$path/$key';
    result[key] = value is Map && _localOnly.containsKey(pathKey)
        ? {
            ..._withoutLocal(_map(value), pathKey),
            ..._pick(_map(local[key]), _localOnly[pathKey]!),
          }
        : value;
  }
  return result;
}

_Json _restoreProfile(_Json row, _Json old) {
  final sourceChanged =
      (row['url'] ?? '') != (old['url'] ?? '') &&
      !(_localUrl(old['url']) && row['url'] == '');
  final bundle = row['bundle'];
  final oldBundle = _map(old['bundle']);
  final stableBundle =
      bundle != null &&
      syncDocumentsEqual(_map(bundle)['members'], oldBundle['members']) &&
      row['scriptId'] == old['scriptId'];
  return {
    ..._pick(old, _localOnly['/profiles/*']!),
    ..._pick(row, _profile)..remove('file'),
    if (sourceChanged) ...{
      'lastUpdateDate': null,
      'subscriptionInfo': null,
      'providerSubscriptions': <String, dynamic>{},
    },
    if (_localUrl(old['url']) && row['url'] == '') 'url': old['url'],
    if (bundle != null)
      'bundle': {
        ..._pick(_map(bundle), _bundle),
        if (stableBundle)
          ..._pick(oldBundle, _localOnly['/profiles/*/bundle']!),
      },
  };
}

_Json _restoreNode(_Json row, _Json old) {
  if (old.isNotEmpty && syncLocalNode(old)) {
    throw const FormatException(
      'A shared node ID already belongs to a local device node',
    );
  }
  return {
    ..._pick(old, _localOnly['/nodes/*']!),
    ..._pick(row, _node),
    'proxy': {
      ..._withoutLocal(_map(row['proxy']), '/nodes/*/proxy'),
      ..._pick(_map(old['proxy']), _localOnly['/nodes/*/proxy']!),
    },
  };
}

String? _source(_Json profile) {
  final url = profile['url'];
  if (url is! String || profile['bundle'] != null) return null;
  final uri = Uri.tryParse(url.trim());
  if (uri == null ||
      !{'https', 'http'}.contains(uri.scheme) ||
      uri.host.isEmpty) {
    return null;
  }
  return uri.removeFragment().toString();
}

Map<String, String> _profileAliases(
  Iterable<_Json> local,
  Iterable<_Json> remote,
) {
  Map<String, List<String>> bySource(Iterable<_Json> rows) {
    final index = <String, List<String>>{};
    for (final row in rows) {
      if (_source(row) case final source?) {
        index.putIfAbsent(source, () => []).add(row['id'] as String);
      }
    }
    return index;
  }

  final localIds = {
    for (final row in local) (row['id'] as String).toLowerCase(),
  };
  final remoteIds = {
    for (final row in remote) (row['id'] as String).toLowerCase(),
  };
  final l = bySource(local);
  final r = bySource(remote);
  return {
    for (final entry in l.entries)
      if (entry.value.length == 1 &&
          r[entry.key]?.length == 1 &&
          !remoteIds.contains(entry.value.single.toLowerCase()) &&
          !localIds.contains(r[entry.key]!.single.toLowerCase()))
        entry.value.single: r[entry.key]!.single,
  };
}

/// Local -> remote aliases are only inferred for unambiguous source URLs. IDs
/// already used on either side are never taken over by a URL match.
Map<String, String> syncProfileAliases(
  Map<String, dynamic> local,
  Map<String, dynamic> remote,
) => _profileAliases(_items(local['profiles']), _items(remote['profiles']));

_Json _remapBindings(
  Object? bindings,
  Map<String, String> ids, {
  Set<String>? allowed,
}) => {
  for (final entry in _map(bindings).entries)
    if (allowed == null || allowed.contains(ids[entry.key] ?? entry.key))
      ids[entry.key] ?? entry.key: entry.value,
};

Map<String, dynamic> alignSyncIdentities(
  Map<String, dynamic> local,
  Map<String, dynamic> remote,
) {
  final ids = syncProfileAliases(local, remote);
  if (ids.isEmpty) return local;
  return {
    ...local,
    'profiles': [
      for (final profile in _items(local['profiles']))
        {
          ...profile,
          'id': ids[profile['id']] ?? profile['id'],
          if (profile['bundle'] case final Map<Object?, Object?> bundle)
            'bundle': {
              ..._map(bundle),
              'members': [
                for (final member in _items(bundle['members']))
                  {...member, 'id': ids[member['id']] ?? member['id']},
              ],
            },
        },
    ],
    'nodes': [
      for (final node in _items(local['nodes']))
        {...node, 'bindings': _remapBindings(node['bindings'], ids)},
    ],
  };
}

bool syncHasUserData(Map<String, dynamic> document) {
  bool nonempty(Object? value) => switch (value) {
    final Map<Object?, Object?> map => map.values.any(nonempty),
    final List<Object?> list => list.isNotEmpty,
    _ => value != null,
  };
  return document.values.any(nonempty);
}

/// Only inputs a running core can use to load/execute script or imported
/// configuration require the optional automatic-sync confirmation.
bool syncNeedsReview(Map<String, dynamic> local, Map<String, dynamic> next) {
  Map<String, Object?> executable(_Json doc) => {
    'managed': doc['managedScript'],
    if (doc['managedScript'] != null)
      'options': _map(doc['managedProps'])['options'],
    'scripts': {
      for (final row in _items(_map(doc['scriptProps'])['scripts']))
        row['id'] as String: _pick(row, {'content', 'url', 'custom-options'}),
    },
    'profiles': {
      for (final row in _items(doc['profiles']))
        if (row['scriptId'] != null ||
            row['file'] != null ||
            (doc['managedScript'] != null &&
                (row['managed'] == true || row['bundle'] != null)))
          row['id'] as String: {
            if (row['scriptId'] != null) 'scriptId': row['scriptId'],
            if (row['file'] != null) 'file': row['file'],
            if (doc['managedScript'] != null)
              'managed': row['managed'] == true || row['bundle'] != null,
          },
    },
  };
  return !syncDocumentsEqual(executable(local), executable(next));
}

final _fileId = RegExp(r'^[a-zA-Z0-9_-]{1,128}$');
final _deviceName = RegExp(
  r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])$',
  caseSensitive: false,
);

bool isSyncFileId(String id) =>
    _fileId.hasMatch(id) && !_deviceName.hasMatch(id);

Never _bad(String reason) =>
    throw FormatException('Invalid sync document: $reason');

List<_Json> _checkedItems(
  Object? value,
  String collection, {
  bool fileId = false,
}) {
  if (value is! List || value.length > 10000) _bad(collection);
  final ids = <String>{};
  return [
    for (final item in value)
      if (item is Map &&
          item['id'] is String &&
          (item['id'] as String).trim().isNotEmpty &&
          (fileId
              ? isSyncFileId(item['id'] as String)
              : (item['id'] as String).length <= 512) &&
          ids.add(
            fileId
                ? (item['id'] as String).toLowerCase()
                : item['id'] as String,
          ))
        _map(item)
      else
        _bad('$collection contains an invalid or duplicate ID'),
  ];
}

void _checkText(Object? value, int bytes, String kind, {bool empty = true}) {
  if (value is! String ||
      (!empty && value.trim().isEmpty) ||
      value.length > bytes ||
      utf8.encode(value).length > bytes ||
      value.contains('\u0000')) {
    _bad('$kind content');
  }
}

void _checkUrl(Object? value, String kind, {bool empty = true}) {
  if (empty && (value == null || value == '')) return;
  final uri = value is String ? Uri.tryParse(value.trim()) : null;
  if (uri == null ||
      !{'http', 'https'}.contains(uri.scheme) ||
      uri.host.isEmpty) {
    _bad('$kind URL');
  }
}

void _checkRules(Object? value) {
  if (value == null) return;
  for (final rule in _checkedItems(value, 'rules')) {
    _checkText(rule['value'], 64 * 1024, 'rule', empty: false);
  }
}

/// Validate untrusted data without opening a file, running a script or making
/// a network request. A document can carry unknown fields for newer clients;
/// only the known, checked schema is applied to the app.
void validateSyncData(Map<String, dynamic> document) {
  var count = 0;
  var characters = 0;
  void checkJson(Object? value, int depth, String path) {
    if (depth > 48 || ++count > 250000) _bad('document is too complex');
    switch (value) {
      case Map():
        for (final entry in value.entries) {
          final key = entry.key;
          if (key is! String || key.length > 4096 || key.contains('\u0000')) {
            _bad('object key');
          }
          characters += key.length;
          if (_localOnly[path]?.contains(key) ?? false) {
            _bad('device-only field');
          }
          checkJson(entry.value, depth + 1, '$path/$key');
        }
      case List():
        for (final item in value) {
          checkJson(item, depth + 1, '$path/*');
        }
      case String():
        characters += value.length;
      case num() when !value.isFinite:
        _bad('non-finite number');
      case null || bool() || num():
        break;
      default:
        _bad('unsupported JSON value');
    }
    if (characters > syncDocumentBytes) _bad('document size');
  }

  checkJson(document, 0, '');
  if (utf8.encode(jsonEncode(document)).length > syncDocumentBytes) {
    _bad('document size');
  }

  final profiles = _checkedItems(
    document['profiles'] ?? const [],
    'profiles',
    fileId: true,
  );
  final byProfile = _byId(profiles);
  final scriptProps = document['scriptProps'];
  final managedProps = document['managedProps'];
  if ((scriptProps != null && scriptProps is! Map) ||
      (managedProps != null && managedProps is! Map)) {
    _bad('settings object');
  }
  final scripts = _checkedItems(
    _map(scriptProps)['scripts'] ?? const [],
    'scripts',
    fileId: true,
  );
  final byScript = _byId(scripts);
  for (final script in scripts) {
    if ((script['id'] as String).toLowerCase() == 'managed') {
      _bad('reserved script ID');
    }
    _checkText(script['label'], 4096, 'script label', empty: false);
    _checkText(script['content'], syncScriptBytes, 'script');
    _checkUrl(script['url'], 'script');
  }
  if (document['managedScript'] case final body?) {
    _checkText(body, syncScriptBytes, 'managed script', empty: false);
  }
  for (final profile in profiles) {
    _checkUrl(profile['url'], 'subscription');
    if (profile['autoUpdateDuration'] is! int ||
        (profile['autoUpdateDuration'] as int) <= 0) {
      _bad('subscription refresh interval');
    }
    if (profile['scriptId'] != null &&
        !byScript.containsKey(profile['scriptId'])) {
      _bad('missing script reference');
    }
    final bundle = profile['bundle'];
    final url = profile['url'];
    final file = profile['file'];
    if (bundle != null) {
      if (bundle is! Map || file != null || (url != null && url != '')) {
        _bad('bundle source');
      }
      for (final member in _checkedItems(
        bundle['members'],
        'bundle members',
        fileId: true,
      )) {
        if (byProfile[member['id']] == null ||
            byProfile[member['id']]!['bundle'] != null) {
          _bad('invalid bundle member reference');
        }
      }
    } else if (url == null || url == '') {
      _checkText(file, syncProfileBytes, 'profile file', empty: false);
    } else if (file != null) {
      _bad('subscription cache is not shared');
    }
    _checkRules(_map(_map(profile['overrideData'])['rule'])['addedRules']);
  }
  for (final node in _checkedItems(document['nodes'] ?? const [], 'nodes')) {
    if (syncLocalNode(node)) _bad('device-only node');
    final proxy = _map(node['proxy']);
    _checkText(proxy['name'], 4096, 'proxy name', empty: false);
    _checkText(proxy['type'], 128, 'proxy type', empty: false);
    if (node['bindings'] is Map &&
        !byProfile.keys.toSet().containsAll(_map(node['bindings']).keys)) {
      _bad('missing node binding reference');
    }
  }
  final managed = _map(managedProps);
  _checkRules(managed['rules']);
  for (final route in _checkedItems(managed['routes'] ?? const [], 'routes')) {
    final sets = route['sets'];
    if (sets is! List ||
        sets.any((value) => value is! String || _localRuleSet(value))) {
      _bad('rule set');
    }
  }
  for (final region in _checkedItems(
    managed['customRegions'] ?? const [],
    'regions',
  )) {
    if (region['id'] != region['name']) _bad('region identity');
    _checkText(region['name'], 4096, 'region name', empty: false);
    _checkText(region['regex'], 4096, 'region expression');
    try {
      RegExp(region['regex'] as String);
    } on FormatException {
      _bad('region expression');
    }
  }
  for (final key in _sections.keys) {
    if (document.containsKey(key) && document[key] is! Map) {
      _bad('settings object');
    }
  }
}

/// Validate the syntax and local path references of a changed profile. Do not
/// call the running core for preview: loading it can execute scripts and fetch
/// providers before the user has accepted the proposed document.
void validateSyncProfileFile(String text) {
  Object? config;
  try {
    config = loadYaml(text);
  } on YamlException {
    _bad('profile YAML');
  }
  if (config is! Map || config.isEmpty) _bad('profile YAML root');
  for (final key in config.keys) {
    if (key is String && key.toLowerCase().startsWith('external-controller')) {
      _bad('device-only controller endpoint');
    }
  }
  var count = 0;
  void check(Object? value, int depth) {
    if (depth > 48 || ++count > 150000) _bad('profile YAML is too complex');
    if (value is List) {
      for (final item in value) {
        check(item, depth + 1);
      }
    } else if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key;
        final field = entry.value;
        if (_localUrl(field)) _bad('local URL in profile YAML');
        if (key is String &&
            const {
              'path',
              'private-key-path',
              'certificate-path',
              'state-dir',
              'external-ui',
              'planet',
            }.contains(key) &&
            field is String &&
            field.isNotEmpty) {
          final segments = field.replaceAll('\\', '/').split('/');
          if (field.contains(':') ||
              field.contains('\u0000') ||
              field.startsWith('~') ||
              segments.first.isEmpty ||
              segments.contains('..')) {
            _bad('non-portable path in profile YAML');
          }
        }
        check(field, depth + 1);
      }
    }
  }

  check(config, 0);
}

/// Checked access to the exact same filenames as AppPath. Only synced profile
/// and script resources may be targets; download caches and settings are never
/// swept. A symlink below the trusted application data directory is rejected.
class SyncAssetStore {
  SyncAssetStore(this.root);

  final String root;

  static String profile(String id) => _asset('profiles', id, 'yaml');
  static String script(String id) => _asset('scripts', id, 'js');

  static String _asset(String directory, String id, String ext) {
    if (!isSyncFileId(id)) _bad('resource ID');
    return '$directory/$id.$ext';
  }

  static final _file = RegExp(
    r'^(profiles|scripts)/([A-Za-z0-9_-]+)\.(yaml|js)$',
  );

  File _target(String asset, {bool create = false}) {
    final match = _file.firstMatch(asset);
    if (match == null ||
        !isSyncFileId(match.group(2)!) ||
        (match.group(1) == 'profiles') != (match.group(3) == 'yaml')) {
      _bad('resource path');
    }
    final directory = Directory(p.join(root, match.group(1)!));
    final kind = FileSystemEntity.typeSync(directory.path, followLinks: false);
    if (kind == FileSystemEntityType.notFound) {
      if (create) directory.createSync();
    } else if (kind != FileSystemEntityType.directory) {
      _bad('unsafe resource directory');
    }
    final file = File(
      p.join(directory.path, '${match.group(2)}.${match.group(3)}'),
    );
    final type = FileSystemEntity.typeSync(file.path, followLinks: false);
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.file) {
      _bad('unsafe resource file');
    }
    return file;
  }

  bool exists(String asset) => _target(asset).existsSync();

  String? read(String asset) {
    final file = _target(asset);
    if (!file.existsSync()) return null;
    final max = asset.startsWith('profiles/')
        ? syncProfileBytes
        : syncScriptBytes;
    final stream = file.openSync();
    try {
      if (stream.lengthSync() > max) _bad('resource size');
      final bytes = stream.readSync(max + 1);
      if (bytes.length > max) _bad('resource size');
      try {
        return utf8.decode(bytes);
      } on FormatException {
        _bad('resource encoding');
      }
    } finally {
      stream.closeSync();
    }
  }

  /// Preflight and stage all replacements before mutating any target. Keep the
  /// original files until the app confirms its configuration was persisted.
  Future<void> replace(
    Map<String, String?> changes, {
    required Future<void> Function() commit,
    required Future<void> Function() restore,
    void Function(Object)? onCleanupError,
  }) async {
    if (changes.isEmpty) {
      try {
        await commit();
      } catch (_) {
        await restore();
        rethrow;
      }
      return;
    }
    final base = Directory(root)..createSync(recursive: true);
    final stage = base.createTempSync('.sync-');
    final files = <({String asset, File? value, File backup})>[];
    final changed = <({String asset, File? value, File backup})>[];
    var keep = false;
    var triedCommit = false;
    try {
      final paths = <String>{};
      for (final entry in changes.entries) {
        final asset = entry.key;
        if (!paths.add(asset.toLowerCase())) _bad('duplicate resource path');
        _target(asset);
        final content = entry.value;
        final index = files.length;
        File? staged;
        if (content != null) {
          _checkText(
            content,
            asset.startsWith('profiles/') ? syncProfileBytes : syncScriptBytes,
            'resource',
          );
          staged = File(p.join(stage.path, '$index.new'))
            ..writeAsStringSync(content, flush: true);
        }
        files.add((
          asset: asset,
          value: staged,
          backup: File(p.join(stage.path, '$index.old')),
        ));
      }
      for (final row in files) {
        final file = _target(row.asset, create: row.value != null);
        if (file.existsSync()) file.renameSync(row.backup.path);
        changed.add(row);
        row.value?.renameSync(file.path);
      }
      triedCommit = true;
      await commit();
    } catch (error, stack) {
      Object? rollbackError;
      for (final row in changed.reversed) {
        try {
          final file = _target(row.asset);
          final installed = row.value != null && !row.value!.existsSync();
          final present = file.existsSync();
          if (present && !installed) {
            throw const FileSystemException('Resource changed during sync');
          }
          if (present) file.deleteSync();
          if (row.backup.existsSync()) row.backup.renameSync(file.path);
        } catch (e) {
          rollbackError ??= e;
        }
      }
      if (triedCommit) {
        try {
          await restore();
        } catch (e) {
          rollbackError ??= e;
        }
      }
      if (rollbackError != null) {
        keep = true;
        throw StateError(
          'Sync rollback incomplete; original resources retained in ${stage.path}',
        );
      }
      Error.throwWithStackTrace(error, stack);
    } finally {
      if (!keep) {
        try {
          stage.deleteSync(recursive: true);
        } on FileSystemException catch (e) {
          onCleanupError?.call(e);
        }
      }
    }
  }
}
