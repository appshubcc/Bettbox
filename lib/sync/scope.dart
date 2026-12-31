import 'document.dart';
import 'merge.dart';

enum SyncCategory {
  profiles,
  nodes,
  rules,
  scripts,
  dns,
  settings,
  appearance,
  selection,
}

const defaultSyncCategories = {
  SyncCategory.profiles,
  SyncCategory.nodes,
  SyncCategory.rules,
  SyncCategory.scripts,
  SyncCategory.dns,
  SyncCategory.settings,
};

const allSyncCategories = {
  ...defaultSyncCategories,
  SyncCategory.appearance,
  SyncCategory.selection,
};

Set<SyncCategory> normalizeCategories(Set<SyncCategory> value) => {
  for (final category in value)
    if (value.contains(SyncCategory.profiles) ||
        !const {
          SyncCategory.nodes,
          SyncCategory.rules,
          SyncCategory.selection,
        }.contains(category))
      category,
};

/// Applying the visible change would also change a paused category.
final class SyncScopeDependency implements Exception {
  const SyncScopeDependency(this.category);
  final SyncCategory category;
}

/// Select from an empty document, not from Config defaults. Absence must stay
/// distinct from an explicit null, empty list, or reset to defaults.
SyncDoc scopedDocument(SyncDoc source, Set<SyncCategory> enabled) =>
    _combine(const {}, source, normalizeCategories(enabled));

/// A rejoining set is a delta, not a scope: rules can rejoin while profiles
/// have remained enabled. Forget only the new fields of the common ancestor.
SyncDoc resetScopeBase(SyncDoc previous, Set<SyncCategory> rejoining) =>
    _combine(const {}, previous, allSyncCategories.difference(rejoining));

/// Apply the same scoped merge separately to the local and remote documents.
/// Neither destination donates its hidden values to the other one.
/// Only [local] may discard the selection of a deleted subscription: it is
/// temporary UI state on this device, not permission to edit shared choices.
/// Set [alignProfiles] to false after joining so replacing a subscription
/// with one at the same URL does not transfer its old script or rule bindings.
SyncDoc overlayScope(
  SyncDoc original,
  SyncDoc visible,
  Set<SyncCategory> enabled, {
  bool local = false,
  bool alignProfiles = true,
}) {
  final active = normalizeCategories(enabled);
  if (active.isEmpty) return {...original};
  if (active.containsAll(allSyncCategories)) return {...visible};
  // The first merge can adopt the other device's ID for the same URL. Carry
  // hidden bindings, selections and per-profile fields over to that ID too.
  final before =
      local && alignProfiles && active.contains(SyncCategory.profiles)
      ? alignSyncIdentities(original, visible)
      : original;
  final result = _combine(before, visible, active);
  _protectDependencies(before, result, active, local: local);
  return result;
}

SyncCategory _root(String key) => switch (key) {
  'profiles' => SyncCategory.profiles,
  'nodes' => SyncCategory.nodes,
  'managedProps' || 'rules' => SyncCategory.rules,
  'scriptProps' || 'managedScript' => SyncCategory.scripts,
  'overrideDns' || 'nodeDns' => SyncCategory.dns,
  'themeProps' || 'proxiesStyle' => SyncCategory.appearance,
  'nodeSelections' => SyncCategory.selection,
  _ => SyncCategory.settings,
};

SyncCategory _profile(String key) => switch (key) {
  'overrideData' => SyncCategory.rules,
  'scriptId' || 'managed' => SyncCategory.scripts,
  _ => SyncCategory.profiles,
};

SyncCategory _clash(String key) => switch (key) {
  'dns' || 'hosts' => SyncCategory.dns,
  'rule' || 'proxy-groups' => SyncCategory.rules,
  _ => SyncCategory.settings,
};

SyncDoc _map(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : {};

Map<String, SyncDoc> _byId(Object? rows) => {
  if (rows is List)
    for (final row in rows)
      if (row is Map && row['id'] is String) row['id'] as String: _map(row),
};

SyncDoc _combine(SyncDoc original, SyncDoc visible, Set<SyncCategory> active) {
  SyncDoc fields(
    SyncDoc old,
    SyncDoc next,
    SyncCategory Function(String) owner,
  ) => {
    for (final entry in old.entries)
      if (!active.contains(owner(entry.key))) entry.key: entry.value,
    for (final entry in next.entries)
      if (active.contains(owner(entry.key))) entry.key: entry.value,
  };

  final result = fields(original, visible, _root);
  void section(String key, SyncCategory Function(String) owner) {
    final selected = fields(_map(original[key]), _map(visible[key]), owner);
    if (selected.isNotEmpty) {
      result[key] = selected;
    } else if (result[key] case final Map<Object?, Object?> value
        when value.isNotEmpty) {
      // All fields in this section are hidden or have been reset.
      result.remove(key);
    }
  }

  section('patchClashConfig', _clash);
  section(
    'managedProps',
    (key) => key == 'options' ? SyncCategory.scripts : SyncCategory.rules,
  );

  // If subscriptions are paused, keep their complete records even when the
  // independent script library is enabled. Otherwise split records by ID.
  final profiles = visible['profiles'];
  if (active.contains(SyncCategory.profiles) &&
      profiles is List &&
      (!active.contains(SyncCategory.rules) ||
          !active.contains(SyncCategory.scripts))) {
    final old = _byId(original['profiles']);
    result['profiles'] = [
      for (final row in profiles)
        if (row is Map)
          fields(old[row['id']] ?? const {}, _map(row), _profile)
        else
          row,
    ];
  }
  return result;
}

void _protectDependencies(
  SyncDoc before,
  SyncDoc after,
  Set<SyncCategory> active, {
  required bool local,
}) {
  final scripts = active.contains(SyncCategory.scripts);
  if (!active.contains(SyncCategory.profiles)) {
    if (!scripts) return;
    final library = _byId(_map(after['scriptProps'])['scripts']);
    for (final row in _byId(before['profiles']).values) {
      if (row['scriptId'] != null && !library.containsKey(row['scriptId'])) {
        throw const SyncScopeDependency(SyncCategory.profiles);
      }
    }
    return;
  }

  final profiles = _byId(after['profiles']);
  if (!active.contains(SyncCategory.selection)) {
    final selections = _map(after['nodeSelections']);
    final missing = selections.keys.where((id) => !profiles.containsKey(id));
    if (missing.isNotEmpty) {
      if (!local || !missing.every(_byId(before['profiles']).containsKey)) {
        throw const SyncScopeDependency(SyncCategory.selection);
      }
      final kept = {...selections}
        ..removeWhere((id, _) => !profiles.containsKey(id));
      if (kept.isEmpty) {
        after.remove('nodeSelections');
      } else {
        after['nodeSelections'] = kept;
      }
    }
  }
  if (!active.contains(SyncCategory.nodes)) {
    for (final node in _byId(after['nodes']).values) {
      if (_map(node['bindings']).keys.any((id) => !profiles.containsKey(id))) {
        throw const SyncScopeDependency(SyncCategory.nodes);
      }
    }
  }

  final rules = active.contains(SyncCategory.rules);
  if (rules && scripts) return;
  final prior = _byId(before['profiles']);
  for (final entry in prior.entries) {
    if (profiles.containsKey(entry.key)) continue;
    final profile = entry.value;
    if (!rules && _hasOverrides(profile['overrideData'])) {
      throw const SyncScopeDependency(SyncCategory.rules);
    }
    if (!scripts &&
        (profile['scriptId'] != null || profile['managed'] == true)) {
      throw const SyncScopeDependency(SyncCategory.scripts);
    }
  }
  if (!scripts) {
    // A bundle runs the managed script by default, even without a scriptId.
    // Changing profile type can also activate a previously dormant script.
    for (final entry in profiles.entries) {
      final profile = entry.value;
      final bundle = profile['bundle'] != null;
      if (bundle != (prior[entry.key]?['bundle'] != null) &&
          (bundle ||
              profile['scriptId'] != null ||
              profile['managed'] == true)) {
        throw const SyncScopeDependency(SyncCategory.scripts);
      }
    }
  }
}

// Config serializes the empty override for every ordinary subscription. It
// must not prevent deletion; disabled but populated rule lists still count.
bool _hasOverrides(Object? data) {
  if (data is! Map) return data != null;
  if (data.keys.any((key) => key != 'enable' && key != 'rule') ||
      data['enable'] == true) {
    return true;
  }
  final rule = data['rule'];
  if (rule is! Map) return rule != null;
  return rule.keys.any((key) => key != 'addedRules') ||
      (rule['addedRules'] != null &&
          !syncDocumentsEqual(rule['addedRules'], const []));
}
