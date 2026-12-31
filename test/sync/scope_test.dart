import 'package:bett_box/models/models.dart';
import 'package:bett_box/sync/document.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/scope.dart';
import 'package:flutter_test/flutter_test.dart';

final _defaults = Config(themeProps: const ThemeProps());
final _config = _defaults.copyWith(
  profiles: const [
    Profile(
      id: 'p',
      url: 'https://example.org/p',
      autoUpdateDuration: Duration(hours: 4),
      selectedMap: {'Proxy': 'East'},
      scriptId: 'custom',
      overrideData: OverrideData(
        rule: OverrideRule(
          addedRules: [Rule(id: 'private', value: 'DOMAIN,example.org')],
        ),
      ),
    ),
  ],
  nodes: const [
    ProxyNode(
      id: 'n',
      proxy: {'name': 'East', 'type': 'ss', 'server': 'east.example.org'},
      bindings: {'p': NodeBinding(all: true)},
    ),
  ],
  scriptProps: const ScriptProps(
    scripts: [Script(id: 'custom', label: 'Custom', content: 'return true;')],
  ),
  managedProps: const ManagedProps(
    options: {'custom': true},
    rules: [Rule(id: 'shared', value: 'DOMAIN,example.com')],
  ),
  overrideDns: true,
  nodeDns: false,
  patchClashConfig: _defaults.patchClashConfig.copyWith(
    dns: _defaults.patchClashConfig.dns.copyWith(enable: false),
    hosts: const {'example.org': '192.0.2.1'},
    ipv6: false,
    rule: const ['MATCH,DIRECT'],
  ),
  themeProps: const ThemeProps(primaryColor: 0xff000000),
  proxiesStyle: _defaults.proxiesStyle.copyWith(showHiddenItems: true),
  appSetting: const AppSettingProps(locale: 'ja'),
);

SyncDoc _project(Config config) => projectSyncDocumentFromJson(
  config.toJson(),
  _defaults.toJson(),
  profileFiles: const {},
  scriptBodies: const {},
);

final _doc = <String, dynamic>{
  ..._project(_config),
  'managedScript': 'return false;',
  'futureRoot': {'revision': 7},
};

void _expectDependency(SyncDoc Function() apply, SyncCategory category) {
  expect(
    apply,
    throwsA(
      isA<SyncScopeDependency>().having(
        (e) => e.category,
        'category',
        category,
      ),
    ),
  );
}

void main() {
  test('the default is opt-in for theme and node selections', () {
    expect(defaultSyncCategories, SyncCategory.values.take(6).toSet());
    expect(allSyncCategories, SyncCategory.values.toSet());
    final noProfiles = allSyncCategories.difference({SyncCategory.profiles});
    expect(normalizeCategories(noProfiles), {
      SyncCategory.scripts,
      SyncCategory.dns,
      SyncCategory.settings,
      SyncCategory.appearance,
    });
    expect(noProfiles, hasLength(7));
    expect(
      normalizeCategories({
        SyncCategory.rules,
        SyncCategory.nodes,
        SyncCategory.selection,
      }),
      isEmpty,
    );
  });

  test(
    'every scope round-trips a real Config without mutating either input',
    () {
      final initial = syncJsonMap(_doc);
      for (var mask = 0; mask < 1 << SyncCategory.values.length; mask++) {
        final enabled = {
          for (final category in SyncCategory.values)
            if (mask & (1 << category.index) != 0) category,
        };
        final visible = scopedDocument(_doc, enabled);
        validateSyncData(visible);
        expect(overlayScope(_doc, visible, enabled), initial);
        expect(scopedDocument(const {}, enabled), isEmpty);
        expect(visible, scopedDocument(initial, enabled));
      }
      expect(_doc, initial);
      expect(scopedDocument(_doc, allSyncCategories), initial);
      expect(scopedDocument(_doc, const {}), isEmpty);
    },
  );

  test('either side can join with no records and no shared ancestor', () {
    for (final enabled in [
      defaultSyncCategories,
      {SyncCategory.profiles},
      {SyncCategory.scripts},
      {
        SyncCategory.profiles,
        SyncCategory.rules,
        SyncCategory.nodes,
        SyncCategory.selection,
      },
      {SyncCategory.settings, SyncCategory.dns},
    ]) {
      final full = scopedDocument(_doc, enabled);
      final fresh = scopedDocument(_project(_defaults), enabled);
      for (final empty in [<String, dynamic>{}, fresh]) {
        for (final (local, cloud) in [(empty, full), (full, empty)]) {
          final merge = mergeSync(const {}, local, cloud);
          expect(merge.conflicts, isEmpty);
          expect(overlayScope(_doc, merge.value, enabled), _doc);
          expect(overlayScope(const {}, merge.value, enabled), full);
        }
      }
    }
  });

  test('mixed settings sections can be independently selected and reset', () {
    const dns = {SyncCategory.dns};
    const settings = {SyncCategory.settings};
    final clash = _doc['patchClashConfig'] as SyncDoc;
    expect(scopedDocument(_doc, dns), {
      'nodeDns': false,
      'overrideDns': true,
      'patchClashConfig': {
        'dns': clash['dns'],
        'hosts': {'example.org': '192.0.2.1'},
      },
    });
    expect((clash['dns'] as SyncDoc)['enable'], isFalse);
    expect(scopedDocument(_doc, settings), {
      'futureRoot': _doc['futureRoot'],
      'appSetting': _doc['appSetting'],
      'patchClashConfig': {'ipv6': false},
    });
    expect(scopedDocument(_doc, {SyncCategory.appearance}), {
      'themeProps': {'primaryColor': 0xff000000},
      'proxiesStyle': {'showHiddenItems': true},
    });
    final reset = overlayScope(_doc, const {}, dns);
    expect(reset['patchClashConfig'], {
      'ipv6': false,
      'rule': ['MATCH,DIRECT'],
    });
    expect(scopedDocument(reset, dns), isEmpty);
    expect(scopedDocument(reset, settings), scopedDocument(_doc, settings));
    expect(overlayScope(scopedDocument(_doc, dns), const {}, dns), isEmpty);
  });

  test(
    'each side keeps its own hidden overrides and scripts after a reorder',
    () {
      const enabled = {SyncCategory.profiles};
      final first = _config.profiles.single;
      final second = first.copyWith(
        id: 'q',
        url: 'https://example.org/q',
        overrideData: const OverrideData(),
        scriptId: null,
        selectedMap: const {},
      );
      final local = _project(_config.copyWith(profiles: [first, second]));
      final cloud = _project(
        _config.copyWith(
          profiles: [
            second.copyWith(
              scriptId: 'custom',
              overrideData: first.overrideData,
            ),
            first.copyWith(
              label: 'Edited',
              scriptId: null,
              overrideData: const OverrideData(),
            ),
          ],
        ),
      );
      final visible = scopedDocument(cloud, enabled);
      final download = overlayScope(local, visible, enabled, local: true);
      expect(
        download,
        _project(
          _config.copyWith(
            profiles: [
              second,
              first.copyWith(label: 'Edited'),
            ],
          ),
        ),
      );
      expect(overlayScope(cloud, visible, enabled), cloud);
      validateSyncData(download);
    },
  );

  test('hidden values follow the original ID and a unique source alias, not list positions', () {
    const enabled = {SyncCategory.profiles};
    final old = _config.profiles.single;
    final incoming = _project(
      _config.copyWith(
        profiles: [
          old.copyWith(
            id: 'new',
            url: 'https://example.org/new',
            managed: true,
          ),
          old.copyWith(
            id: 'renamed',
            label: 'Edited',
            scriptId: null,
            overrideData: const OverrideData(),
          ),
        ],
      ),
    );
    final visible = scopedDocument(incoming, enabled);
    final rows = (visible['profiles'] as List).cast<SyncDoc>();
    for (final row in rows) {
      expect(row, isNot(contains('overrideData')));
      expect(row, isNot(contains('scriptId')));
      expect(row, isNot(contains('managed')));
    }
    // Even when handed an unfiltered document, only enabled fields may cross.
    final next = overlayScope(_doc, incoming, enabled, local: true);
    expect(next, overlayScope(_doc, visible, enabled, local: true));
    validateSyncData(next);
    final restored = Config.fromJson(
      restoreSyncConfig(
        syncJsonMap(_config.toJson()),
        next,
        syncJsonMap(_defaults.toJson()),
      ),
    );
    final added = restored.profiles.first;
    expect(added.scriptId, isNull);
    expect(added.managed, isFalse);
    expect(added.overrideData, const OverrideData());
    expect(added.selectedMap, isEmpty);
    final edited = restored.profiles.last;
    expect(edited.id, 'renamed');
    expect(edited.label, 'Edited');
    expect(edited.scriptId, old.scriptId);
    expect(edited.overrideData, old.overrideData);
    expect(edited.selectedMap, old.selectedMap);
    expect(restored.nodes.single.bindings.keys, ['renamed']);
    expect(next['managedScript'], _doc['managedScript']);
  });

  test(
    'URL reuse never transfers paused script bindings to an unrelated ID',
    () {
      final enabled = allSyncCategories.difference({SyncCategory.scripts});
      final replacement = _project(
        _config.copyWith(
          profiles: [_config.profiles.single.copyWith(id: 'new')],
        ),
      );
      final visible = scopedDocument(replacement, enabled);
      _expectDependency(
        () => overlayScope(_doc, visible, enabled),
        SyncCategory.scripts,
      );
      _expectDependency(
        () => overlayScope(
          _doc,
          visible,
          enabled,
          local: true,
          alignProfiles: false,
        ),
        SyncCategory.scripts,
      );
    },
  );

  test(
    'scripts can sync independently, but cannot remove a hidden reference',
    () {
      const scripts = {SyncCategory.scripts};
      final visible = scopedDocument(_doc, scripts);
      expect(visible, {
        'scriptProps': _doc['scriptProps'],
        'managedScript': _doc['managedScript'],
        'managedProps': {
          'options': {'custom': true},
        },
      });
      final next = overlayScope(_doc, {
        'scriptProps': _doc['scriptProps'],
        'profiles': [],
      }, scripts);
      expect(next['profiles'], _doc['profiles']);
      expect(next['managedScript'], isNull);
      expect(
        next['managedProps'],
        {..._doc['managedProps'] as SyncDoc}..remove('options'),
      );
      _expectDependency(
        () => overlayScope(_doc, const {}, scripts),
        SyncCategory.profiles,
      );
    },
  );

  test('paused dependencies cannot be orphaned by a profile deletion', () {
    for (final paused in [
      SyncCategory.nodes,
      SyncCategory.rules,
      SyncCategory.scripts,
      SyncCategory.selection,
    ]) {
      final enabled = allSyncCategories.difference({paused});
      final empty = scopedDocument(_project(_defaults), enabled);
      _expectDependency(() => overlayScope(_doc, empty, enabled), paused);
    }
    // Empty defaults are not user rules. A normal subscription can be deleted.
    const profiles = {SyncCategory.profiles};
    final ordinary = _project(
      _defaults.copyWith(
        profiles: [
          _config.profiles.single.copyWith(
            overrideData: const OverrideData(),
            scriptId: null,
            selectedMap: const {},
          ),
        ],
      ),
    );
    expect(
      overlayScope(ordinary, const {'profiles': []}, profiles)['profiles'],
      isEmpty,
    );
  });

  test('only a local apply drops selections belonging to removed profiles', () {
    final retained = _config.profiles.single.copyWith(
      id: 'keep',
      url: 'https://example.org/keep',
      selectedMap: {'Proxy': 'West'},
    );
    final both = _project(
      _config.copyWith(profiles: [..._config.profiles, retained]),
    );
    final one = _project(_config.copyWith(profiles: [retained]));
    final visible = scopedDocument(one, defaultSyncCategories);
    _expectDependency(
      () => overlayScope(both, visible, defaultSyncCategories),
      SyncCategory.selection,
    );
    final next = overlayScope(
      both,
      visible,
      defaultSyncCategories,
      local: true,
    );
    expect(next, one);
    validateSyncData(next);
    final none = overlayScope(
      one,
      _project(_defaults),
      defaultSyncCategories,
      local: true,
    );
    expect(none, isNot(contains('nodeSelections')));
    validateSyncData(none);
  });

  test('a new bundle cannot implicitly enable the managed script', () {
    _expectDependency(
      () => overlayScope(
        const {},
        const {
          'profiles': [
            {
              'id': 'bundle',
              'bundle': {'members': []},
            },
          ],
        },
        {SyncCategory.profiles},
      ),
      SyncCategory.scripts,
    );
  });

  test(
    'rejoining missing selections are additions, not a propagated delete',
    () {
      final base = resetScopeBase(_doc, {SyncCategory.selection});
      final local = {..._doc, 'overrideNtp': true}..remove('nodeSelections');
      final merged = mergeSync(base, local, _doc);
      expect(merged.conflicts, isEmpty);
      expect(merged.value, {..._doc, 'overrideNtp': true});
    },
  );

  test(
    'rejoining forgets only that category, including fields inside profiles',
    () {
      for (final category in SyncCategory.values) {
        final base = resetScopeBase(_doc, {category});
        if (category != SyncCategory.profiles) {
          expect(
            base,
            scopedDocument(_doc, allSyncCategories.difference({category})),
          );
        } else {
          expect(base, {..._doc}..remove('profiles'));
        }
      }
      final base = resetScopeBase(_doc, {
        SyncCategory.rules,
        SyncCategory.scripts,
      });
      final row = (base['profiles'] as List).single as SyncDoc;
      expect(row['id'], 'p');
      expect(row, isNot(contains('overrideData')));
      expect(row, isNot(contains('scriptId')));
      expect(row, isNot(contains('managed')));
      expect(resetScopeBase(_doc, allSyncCategories), isEmpty);
      expect(resetScopeBase(_doc, const {}), _doc);
    },
  );
}
