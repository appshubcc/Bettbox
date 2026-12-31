import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/views/profiles/rule_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _own = Rule(id: 'a', value: 'DOMAIN,one.test,DIRECT');
const _shared = Rule(id: 'b', value: 'DOMAIN,two.test,DIRECT');
const _extra = Rule(id: 'c', value: 'DOMAIN,three.test,DIRECT');
const _local = Rule(id: 'a', value: 'DOMAIN,one.test,Local');
const _remote = Rule(id: 'a', value: 'DOMAIN,one.test,Remote');
const _id = 'profile';

OverrideData _data(List<Rule> rules, {bool enable = false}) => OverrideData(
  enable: enable,
  rule: OverrideRule(addedRules: rules),
);

void main() {
  late ProviderContainer store;
  late ProfileOverrideStateModel base;
  ProfileOverrideStateModel draft() => store.read(profileOverrideStateProvider);
  Profile profile() => globalState.config.profiles.single;
  List<Rule> shared() => globalState.config.managedProps.rules;

  void edit(
    List<Rule> rules, {
    Set<String> sharedIds = const {'b'},
    bool enable = false,
  }) {
    store
        .read(profileOverrideStateProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            overrideData: _data(rules, enable: enable),
            sharedRules: sharedIds,
          ),
        );
  }

  void sync(List<Rule> own, {List<Rule>? managed}) {
    store
        .read(profilesProvider.notifier)
        .updateProfile(
          _id,
          (profile) =>
              profile.copyWith(label: 'Renamed', overrideData: _data(own)),
        );
    if (managed != null) {
      store
          .read(managedSettingProvider.notifier)
          .updateState(
            (state) =>
                state.copyWith(rules: managed, options: {'region': true}),
          );
    }
  }

  Future<RuleSave> save([bool? Function(SyncConflict)? choose]) =>
      saveRuleDraft(
        store: store,
        profileId: _id,
        base: base,
        choose: (conflict, _, _) async {
          if (choose == null) fail('Unexpected conflict: ${conflict.path}');
          return choose(conflict);
        },
      );

  setUp(() {
    final previous = globalState.config;
    addTearDown(() {
      globalState.config = previous;
    });
    globalState.config = const Config(
      themeProps: ThemeProps(),
      profiles: [
        Profile(
          id: _id,
          autoUpdateDuration: Duration.zero,
          managed: true,
          overrideData: OverrideData(rule: OverrideRule(addedRules: [_own])),
        ),
      ],
      managedProps: ManagedProps(rules: [_shared]),
    );
    store = ProviderContainer.test();
    store.listen(profileOverrideStateProvider, (_, _) {});
    base = readRuleDraft(store, _id)!;
    store.read(profileOverrideStateProvider.notifier).updateState((_) => base);
  });

  test(
    'a sync while viewing is not an edit and cannot be reverted by saving',
    () async {
      sync([_remote], managed: [_extra]);
      final synced = globalState.config;
      expect(ruleDraftChanged(base, draft()), isFalse);
      expect(await save(), RuleSave.unchanged);
      expect(globalState.config, same(synced));
      expect(profile().overrideData.rule.rules, [_remote]);
      expect(shared(), [_extra]);
    },
  );

  test(
    'saving merges both lists, the switch and unrelated profile settings',
    () async {
      final edited = _shared.copyWith(value: 'DOMAIN,two.test,Local');
      edit([_own, edited], enable: true);
      sync([_remote], managed: [_extra, _shared]);
      expect(await save(), RuleSave.saved);
      expect(profile().overrideData, _data([_remote], enable: true));
      expect(profile().label, 'Renamed');
      expect(shared(), [_extra, edited]);
      expect(globalState.config.managedProps.options, {'region': true});
      expect(draft().sharedRules, {'b', 'c'});
      expect(draft().overrideData!.rule.rules, [_remote, _extra, edited]);
      expect(ruleDraftChanged(readRuleDraft(store, _id)!, draft()), isFalse);
    },
  );

  test('changing ownership and editing the target on another device leaves one rule', () async {
    edit([_own, _shared], sharedIds: {'a', 'b'});
    expect(ruleDraftChanged(base, draft()), isTrue);
    sync([_remote]);
    expect(await save(), RuleSave.saved);
    expect(profile().overrideData.rule.rules, isEmpty);
    expect(shared(), [_remote, _shared]);
  });

  test(
    'cancel after one choice keeps the full draft and writes neither list',
    () async {
      final edited = _shared.copyWith(value: 'DOMAIN,two.test,Local');
      edit([_local, edited]);
      sync([_remote], managed: []);
      final before = globalState.config;
      final pending = draft();
      final result = await save((conflict) {
        if (conflict.local == _local.value) return true;
        expect(conflict.remote, same(syncMissing));
        return null;
      });
      expect(result, RuleSave.cancelled);
      expect(globalState.config, same(before));
      expect(draft(), pending);
      expect(ruleDraftChanged(base, draft()), isTrue);
      expect(await save((c) => c.local == _local.value), RuleSave.saved);
      expect(profile().overrideData.rule.rules, [_local]);
      expect(shared(), isEmpty);
    },
  );

  test('a newer sync invalidates a previous choice before writing', () async {
    edit([_local, _shared], enable: true);
    sync([_remote]);
    final newer = _remote.copyWith(value: 'DOMAIN,one.test,Newer');
    final seen = <Object?>[];
    expect(
      await save((conflict) {
        seen.add(conflict.remote);
        if (seen.length == 1) {
          sync([newer], managed: [_shared, _extra]);
          return true;
        }
        return false;
      }),
      RuleSave.saved,
    );
    expect(seen, [_remote.value, newer.value]);
    expect(profile().overrideData, _data([newer], enable: true));
    expect(shared(), [_shared, _extra]);
  });

  test(
    'using synced changes resets the draft without a redundant write',
    () async {
      edit([_local, _shared]);
      sync([_remote]);
      final before = globalState.config;
      expect(await save((_) => false), RuleSave.unchanged);
      expect(globalState.config, same(before));
      expect(draft().overrideData!.rule.rules, [_remote, _shared]);
      base = draft();
      edit([_local, _shared]);
      expect(await save(), RuleSave.saved);
      expect(profile().overrideData.rule.rules, [_local]);
    },
  );

  test('non-managed profiles never copy or overwrite global rules', () async {
    store
        .read(profilesProvider.notifier)
        .updateProfile(_id, (state) => state.copyWith(managed: false));
    base = readRuleDraft(store, _id)!;
    store.read(profileOverrideStateProvider.notifier).updateState((_) => base);
    expect(draft().overrideData!.rule.rules, [_own]);
    edit([_local], sharedIds: {});
    sync([_own], managed: [_extra]);
    expect(await save(), RuleSave.saved);
    expect(profile().overrideData.rule.rules, [_local]);
    expect(shared(), [_extra]);
    expect(draft().sharedRules, isEmpty);
  });

  test(
    'a managed insertion and a profile reorder retain both priorities',
    () async {
      sync([_own, _extra]);
      base = readRuleDraft(store, _id)!;
      store
          .read(profileOverrideStateProvider.notifier)
          .updateState((_) => base);
      const added = Rule(id: 'd', value: 'DOMAIN,four.test,Local');
      edit([added, _own, _extra, _shared], sharedIds: {'b', 'd'});
      sync([_extra, _own]);
      expect(await save(), RuleSave.saved);
      expect(profile().overrideData.rule.rules, [_extra, _own]);
      expect(shared(), [added, _shared]);
    },
  );

  test(
    'a newly added match with different targets needs a choice in its scope',
    () async {
      final remote = _extra.copyWith(
        id: 'd',
        value: 'DOMAIN,three.test,Remote',
      );
      edit([_own, _extra, _shared], sharedIds: {'b', 'c'}, enable: true);
      sync([_own], managed: [remote, _shared]);
      expect(
        await save((conflict) {
          expect(conflict.base, same(syncMissing));
          expect(conflict.local, {..._extra.toJson(), 'shared': true});
          expect(conflict.remote, {...remote.toJson(), 'shared': true});
          return false;
        }),
        RuleSave.saved,
      );
      expect(shared(), [remote, _shared]);
      expect(profile().overrideData, _data([_own], enable: true));
    },
  );

  test(
    'a later draft change is not lost when confirming stale choices',
    () async {
      edit([_local, _shared]);
      sync([_remote]);
      expect(
        await save((_) {
          edit([_local, _extra, _shared]);
          return true;
        }),
        RuleSave.stale,
      );
      expect(profile().overrideData.rule.rules, [_remote]);
      expect(draft().overrideData!.rule.rules, [_local, _extra, _shared]);
    },
  );

  test(
    'a removed profile or changed mode cannot overwrite managed rules',
    () async {
      edit([_local], sharedIds: {});
      sync([_remote]);
      final profiles = store.read(profilesProvider.notifier);
      expect(
        await save((_) {
          profiles.updateProfile(
            _id,
            (profile) => profile.copyWith(managed: false),
          );
          return true;
        }),
        RuleSave.unavailable,
      );
      expect(profile().overrideData.rule.rules, [_remote]);
      expect(shared(), [_shared]);
      profiles.deleteProfileById(_id);
      expect(await save(), RuleSave.unavailable);
      expect(globalState.config.profiles, isEmpty);
      expect(shared(), [_shared]);
      expect(draft().overrideData!.rule.rules, [_local]);
    },
  );
}
