import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum RuleSave { saved, unchanged, cancelled, unavailable, stale, invalid }

/// An editor snapshot contains just the rules visible for this profile.
ProfileOverrideStateModel? readRuleDraft(ProviderContainer store, String id) {
  final profile = store.read(profilesProvider).getProfile(id);
  if (profile == null) return null;
  final shared = profile.isManaged
      ? store.read(managedSettingProvider).rules
      : const <Rule>[];
  final data = profile.overrideData;
  return ProfileOverrideStateModel(
    selectedRules: const {},
    managed: profile.isManaged,
    sharedRules: {for (final rule in shared) rule.id},
    overrideData: shared.isEmpty
        ? data
        : data.copyWith(
            rule: data.rule.updateRules((own) => [...own, ...shared]),
          ),
  );
}

bool ruleDraftChanged(
  ProfileOverrideStateModel base,
  ProfileOverrideStateModel draft,
) =>
    base.overrideData != draft.overrideData ||
    !setEquals(base.sharedRules, draft.sharedRules);

// Keep ownership on the item: moving a rule to managed mode on one device
// and editing its target on the other must not turn it into two rules.
SyncDoc _document(ProfileOverrideStateModel state) {
  final data = state.overrideData!;
  // The editor may prepend a shared rule above profile rules. Only ordering
  // within a scope is persisted, so compare the same layout on all sides.
  final own = <SyncDoc>[];
  final shared = <SyncDoc>[];
  for (final rule in data.rule.rules) {
    final global = state.sharedRules.contains(rule.id);
    (global ? shared : own).add({...rule.toJson(), 'shared': global});
  }
  return {
    'enable': data.enable,
    'rules': [...own, ...shared],
  };
}

bool _uniqueIds(ProfileOverrideStateModel state) {
  final ids = <String>{};
  return state.overrideData!.rule.rules.every(
    (rule) => rule.id.isNotEmpty && ids.add(rule.id),
  );
}

/// The dialog returns true for this draft, false for the synced rule and
/// null on cancellation (including the editor being unmounted).
Future<RuleSave> saveRuleDraft({
  required ProviderContainer store,
  required String profileId,
  required ProfileOverrideStateModel base,
  required Future<bool?> Function(
    SyncConflict conflict,
    ProfileOverrideStateModel draft,
    ProfileOverrideStateModel latest,
  )
  choose,
}) async {
  final draft = store.read(profileOverrideStateProvider);
  if (!ruleDraftChanged(base, draft)) return RuleSave.unchanged;
  if (draft.overrideData == null || draft.managed != base.managed) {
    return RuleSave.stale;
  }
  if (!_uniqueIds(base) || !_uniqueIds(draft)) return RuleSave.invalid;
  final original = _document(base);
  final local = _document(draft);
  final choices = <String, bool>{};
  ProfileOverrideStateModel? reviewed;
  while (true) {
    final latest = readRuleDraft(store, profileId);
    if (latest == null || latest.managed != base.managed) {
      return RuleSave.unavailable;
    }
    if (!_uniqueIds(latest)) return RuleSave.invalid;
    // A choice only applies to what the user actually reviewed. No await
    // separates this last read from the two synchronous provider writes.
    if (reviewed != latest) choices.clear();
    final merged = mergeSync(
      original,
      local,
      _document(latest),
      choices: choices,
    );
    if (merged.conflicts.isEmpty) {
      return _commit(store, profileId, merged.value);
    }
    final conflict = merged.conflicts.first;
    final decision = await choose(conflict, draft, latest);
    if (decision == null) return RuleSave.cancelled;
    if (ruleDraftChanged(draft, store.read(profileOverrideStateProvider))) {
      return RuleSave.stale;
    }
    reviewed = latest;
    choices[conflict.path] = decision;
  }
}

RuleSave _commit(ProviderContainer store, String id, SyncDoc merged) {
  final profile = store.read(profilesProvider).getProfile(id)!;
  final own = <Rule>[];
  final shared = <Rule>[];
  for (final row in (merged['rules'] as List<Object?>).cast<SyncDoc>()) {
    (row['shared'] == true ? shared : own).add(Rule.fromJson(row));
  }
  final data = profile.overrideData.copyWith(
    enable: merged['enable'] as bool,
    rule: profile.overrideData.rule.updateRules((_) => own),
  );
  final writeOwn = data != profile.overrideData;
  final writeShared =
      profile.isManaged &&
      !listEquals(store.read(managedSettingProvider).rules, shared);
  if (writeOwn) {
    store
        .read(profilesProvider.notifier)
        .updateProfile(id, (current) => current.copyWith(overrideData: data));
  }
  if (writeShared) {
    store
        .read(managedSettingProvider.notifier)
        .updateState((current) => current.copyWith(rules: shared));
  }
  final saved = readRuleDraft(store, id)!;
  store
      .read(profileOverrideStateProvider.notifier)
      .updateState(
        (state) => state.copyWith(
          overrideData: saved.overrideData,
          sharedRules: saved.sharedRules,
          selectedRules: const {},
        ),
      );
  return writeOwn || writeShared ? RuleSave.saved : RuleSave.unchanged;
}
