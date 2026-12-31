import 'dart:collection';

import 'package:collection/collection.dart';

typedef SyncDoc = Map<String, dynamic>;

enum _Missing { value }

/// A missing key or item, as distinct from a JSON null in a conflict.
const Object syncMissing = _Missing.value;

final class SyncConflict {
  const SyncConflict({
    required this.path,
    required this.base,
    required this.local,
    required this.remote,
    this.dependency = false,
  });

  final String path;
  final Object? base;
  final Object? local;
  final Object? remote;

  /// The path identifies the referenced item, not any one incoming link.
  /// Choosing [syncMissing] removes it and its links, never their owners.
  final bool dependency;
}

final class SyncMerge {
  const SyncMerge(this.value, this.conflicts);

  final SyncDoc value;
  final List<SyncConflict> conflicts;
}

/// Merges changes relative to the same baseline. An unresolved conflict uses
/// the local value for preview only; callers should not publish that preview.
/// A choice of true keeps local, and false keeps remote.
SyncMerge mergeSync(
  SyncDoc base,
  SyncDoc local,
  SyncDoc remote, {
  Map<String, bool> choices = const {},
}) {
  final merger = _Merger(choices);
  final b = _workingCopy(base);
  final l = _workingCopy(local);
  final r = _workingCopy(remote);
  merger.resolveDeletions(b, l, r);
  final value = merger.merge('', b, l, r) as SyncDoc;
  for (final key in _sparseSections) {
    if (value[key] case final SyncDoc section when section.isEmpty) {
      value.remove(key);
    }
  }
  _checkReferences(value);
  return SyncMerge(value, List.unmodifiable(merger.conflicts));
}

// These maps omit their default fields, including the last one. Treat an
// absent section as an empty map only during merge, never in stored deltas.
const _sparseSections = {
  'appSetting',
  'themeProps',
  'proxiesStyle',
  'patchClashConfig',
  'nodeSelections',
};

SyncDoc _workingCopy(SyncDoc doc) {
  final copy = _copyJson(doc) as SyncDoc;
  for (final key in _sparseSections) {
    copy.putIfAbsent(key, () => <String, dynamic>{});
  }
  return copy;
}

const _equality = DeepCollectionEquality(_SyncScalarEquality());
const _orderSegment = '#order';
const _maxDepth = 128;

final class _SyncScalarEquality extends DefaultEquality<Object?> {
  const _SyncScalarEquality();

  @override
  bool equals(Object? a, Object? b) {
    // Match the serialized state: integers, doubles, and the two signs of
    // double zero can be Dart-equal but encode differently.
    if (a is double || b is double) {
      return a is double &&
          b is double &&
          a == b &&
          a.isNegative == b.isNegative;
    }
    return super.equals(a, b);
  }
}

bool _same(Object? a, Object? b) => _equality.equals(a, b);

Object? _at(Map<String, Object?> map, String key) =>
    map.containsKey(key) ? map[key] : syncMissing;

Object? _copyJson(Object? value, [int depth = 0]) {
  if (depth > _maxDepth) {
    throw const FormatException('Sync document is too deeply nested');
  }
  if (value == null || value is bool || value is String) return value;
  if (value is num && value.isFinite) return value;
  if (value is List<Object?>) {
    return [for (final item in value) _copyJson(item, depth + 1)];
  }
  if (value is Map<Object?, Object?>) {
    final copy = <String, dynamic>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw const FormatException('Sync document keys must be strings');
      }
      copy[key] = _copyJson(entry.value, depth + 1);
    }
    return copy;
  }
  throw const FormatException('Sync document must contain only JSON values');
}

// Paths resemble JSON pointers. Literal @ and # are also escaped so an
// object key can never be confused with an array ID or its order metadata.
String _escape(String value) => value
    .replaceAll('~', '~0')
    .replaceAll('/', '~1')
    .replaceAll('@', '~2')
    .replaceAll('#', '~3');

final _escapePattern = RegExp(r'~[0123]');

String _unescape(String value) {
  const symbols = ['~', '/', '@', '#'];
  final decoded = value.replaceAllMapped(
    _escapePattern,
    (match) => symbols[int.parse(match[0]!.substring(1))],
  );
  if (_escape(decoded) != value) {
    throw const FormatException('Invalid sync change path');
  }
  return decoded;
}

Map<String, SyncDoc>? _keyed(List<Object?> list) {
  final items = <String, SyncDoc>{};
  for (final item in list) {
    if (item is! SyncDoc) return null;
    final id = item['id'];
    if (id is! String || id.isEmpty || items.containsKey(id)) return null;
    items[id] = item;
  }
  return items;
}

const _profiles = '/profiles';
const _scripts = '/scriptProps/scripts';
String _itemPath(String collection, String id) => '$collection/@${_escape(id)}';

SyncDoc _map(Object? value) => value is SyncDoc ? value : const {};

Map<String, SyncDoc> _items(Object? value) =>
    value is List<Object?> ? _keyed(value) ?? const {} : const {};

Object? _scriptsOf(SyncDoc doc) => _map(doc['scriptProps'])['scripts'];

// Index links by target and owner. An owner edit unrelated to the link
// (e.g. renaming a node) is not a reason to block an ordinary deletion.
Map<String, SyncDoc> _links(SyncDoc doc) {
  final links = <String, SyncDoc>{};
  void add(String path, String owner, Object? data) {
    links.putIfAbsent(path, () => <String, dynamic>{})[owner] = data;
  }

  for (final entry in _map(doc['nodeSelections']).entries) {
    add(_itemPath(_profiles, entry.key), 'selection', entry.value);
  }
  for (final node in _items(doc['nodes']).entries) {
    for (final entry in _map(node.value['bindings']).entries) {
      add(_itemPath(_profiles, entry.key), 'node:${node.key}', entry.value);
    }
  }
  for (final profile in _items(doc['profiles']).entries) {
    if (profile.value['scriptId'] case final String id) {
      add(_itemPath(_scripts, id), _itemPath(_profiles, profile.key), id);
    }
    final members = _items(_map(profile.value['bundle'])['members']);
    for (final member in members.entries) {
      add(
        _itemPath(_profiles, member.key),
        _itemPath(_profiles, profile.key),
        member.value,
      );
    }
  }
  return links;
}

// Remove just the target and its references from a private working copy.
// The node, bundle, or subscription that owns a link is merged normally.
void _unlink(SyncDoc doc, Set<String> paths) {
  if (paths.isEmpty) return;
  bool removed(String id) => paths.contains(_itemPath(_profiles, id));
  void prune(Object? rows, String path) {
    if (rows is List<Object?>) {
      rows.removeWhere(
        (row) =>
            row is SyncDoc &&
            row['id'] is String &&
            paths.contains(_itemPath(path, row['id'] as String)),
      );
    }
  }

  prune(doc['profiles'], _profiles);
  prune(_scriptsOf(doc), _scripts);
  if (doc['nodeSelections'] case final SyncDoc selected) {
    selected.removeWhere((id, _) => removed(id));
  }
  for (final node in _items(doc['nodes']).values) {
    if (node['bindings'] case final SyncDoc bindings) {
      bindings.removeWhere((id, _) => removed(id));
    }
  }
  for (final profile in _items(doc['profiles']).values) {
    prune(_map(profile['bundle'])['members'], _profiles);
    if (profile['scriptId'] case final String id
        when paths.contains(_itemPath(_scripts, id))) {
      profile['scriptId'] = null;
    }
  }
}

// A single-entry undo can restore a link after the referenced item has
// disappeared from every version. There is then no safe item to offer.
void _checkReferences(SyncDoc doc) {
  final profiles = _items(doc['profiles']);
  final scripts = _items(_scriptsOf(doc));
  if (doc.containsKey('profiles')) {
    if (_map(doc['nodeSelections']).keys
            .any((id) => !profiles.containsKey(id)) ||
        _items(doc['nodes']).values.any(
          (node) =>
              _map(node['bindings']).keys
                  .any((id) => !profiles.containsKey(id)),
        )) {
      throw const FormatException('Missing sync subscription');
    }
  }
  for (final profile in profiles.values) {
    if (_scriptsOf(doc) != null &&
        profile['scriptId'] != null &&
        !scripts.containsKey(profile['scriptId'])) {
      throw const FormatException('Missing sync script');
    }
    for (final id in _items(_map(profile['bundle'])['members']).keys) {
      if (!profiles.containsKey(id) || profiles[id]!['bundle'] != null) {
        throw const FormatException('Missing sync bundle member');
      }
    }
  }
}

// Recognize only unambiguous, fixed-field rules. Do not infer targets for
// arbitrary syntax (e.g. nested predicates, SUB-RULE, or a missing policy).
typedef _RuleMatch = (String, String, bool, bool, bool);
typedef _RuleTarget = ({String id, String target});

(_RuleMatch, String)? _ruleMatch(SyncDoc rule) {
  final raw = rule['value'];
  if (raw is! String) return null;
  final parts = raw.split(',').map((part) => part.trim()).toList();
  if (parts.length < 2 || parts.any((part) => part.isEmpty)) return null;
  final type = parts.first;
  final shared = rule['shared'] == true;
  if (type == 'MATCH' && parts.length == 2) {
    return ((type, '', false, false, shared), parts.last);
  }
  const simple = {
    'DOMAIN',
    'DOMAIN-KEYWORD',
    'DOMAIN-SUFFIX',
    'GEOSITE',
    'PROCESS-NAME',
    'PROCESS-PATH',
    'SRC-IP-CIDR',
    'SRC-PORT',
    'DST-PORT',
    'NETWORK',
    'UID',
  };
  const withFlags = {
    'IP-CIDR',
    'IP-CIDR6',
    'IP-SUFFIX',
    'IP-ASN',
    'SRC-IP-ASN',
    'GEOIP',
    'RULE-SET',
  };
  if (parts.length < 3 ||
      (!simple.contains(type) && !withFlags.contains(type))) {
    return null;
  }
  final flags = parts.skip(3).toSet();
  if (flags.isNotEmpty &&
      (!withFlags.contains(type) ||
          !const {'src', 'no-resolve'}.containsAll(flags) ||
          flags.length != parts.length - 3)) {
    return null;
  }
  return (
    (
      type,
      parts[1],
      flags.contains('src'),
      flags.contains('no-resolve'),
      shared,
    ),
    parts[2],
  );
}

final class _Merger {
  _Merger(this.choices);

  final Map<String, bool> choices;
  final conflicts = <SyncConflict>[];

  bool _chooseLocal(
    String path,
    Object? base,
    Object? local,
    Object? remote, {
    bool dependency = false,
  }) {
    final choice = choices[path];
    if (choice != null) return choice;
    conflicts.add(
      SyncConflict(
        path: path,
        base: base,
        local: local,
        remote: remote,
        dependency: dependency,
      ),
    );
    return true;
  }

  // Decide once per deleted target, even when many new links point at it.
  // Removing it from the baseline makes the retaining side an insertion,
  // preserving its order and links. Dropping it from both branches instead
  // lets all unrelated fields continue through the same three-way merge.
  void resolveDeletions(SyncDoc base, SyncDoc local, SyncDoc remote) {
    final keep = <String>{};
    final remove = <String>{};
    final restored = <String>{};
    late final oldLinks = _links(base);
    late final localLinks = _links(local);
    late final remoteLinks = _links(remote);

    void resolve(String path, Object? original, Object? left, Object? right) {
      final b = _items(original);
      if (b.isEmpty) return;
      final l = _items(left);
      final r = _items(right);
      // Restoring a deleted owner also restores its previously unchanged links.
      // Visit owners first: bundle -> subscription -> script.
      final ids = [
        for (final bundle in [true, false])
          for (final entry in b.entries)
            if ((entry.value['bundle'] != null) == bundle) entry.key,
      ];
      for (final id in ids) {
        final localDeleted = !l.containsKey(id);
        if (localDeleted == !r.containsKey(id)) continue;
        final target = _itemPath(path, id);
        final deleted = localDeleted ? localLinks : remoteLinks;
        final retained = localDeleted ? remoteLinks : localLinks;
        final before = oldLinks[target] ?? const <String, dynamic>{};
        // A partial undo may delete an item without undoing its links.
        if (!deleted.containsKey(target) &&
            !(retained[target]?.entries.any(
                  (e) =>
                      restored.contains(e.key) ||
                      !_same(_at(before, e.key), e.value),
                ) ??
                false)) {
          // Ordinary edit vs. delete is still resolved by the item merger.
          if (path == _profiles &&
              (choices[target] ?? true) != localDeleted &&
              !_same(b[id], localDeleted ? r[id] : l[id])) {
            restored.add(target);
          }
          continue;
        }
        final chooseLocal = _chooseLocal(
          target,
          b[id],
          _at(l, id),
          _at(r, id),
          dependency: true,
        );
        if (chooseLocal == localDeleted) {
          remove.add(target);
        } else {
          keep.add(target);
          restored.add(target);
          // A partial document can omit a whole empty collection. Make the
          // insertion merge at the item path, not as an edit to its parent.
          final absent = localDeleted ? local : remote;
          if (path == _profiles) {
            absent.putIfAbsent('profiles', () => <Object?>[]);
          } else {
            absent.putIfAbsent('scriptProps', () => <String, dynamic>{});
            if (absent['scriptProps'] case final SyncDoc props) {
              props.putIfAbsent('scripts', () => <Object?>[]);
            }
          }
        }
      }
    }

    resolve(_profiles, base['profiles'], local['profiles'], remote['profiles']);
    resolve(_scripts, _scriptsOf(base), _scriptsOf(local), _scriptsOf(remote));
    _unlink(base, {...keep, ...remove});
    _unlink(local, remove);
    _unlink(remote, remove);
  }

  Object? merge(String path, Object? base, Object? local, Object? remote) {
    if (_same(local, remote) || _same(remote, base)) return local;
    if (_same(local, base)) return remote;

    if (local is SyncDoc && remote is SyncDoc) {
      if (base is SyncDoc || identical(base, syncMissing)) {
        final original = base is SyncDoc ? base : <String, dynamic>{};
        final keys = {...original.keys, ...local.keys, ...remote.keys}.toList()
          ..sort();
        final result = <String, dynamic>{};
        for (final key in keys) {
          final value = merge(
            '$path/${_escape(key)}',
            _at(original, key),
            _at(local, key),
            _at(remote, key),
          );
          if (!identical(value, syncMissing)) result[key] = value;
        }
        return result;
      }
    }

    if (local is List<Object?> && remote is List<Object?>) {
      final b = base is List<Object?>
          ? _keyed(base)
          : identical(base, syncMissing)
          ? <String, SyncDoc>{}
          : null;
      final l = _keyed(local);
      final r = _keyed(remote);
      if (b != null && l != null && r != null) {
        return _mergeItems(path, b, l, r);
      }
    }

    return _chooseLocal(path, base, local, remote) ? local : remote;
  }

  // Only compare independent additions. Existing rules have a stable ID and
  // edits to them must still use the normal three-way conflict paths. For a
  // given match, the selected side keeps its own actions and insertion order.
  void _resolveRuleTargets(
    String path,
    Map<String, SyncDoc> base,
    Map<String, SyncDoc> local,
    Map<String, SyncDoc> remote,
    Map<String, SyncDoc> items,
  ) {
    final additions = <_RuleMatch, (List<_RuleTarget>, List<_RuleTarget>)>{};
    for (final (side, other, isLocal) in [
      (local, remote, true),
      (remote, local, false),
    ]) {
      for (final entry in side.entries) {
        final id = entry.key;
        if (base.containsKey(id) || other.containsKey(id)) continue;
        if (_ruleMatch(entry.value) case (final key, final target)) {
          final (left, right) = additions.putIfAbsent(key, () => ([], []));
          (isLocal ? left : right).add((id: id, target: target));
        }
      }
    }
    for (final (left, right) in additions.values) {
      if (left.isEmpty ||
          right.isEmpty ||
          left.first.target == right.first.target) {
        continue;
      }
      final l = left.first.id;
      final r = right.first.id;
      final keepLocal = _chooseLocal(
        _itemPath(path, l.compareTo(r) < 0 ? l : r),
        syncMissing,
        local[l],
        remote[r],
      );
      for (final rule in keepLocal ? right : left) {
        items.remove(rule.id);
      }
    }
  }

  List<SyncDoc> _mergeItems(
    String path,
    Map<String, SyncDoc> base,
    Map<String, SyncDoc> local,
    Map<String, SyncDoc> remote,
  ) {
    final ids = {...base.keys, ...local.keys, ...remote.keys}.toList()..sort();
    final items = <String, SyncDoc>{};
    for (final id in ids) {
      final value = merge(
        _itemPath(path, id),
        _at(base, id),
        _at(local, id),
        _at(remote, id),
      );
      if (value is SyncDoc) items[id] = value;
    }
    if (path == '/rules' ||
        path == '/managedProps/rules' ||
        (path.startsWith('/profiles/@') &&
            path.endsWith('/overrideData/rule/addedRules'))) {
      _resolveRuleTargets(path, base, local, remote, items);
    }

    final b = base.keys.where(items.containsKey).toList();
    final l = local.keys.where(items.containsKey).toList();
    final r = remote.keys.where(items.containsKey).toList();
    final common = b
        .where((id) => local.containsKey(id) && remote.containsKey(id))
        .toSet();
    final bCommon = b.where(common.contains).toList();
    final lCommon = l.where(common.contains).toList();
    final rCommon = r.where(common.contains).toList();
    final (backbone, orderConflict) = _mergeBackbone(bCommon, lCommon, rCommon);
    var order = _mergeInsertions(items.keys, common, backbone, l, r);
    if (orderConflict || order == null) {
      final keepLocal = _chooseLocal(
        '$path/$_orderSegment',
        base.keys.toList(),
        local.keys.toList(),
        remote.keys.toList(),
      );
      if (orderConflict && !keepLocal) {
        final (remoteBackbone, _) = _mergeBackbone(bCommon, rCommon, lCommon);
        order = _mergeInsertions(items.keys, common, remoteBackbone, l, r);
      }
      order ??= keepLocal ? _preferredOrder(l, r) : _preferredOrder(r, l);
    }
    return [for (final id in order) items[id]!];
  }
}

const _idEquality = ListEquality<String>();

// Split the three permutations into contiguous blocks with the same ID set.
// Different devices can reorder independent blocks. Competing reorders in
// the same block require a choice rather than changing priority silently.
// The first changed side supplies the order for a conflicting block in the
// preview; all other blocks still merge normally.
(List<String>, bool) _mergeBackbone(
  List<String> base,
  List<String> local,
  List<String> remote,
) {
  if (_idEquality.equals(local, remote) || _idEquality.equals(remote, base)) {
    return (local, false);
  }
  if (_idEquality.equals(local, base)) return (remote, false);

  final baseIndex = {for (var i = 0; i < base.length; i++) base[i]: i};
  final result = <String>[];
  var start = 0;
  var furthest = 0;
  var localChanged = false;
  var remoteChanged = false;
  var same = true;
  var conflict = false;
  for (var i = 0; i < base.length; i++) {
    final l = baseIndex[local[i]]!;
    final r = baseIndex[remote[i]]!;
    if (l > furthest) furthest = l;
    if (r > furthest) furthest = r;
    localChanged |= l != i;
    remoteChanged |= r != i;
    same &= l == r;
    if (furthest != i) continue;
    conflict |= localChanged && remoteChanged && !same;
    result.addAll((localChanged ? local : remote).getRange(start, i + 1));
    start = i + 1;
    localChanged = false;
    remoteChanged = false;
    same = true;
  }
  return (result, conflict);
}

// Insertion runs keep their nearest surviving anchors and their internal
// order. Equal priority runs use stable IDs, not arrival or device order.
List<String>? _mergeInsertions(
  Iterable<String> ids,
  Set<String> common,
  List<String> backbone,
  List<String> local,
  List<String> remote,
) {
  if (backbone.length == ids.length) return backbone;
  final outgoing = <String, Set<String>>{};
  final incoming = {for (final id in ids) id: 0};

  void addEdges(List<String> order, {required bool backboneEdges}) {
    for (var i = 1; i < order.length; i++) {
      final before = order[i - 1];
      final after = order[i];
      if (!backboneEdges && common.contains(before) && common.contains(after)) {
        continue;
      }
      if (outgoing.putIfAbsent(before, () => {}).add(after)) {
        incoming[after] = incoming[after]! + 1;
      }
    }
  }

  addEdges(backbone, backboneEdges: true);
  addEdges(local, backboneEdges: false);
  addEdges(remote, backboneEdges: false);
  final available = SplayTreeSet<String>();
  for (final entry in incoming.entries) {
    if (entry.value == 0) available.add(entry.key);
  }

  final result = <String>[];
  while (available.isNotEmpty) {
    final id = available.first;
    available.remove(id);
    result.add(id);
    for (final next in outgoing[id] ?? const <String>{}) {
      final remaining = incoming[next]! - 1;
      incoming[next] = remaining;
      if (remaining == 0) available.add(next);
    }
  }
  return result.length == incoming.length ? result : null;
}

// The selected side controls relative order. Keep items found only on the
// other side, attaching them after the previous shared anchor if available.
List<String> _preferredOrder(List<String> primary, List<String> secondary) {
  final pinned = primary.toSet();
  final unpinned = <String?, List<String>>{};
  String? anchor;
  for (final id in secondary) {
    if (pinned.contains(id)) {
      anchor = id;
    } else {
      unpinned.putIfAbsent(anchor, () => []).add(id);
    }
  }
  return [
    ...?unpinned[null],
    for (final id in primary) ...[id, ...?unpinned[id]],
  ];
}

/// A serializable map from escaped paths to changes. Entries omit `before`
/// on creation and `after` on deletion. Both keys may contain JSON null.
/// Keyed lists use `/@id` for item paths and `/#order` for their ID order.
SyncDoc syncDiff(SyncDoc before, SyncDoc after) {
  final delta = <String, dynamic>{};
  _diff('', _copyJson(before), _copyJson(after), delta);
  return delta;
}

void _diff(String path, Object? before, Object? after, SyncDoc delta) {
  if (_same(before, after)) return;
  if (before is SyncDoc && after is SyncDoc) {
    final keys = {...before.keys, ...after.keys}.toList()..sort();
    for (final key in keys) {
      _diff('$path/${_escape(key)}', _at(before, key), _at(after, key), delta);
    }
    return;
  }
  if (before is List<Object?> && after is List<Object?>) {
    final b = _keyed(before);
    final a = _keyed(after);
    if (b != null && a != null) {
      final ids = {...b.keys, ...a.keys}.toList()..sort();
      for (final id in ids) {
        _diff('$path/@${_escape(id)}', _at(b, id), _at(a, id), delta);
      }
      final bOrder = b.keys.toList();
      final aOrder = a.keys.toList();
      if (!_idEquality.equals(bOrder, aOrder)) {
        delta['$path/$_orderSegment'] = {'before': bOrder, 'after': aOrder};
      }
      return;
    }
  }
  delta[path] = {
    if (!identical(before, syncMissing)) 'before': before,
    if (!identical(after, syncMissing)) 'after': after,
  };
}

final class _Changes {
  final children = <String, _Changes>{};
  Map<Object?, Object?>? change;
}

/// Applies all changes to a copy of [before]. A malformed patch, wrong
/// previous value, overlapping path, or invalid item order is rejected.
SyncDoc applySyncDiff(SyncDoc before, SyncDoc delta) {
  final changes = _Changes();
  for (final entry in delta.entries) {
    final path = entry.key;
    final change = entry.value;
    if (!path.startsWith('/') ||
        change is! Map<Object?, Object?> ||
        change.isEmpty ||
        change.keys.any((key) => key != 'before' && key != 'after')) {
      throw const FormatException('Invalid sync change');
    }
    final segments = path.substring(1).split('/');
    if (segments.length > _maxDepth) {
      throw const FormatException('Sync change path is too deeply nested');
    }
    var node = changes;
    for (final segment in segments) {
      if (node.change != null) {
        throw const FormatException('Overlapping sync change paths');
      }
      node = node.children.putIfAbsent(segment, _Changes.new);
    }
    if (node.children.isNotEmpty) {
      throw const FormatException('Overlapping sync change paths');
    }
    node.change = change;
  }
  return _apply(_copyJson(before), changes, 0) as SyncDoc;
}

Object? _apply(Object? value, _Changes changes, int depth) {
  if (changes.change case final change?) {
    final before = change.containsKey('before')
        ? _copyJson(change['before'], depth)
        : syncMissing;
    if (!_same(value, before)) {
      throw const FormatException('Sync change does not match its baseline');
    }
    final after = change.containsKey('after')
        ? _copyJson(change['after'], depth)
        : syncMissing;
    if (_same(before, after)) {
      throw const FormatException('Sync change does not change its value');
    }
    return after;
  }

  if (changes.children.isEmpty) return value;
  if (value is SyncDoc) {
    for (final entry in changes.children.entries) {
      final key = _unescape(entry.key);
      final next = _apply(_at(value, key), entry.value, depth + 1);
      if (identical(next, syncMissing)) {
        value.remove(key);
      } else {
        value[key] = next;
      }
    }
    return value;
  }
  if (value is List<Object?>) {
    final items = _keyed(value);
    if (items != null) return _applyItems(items, changes, depth);
  }
  throw const FormatException('Sync change path does not match its container');
}

List<SyncDoc> _applyItems(
  Map<String, SyncDoc> items,
  _Changes changes,
  int depth,
) {
  final before = items.keys.toList();
  final orderChange = changes.children[_orderSegment];
  if (orderChange != null && orderChange.change == null) {
    throw const FormatException('Invalid sync list order change');
  }
  final order = orderChange == null
      ? before
      : _apply(before, orderChange, depth + 1);
  for (final entry in changes.children.entries) {
    final segment = entry.key;
    if (segment == _orderSegment) continue;
    if (!segment.startsWith('@') || segment.length == 1) {
      throw const FormatException('Invalid sync item path');
    }
    final id = _unescape(segment.substring(1));
    final next = _apply(_at(items, id), entry.value, depth + 1);
    if (identical(next, syncMissing)) {
      items.remove(id);
    } else if (next is SyncDoc && next['id'] == id) {
      items[id] = next;
    } else {
      throw const FormatException('Sync item must keep its path ID');
    }
  }

  if (order is! List<Object?> ||
      order.length != items.length ||
      order.toSet().length != order.length ||
      order.any((id) => id is! String || !items.containsKey(id))) {
    throw const FormatException('Sync list order must include each item once');
  }
  return [for (final id in order) items[id]!];
}
