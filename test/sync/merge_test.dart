import 'dart:convert';
import 'dart:math';

import 'package:bett_box/sync/document.dart' show validateSyncData;
import 'package:bett_box/sync/merge.dart';
import 'package:flutter_test/flutter_test.dart';

SyncDoc _rules(List<String> ids, {Map<String, String> edits = const {}}) => {
  'rules': [
    for (final id in ids) {'id': id, 'value': edits[id] ?? id},
  ],
};

void main() {
  group('three-way sync merge', () {
    test(
      'merges resets of sparse settings by field, omitting empty sections',
      () {
        for (final section in [
          'appSetting',
          'themeProps',
          'proxiesStyle',
          'patchClashConfig',
        ]) {
          final base = {
            section: {'old': true},
          };
          final remote = {
            section: {'old': true, 'new': false},
          };
          final expected = {
            section: {'new': false},
          };
          final merged = mergeSync(base, {}, remote);
          expect(merged.conflicts, isEmpty);
          expect(merged.value, expected);
          expect(mergeSync(base, remote, {}).value, expected);
          expect(mergeSync(base, {}, base).value, isEmpty);
          expect(
            mergeSync(
              {
                section: {'a': 1, 'b': 2},
              },
              {
                section: {'a': 1},
              },
              {
                section: {'b': 2},
              },
            ).value,
            isEmpty,
          );
          expect(applySyncDiff(base, syncDiff(base, merged.value)), expected);
        }
      },
    );

    test('conflicts only on the reset field, preserving explicit null and unknown settings', () {
      final base = {
        'appSetting': {'locale': 'en'},
      };
      final remote = {
        'appSetting': {'locale': null, 'future': true},
      };
      final preview = mergeSync(base, {}, remote);
      final conflict = preview.conflicts.single;
      expect(conflict.path, '/appSetting/locale');
      expect(conflict.dependency, isFalse);
      expect(conflict.local, same(syncMissing));
      expect(conflict.remote, isNull);
      expect(preview.value, {
        'appSetting': {'future': true},
      });
      expect(
        mergeSync(base, {}, remote, choices: {conflict.path: false}).value,
        remote,
      );
      expect(
        mergeSync(
          {
            'unknown': {'a': 1},
          },
          {},
          {
            'unknown': {'a': 1, 'b': 2},
          },
        ).conflicts.single.path,
        '/unknown',
      );
    });

    test('preserves unrelated settings and rules on first contact', () {
      final local = {
        'settings': {'theme': 'dark', 'rules': null},
        ..._rules(['a', 'c']),
      };
      final remote = {
        'settings': {'timeout': 5},
        ..._rules(['b', 'c']),
      };
      final merged = mergeSync({}, local, remote);
      expect(merged.conflicts, isEmpty);
      expect(merged.value, {
        'settings': {'theme': 'dark', 'rules': null, 'timeout': 5},
        ..._rules(['a', 'b', 'c']),
      });
      expect(mergeSync({}, remote, local).value, merged.value);
    });

    test(
      'keeps both offline additions in the same gap and propagates deletes',
      () {
        final base = _rules(['a', 'removed', 'z']);
        final local = _rules(['a', 'x', 'z']);
        final remote = _rules(['a', 'removed', 'y', 'z']);
        final merged = mergeSync(base, local, remote);
        expect(merged.conflicts, isEmpty);
        expect(merged.value, _rules(['a', 'x', 'y', 'z']));
        expect(mergeSync(base, remote, local).value, merged.value);
        expect(mergeSync(local, local, merged.value).value, merged.value);
      },
    );

    test('combines concurrent edits to different fields of a single item', () {
      SyncDoc doc(String url, bool enabled) => {
        'profiles': [
          {'id': 'profile', 'url': url, 'enabled': enabled},
        ],
      };

      final merged = mergeSync(
        doc('old', true),
        doc('new', true),
        doc('old', false),
      );
      expect(merged.conflicts, isEmpty);
      expect(merged.value, doc('new', false));
    });

    test('exposes delete versus edit with distinguishable absent and null', () {
      final base = _rules(['a', 'b'], edits: {'a': 'old'});
      final local = _rules(['b', 'c']);
      final remote = _rules(['a', 'b'], edits: {'a': 'new'});
      final pending = mergeSync(base, local, remote);
      expect(pending.value, local);
      final conflict = pending.conflicts.single;
      expect(conflict.path, '/rules/@a');
      expect(conflict.base, {'id': 'a', 'value': 'old'});
      expect(conflict.local, same(syncMissing));
      expect(conflict.remote, {'id': 'a', 'value': 'new'});
      final resolved = mergeSync(
        base,
        local,
        remote,
        choices: {conflict.path: false},
      );
      expect(resolved.conflicts, isEmpty);
      expect(resolved.value, _rules(['a', 'b', 'c'], edits: {'a': 'new'}));
      expect(
        mergeSync(base, local, remote, choices: {conflict.path: true}).value,
        local,
      );

      final nullConflict = mergeSync(
        {'a': 1},
        {},
        {'a': null},
      ).conflicts.single;
      expect(nullConflict.local, same(syncMissing));
      expect(nullConflict.remote, isNull);
      expect(mergeSync({'a': 1}, {}, {'a': 1}).value, isEmpty);
      expect(mergeSync({'a': 1}, {'a': null}, {'a': 1}).value, {'a': null});
    });

    test('keeping an edited deletion can expose a second order conflict', () {
      final base = _rules(['a', 'b', 'c']);
      final local = _rules(['c', 'a']);
      final remote = _rules(['a', 'b', 'c'], edits: {'b': 'edited'});
      final initial = mergeSync(base, local, remote);
      expect(initial.conflicts.single.path, '/rules/@b');
      expect(initial.value, local);
      final keep = {'/rules/@b': false};
      final second = mergeSync(base, local, remote, choices: keep);
      expect(second.conflicts.single.path, '/rules/#order');
      for (final preferLocal in [true, false]) {
        final resolved = mergeSync(
          base,
          local,
          remote,
          choices: {...keep, '/rules/#order': preferLocal},
        );
        expect(resolved.conflicts, isEmpty);
        expect(
          resolved.value,
          preferLocal
              ? _rules(['c', 'a', 'b'], edits: {'b': 'edited'})
              : remote,
        );
        expect(
          applySyncDiff(local, syncDiff(local, resolved.value)),
          resolved.value,
        );
      }
    });

    test(
      'competing new rule targets require an explicit choice, not UUID order',
      () {
        const ours = {'id': 'z', 'value': 'DOMAIN-SUFFIX,example.org,DIRECT'};
        const theirs = {
          'id': 'a',
          'value': 'DOMAIN-SUFFIX, example.org, REJECT',
        };
        const localExtra = {'id': 'y', 'value': 'DOMAIN,local.org,DIRECT'};
        const remoteExtra = {'id': 'x', 'value': 'DOMAIN,remote.org,REJECT'};
        SyncDoc doc(List<SyncDoc> rules) => {
          'managedProps': {'rules': rules},
        };
        final base = doc([]);
        final local = doc([ours, localExtra]);
        final remote = doc([theirs, remoteExtra]);
        final result = mergeSync(base, local, remote);
        final conflict = result.conflicts.single;
        expect(conflict.path, '/managedProps/rules/@a');
        expect(conflict.base, same(syncMissing));
        expect(conflict.local, ours);
        expect(conflict.remote, theirs);
        expect(conflict.dependency, isFalse);
        expect(result.value, doc([remoteExtra, ours, localExtra]));
        final chosen = mergeSync(
          base,
          local,
          remote,
          choices: {conflict.path: false},
        );
        expect(chosen.conflicts, isEmpty);
        expect(chosen.value, doc([theirs, remoteExtra, localExtra]));
        expect(mergeSync(base, remote, local).value, chosen.value);
        expect(
          applySyncDiff(local, syncDiff(local, chosen.value)),
          chosen.value,
        );
      },
    );

    test(
      'recognizes MATCH and simple rule flags on the actual override path',
      () {
        SyncDoc doc(String id, String target) => {
          'profiles': [
            {
              'id': 'p',
              'overrideData': {
                'rule': {
                  'addedRules': [
                    {'id': '${id}1', 'value': 'GEOIP,CN,$target,no-resolve'},
                    {'id': '${id}2', 'value': 'MATCH,$target'},
                  ],
                },
              },
            },
          ],
        };
        final local = doc('l', 'DIRECT');
        final remote = doc('r', 'REJECT');
        final result = mergeSync({}, local, remote);
        const prefix = '/profiles/@p/overrideData/rule/addedRules';
        expect(result.conflicts.map((c) => c.path), [
          '$prefix/@l1',
          '$prefix/@l2',
        ]);
        expect(result.value, local);
        expect(
          mergeSync(
            {},
            local,
            remote,
            choices: {
              for (final conflict in result.conflicts) conflict.path: false,
            },
          ).value,
          remote,
        );
      },
    );

    test(
      'does not conflate scopes, flags, existing rules or ambiguous syntax',
      () {
        for (final (a, b, shared) in [
          ('GEOIP,CN,DIRECT,src', 'GEOIP,CN,REJECT', false),
          ('DOMAIN,example.org', 'DOMAIN,example.org,REJECT', false),
          ('SUB-RULE,(DOMAIN,a),x', 'SUB-RULE,(DOMAIN,a),y', false),
          ('DOMAIN,a,DIRECT', 'DOMAIN,a,REJECT', true),
          ('DOMAIN,a,DIRECT', 'DOMAIN,a,DIRECT', false),
        ]) {
          final left = {'id': 'a', 'value': a, 'shared': false};
          final right = {'id': 'b', 'value': b, 'shared': shared};
          final result = mergeSync(
            {},
            {
              'rules': [left],
            },
            {
              'rules': [right],
            },
          );
          expect(result.conflicts, isEmpty);
          expect(result.value['rules'], [left, right]);
        }
        final base = _rules(['a'], edits: {'a': 'DOMAIN,a,DIRECT'});
        final local = _rules(['a'], edits: {'a': 'DOMAIN,a,Proxy'});
        final remote = _rules(
          ['a', 'b'],
          edits: {'a': 'DOMAIN,a,DIRECT', 'b': 'DOMAIN,a,REJECT'},
        );
        final result = mergeSync(base, local, remote);
        expect(result.conflicts, isEmpty);
        expect(
          result.value,
          _rules(
            ['a', 'b'],
            edits: {'a': 'DOMAIN,a,Proxy', 'b': 'DOMAIN,a,REJECT'},
          ),
        );
      },
    );

    test('merges single-sided and independent reorders with value edits', () {
      final base = _rules(['a', 'b', 'c', 'd']);
      final local = _rules(['b', 'a', 'c', 'd'], edits: {'a': 'local'});
      final remote = _rules(['a', 'b', 'd', 'c'], edits: {'d': 'remote'});
      final merged = mergeSync(base, local, remote);
      expect(merged.conflicts, isEmpty);
      expect(
        merged.value,
        _rules(['b', 'a', 'd', 'c'], edits: {'a': 'local', 'd': 'remote'}),
      );
      expect(mergeSync(base, remote, local).value, merged.value);
    });

    test('preserves insertion anchors across a compatible reorder', () {
      final base = _rules(['a', 'b', 'c', 'd']);
      final local = _rules(['b', 'a', 'c', 'd']);
      final remote = _rules(['a', 'b', 'c', 'x', 'd']);
      final merged = mergeSync(base, local, remote);
      expect(merged.conflicts, isEmpty);
      expect(merged.value, _rules(['b', 'a', 'c', 'x', 'd']));
    });

    test(
      'reports competing order and keeps unrelated order and value edits',
      () {
        final base = _rules(['a', 'b', 'c', 'x', 'y']);
        final local = _rules(['b', 'a', 'c', 'x', 'y']);
        final remote = _rules(['a', 'c', 'b', 'y', 'x'], edits: {'a': 'new'});
        final result = mergeSync(base, local, remote);
        final conflict = result.conflicts.single;
        expect(conflict.path, '/rules/#order');
        expect(conflict.base, ['a', 'b', 'c', 'x', 'y']);
        expect(conflict.local, ['b', 'a', 'c', 'x', 'y']);
        expect(conflict.remote, ['a', 'c', 'b', 'y', 'x']);
        expect(
          result.value,
          _rules(['b', 'a', 'c', 'y', 'x'], edits: {'a': 'new'}),
        );
        final resolved = mergeSync(
          base,
          local,
          remote,
          choices: {conflict.path: false},
        );
        expect(resolved.conflicts, isEmpty);
        expect(resolved.value, remote);
      },
    );

    test(
      'reports incompatible insertion anchors instead of dropping an item',
      () {
        final base = _rules(['a', 'b']);
        final local = _rules(['b', 'a']);
        final remote = _rules(['a', 'new', 'b']);
        final result = mergeSync(base, local, remote);
        expect(result.conflicts.single.path, '/rules/#order');
        expect(result.value, _rules(['b', 'a', 'new']));
        expect(
          mergeSync(
            base,
            local,
            remote,
            choices: {'/rules/#order': false},
          ).value,
          remote,
        );
      },
    );

    test('treats non-keyed lists and JSON type changes atomically', () {
      final base = {
        'names': ['a'],
        'mode': 'manual',
      };
      final local = {
        'names': ['a', 'b'],
        'mode': {'auto': true},
      };
      final remote = {
        'names': ['a', 'c'],
        'mode': {'auto': false},
      };
      final result = mergeSync(base, local, remote);
      expect(result.value, local);
      expect(result.conflicts.map((conflict) => conflict.path), [
        '/mode',
        '/names',
      ]);
      expect(mergeSync(base, local, local).conflicts, isEmpty);
    });

    test('does not alias source documents', () {
      final base = _rules(['a']);
      final result = mergeSync(base, base, base);
      final source = base['rules'] as List<Object?>;
      final merged = result.value['rules'] as List<Object?>;
      merged.clear();
      expect(source, hasLength(1));
    });
  });

  group('sync dependency choices', () {
    const p = {
      'id': 'p',
      'url': 'https://example.org/p',
      'autoUpdateDuration': 1,
    };
    const other = {
      'id': 'q',
      'url': 'https://example.org/q',
      'autoUpdateDuration': 1,
    };
    const binding = {'all': true};
    const proxy = {'type': 'ss', 'name': 'node'};
    SyncDoc node(SyncDoc bindings, {bool enabled = true}) => {
      'id': 'n',
      'proxy': proxy,
      'bindings': bindings,
      'enable': enabled,
    };
    SyncDoc bundle(List<SyncDoc> members) => {
      'id': 'b',
      'autoUpdateDuration': 1,
      'bundle': {'members': members},
    };

    test('one decision covers new bindings, bundle members and selections for the same profile', () {
      final base = {
        'profiles': [p, other],
        'nodes': [
          node({'q': binding}),
        ],
      };
      final deleted = {
        'profiles': [other],
        'nodes': [
          node({'q': binding}, enabled: false),
        ],
      };
      final linked = {
        'profiles': [
          p,
          other,
          bundle([
            {'id': 'q'},
            {'id': 'p', 'prefix': 'edit'},
          ]),
        ],
        'nodes': [
          node({'p': binding, 'q': binding}),
        ],
        'nodeSelections': {
          'p': {'group': 'node'},
        },
        'testInterval': 42,
      };
      final expectedKeep = {
        ...linked,
        'nodes': [
          node({'p': binding, 'q': binding}, enabled: false),
        ],
      };
      final expectedRemove = {
        ...deleted,
        'profiles': [
          other,
          bundle([
            {'id': 'q'},
          ]),
        ],
        'testInterval': 42,
      };
      for (final isLocal in [true, false]) {
        final local = isLocal ? deleted : linked;
        final remote = isLocal ? linked : deleted;
        final result = mergeSync(base, local, remote);
        final conflict = result.conflicts.single;
        expect(conflict.path, '/profiles/@p');
        expect(conflict.dependency, isTrue);
        expect(conflict.base, p);
        expect(isLocal ? conflict.local : conflict.remote, same(syncMissing));
        expect(isLocal ? conflict.remote : conflict.local, p);
        expect(result.value, isLocal ? expectedRemove : expectedKeep);
        for (final keep in [true, false]) {
          final resolved = mergeSync(
            base,
            local,
            remote,
            choices: {conflict.path: keep != isLocal},
          );
          expect(resolved.conflicts, isEmpty);
          expect(resolved.value, keep ? expectedKeep : expectedRemove);
          validateSyncData(resolved.value);
          expect(
            applySyncDiff(base, syncDiff(base, resolved.value)),
            resolved.value,
          );
          expect(
            applySyncDiff(resolved.value, syncDiff(resolved.value, base)),
            base,
          );
        }
      }
    });

    test(
      'resolves each kind of new link, including edits to existing links',
      () {
        for (final kind in ['node', 'bundle', 'selection']) {
          SyncDoc doc(String? version, {bool deleted = false}) => {
            'profiles': [
              if (!deleted) p,
              if (kind == 'bundle')
                bundle([
                  if (version != null) {'id': 'p', 'prefix': version},
                ]),
            ],
            if (kind == 'node')
              'nodes': [
                node({
                  if (version != null) 'p': {'front': version},
                }),
              ],
            if (kind == 'selection' && version != null)
              'nodeSelections': {
                'p': {'group': version},
              },
          };
          for (final before in [null, 'old']) {
            final base = doc(before);
            final deleted = doc(null, deleted: true);
            final updated = doc('new');
            final pending = mergeSync(base, deleted, updated);
            expect(pending.conflicts.single.path, '/profiles/@p');
            expect(pending.conflicts.single.dependency, isTrue);
            expect(pending.value, deleted);
            final resolved = mergeSync(
              base,
              deleted,
              updated,
              choices: {'/profiles/@p': false},
            );
            expect(resolved.conflicts, isEmpty);
            expect(resolved.value, updated);
          }
        }
      },
    );

    test('a node rename does not turn removal of its unchanged binding into a conflict', () {
      final base = {
        'profiles': [p],
        'nodes': [
          node({'p': binding}),
        ],
      };
      final deleted = {
        'profiles': [],
        'nodes': [node({})],
      };
      final renamed = {
        ...node({'p': binding}),
        'proxy': {...proxy, 'name': 'new'},
      };
      final result = mergeSync(base, deleted, {
        ...base,
        'nodes': [renamed],
      });
      expect(result.conflicts, isEmpty);
      expect(result.value, {
        'profiles': [],
        'nodes': [
          {...renamed, 'bindings': {}},
        ],
      });
    });

    test('a script deletion conflicts with new references without deleting the owners', () {
      const script = {'id': 's', 'label': 'script', 'content': 'original'};
      final edited = {...script, 'content': 'edited'};
      const extra = {'id': 'other', 'label': 'other', 'content': ''};
      final base = {
        'scriptProps': {
          'scripts': [script],
        },
        'profiles': [
          {...p, 'scriptId': null},
        ],
      };
      final linked = {
        'scriptProps': {
          'scripts': [edited],
        },
        'profiles': [
          {...p, 'scriptId': 's'},
          {...other, 'scriptId': 's'},
        ],
      };
      final deleted = {
        'scriptProps': {
          'scripts': [extra],
        },
        'profiles': [
          {...p, 'label': 'new', 'scriptId': null},
        ],
      };
      final result = mergeSync(base, linked, deleted);
      final conflict = result.conflicts.single;
      expect(conflict.path, '/scriptProps/scripts/@s');
      expect(conflict.dependency, isTrue);
      expect(conflict.base, script);
      expect(conflict.local, edited);
      expect(conflict.remote, same(syncMissing));
      for (final keep in [true, false]) {
        final resolved = mergeSync(
          base,
          linked,
          deleted,
          choices: {conflict.path: keep},
        );
        expect(resolved.conflicts, isEmpty);
        expect(resolved.value['profiles'], [
          {...p, 'scriptId': keep ? 's' : null, 'label': 'new'},
          {...other, 'scriptId': keep ? 's' : null},
        ]);
        expect(resolved.value['scriptProps'], {
          'scripts': [extra, if (keep) edited],
        });
        validateSyncData(resolved.value);
      }
    });

    test(
      'restoring a subscription also checks its pre-existing script link',
      () {
        const script = {'id': 's', 'label': 'script', 'content': ''};
        final base = {
          'profiles': [
            {...p, 'scriptId': 's'},
          ],
          'scriptProps': {
            'scripts': [script],
          },
          'nodes': [],
        };
        final linked = {
          ...base,
          'nodes': [
            node({'p': binding}),
          ],
        };
        final deleted = <String, dynamic>{'nodes': []};
        final initial = mergeSync(base, deleted, linked);
        expect(initial.conflicts.single.path, '/profiles/@p');
        final keep = {'/profiles/@p': false};
        final next = mergeSync(base, deleted, linked, choices: keep);
        expect(next.conflicts.single.path, '/scriptProps/scripts/@s');
        expect(next.conflicts.single.dependency, isTrue);
        expect(next.value['profiles'], [
          {...p, 'scriptId': null},
        ]);
        validateSyncData(next.value);
        final complete = mergeSync(
          base,
          deleted,
          linked,
          choices: {...keep, next.conflicts.single.path: false},
        );
        expect(complete.conflicts, isEmpty);
        expect(complete.value, linked);
        validateSyncData(complete.value);
      },
    );

    test(
      'a single-item undo may leave an existing binding on the deleting side',
      () {
        final baseline = {
          'profiles': [p],
          'nodes': [
            node({'p': binding}),
          ],
        };
        final target = {...baseline, 'profiles': []};
        final preview = mergeSync(baseline, baseline, target);
        expect(preview.conflicts.single.dependency, isTrue);
        expect(preview.value, baseline);
        final resolved = mergeSync(
          baseline,
          baseline,
          target,
          choices: {'/profiles/@p': false},
        );
        expect(resolved.conflicts, isEmpty);
        expect(resolved.value, {
          'profiles': [],
          'nodes': [node({})],
        });
        expect(
          () => mergeSync(resolved.value, resolved.value, target),
          throwsFormatException,
        );
      },
    );
  });

  group('sync delta', () {
    test('records deletions, nulls, edits, and list order separately', () {
      final before = {
        ..._rules(['a', 'b']),
        'settings': {'delete': null, 'existing': true},
      };
      final after = {
        ..._rules(['new', 'a'], edits: {'a': 'edited'}),
        'settings': {'existing': null, 'insert': null},
      };
      final delta = syncDiff(before, after);
      expect(delta, {
        '/rules/@a/value': {'before': 'a', 'after': 'edited'},
        '/rules/@b': {
          'before': {'id': 'b', 'value': 'b'},
        },
        '/rules/@new': {
          'after': {'id': 'new', 'value': 'new'},
        },
        '/rules/#order': {
          'before': ['a', 'b'],
          'after': ['new', 'a'],
        },
        '/settings/delete': {'before': null},
        '/settings/existing': {'before': true, 'after': null},
        '/settings/insert': {'after': null},
      });
      final fromWire = jsonDecode(jsonEncode(delta)) as SyncDoc;
      expect(applySyncDiff(before, fromWire), after);
      expect(applySyncDiff(after, syncDiff(after, before)), before);
      expect(syncDiff(after, after), isEmpty);
      expect(() => applySyncDiff(after, fromWire), throwsFormatException);
    });

    test(
      'keeps escaped keys distinct from keyed arrays and order metadata',
      () {
        const id = '#order@x/y~z';
        final before = {
          ..._rules([id]),
          '': {'@id': 1, '#order': 2, 'a/b': 3, 'a~1b': 4},
        };
        final after = {
          ..._rules([id], edits: {id: 'new'}),
          '': {'@id': 4, '#order': 3, 'a/b': 2, 'a~1b': 1},
        };
        final delta = syncDiff(before, after);
        expect(delta.keys.toSet(), {
          '/rules/@~3order~2x~1y~0z/value',
          '//~2id',
          '//~3order',
          '//a~1b',
          '//a~01b',
        });
        expect(applySyncDiff(before, delta), after);
      },
    );

    test(
      'honors type replacement and does not invent a delete for absences',
      () {
        final before = {
          'a': ['old'],
          'b': {},
        };
        final after = {
          'a': _rules(['key'])['rules'],
          'c': [],
        };
        expect(syncDiff(before, after).keys, ['/a', '/b', '/c']);
        expect(applySyncDiff(before, syncDiff(before, after)), after);
      },
    );

    test('round-trips numbers with distinct JSON representations', () {
      final before = {'a': 1, 'b': 0.0};
      final after = {'a': 1.0, 'b': -0.0};
      final delta = jsonDecode(jsonEncode(syncDiff(before, after))) as SyncDoc;
      expect(delta.keys, ['/a', '/b']);
      expect(jsonEncode(applySyncDiff(before, delta)), jsonEncode(after));
      expect(() => applySyncDiff(after, delta), throwsFormatException);
    });

    test('rejects malformed changes without mutating the baseline', () {
      final before = {
        ..._rules(['a', 'b']),
        'null': null,
        'flag': false,
      };
      final malformed = <SyncDoc>[
        {
          '': {'after': {}},
        },
        {
          'flag': {'after': true},
        },
        {'/flag': true},
        {'/flag': {}},
        {
          '/flag': {'before': false, 'after': true, 'other': 2},
        },
        {
          '/flag': {'before': true},
        },
        {
          '/flag': {'before': false, 'after': false},
        },
        {
          '/null': {'after': 1},
        },
        {
          '/absent': {'before': null, 'after': 1},
        },
        {
          '/rules': {'before': before['rules']},
          '/rules/@a/value': {'before': 'a'},
        },
        {
          '/rules/@a/value': {'before': 'a'},
          '/rules': {'before': before['rules']},
        },
        {
          '/rules/@a/id': {'before': 'a', 'after': 'b'},
        },
        {
          '/rules/a/value': {'before': 'a', 'after': 'new'},
        },
        {
          '/rules/@~9': {
            'after': {'id': '~9'},
          },
        },
        {
          '/rules/@b': {
            'before': {'id': 'b', 'value': 'b'},
          },
        },
        {
          '/rules/#order': {
            'before': ['a', 'b'],
            'after': ['a', 'a'],
          },
        },
        {
          '/rules/#order': {
            'before': ['a', 'b'],
            'after': ['a', 'c'],
          },
        },
        {
          '/rules/#order': {
            'before': ['a', 'b'],
          },
        },
        {
          '/rules/#order/0': {'before': 'a', 'after': 'b'},
        },
        {
          '/flag/subkey': {'after': true},
        },
        {
          '/#order': {
            'after': [1],
          },
        },
        {
          '/flag': {'before': false, 'after': double.infinity},
        },
        {
          '/flag': {
            'before': false,
            'after': {1: 'non-string key'},
          },
        },
      ];
      for (final delta in malformed) {
        expect(
          () => applySyncDiff(before, delta),
          throwsFormatException,
          reason: '$delta',
        );
        expect(before, {
          ..._rules(['a', 'b']),
          'null': null,
          'flag': false,
        });
      }
    });

    test(
      'round-trips serializable incremental history over generated documents',
      () {
        final rng = Random(765);
        var before = _rules([]);
        for (var version = 0; version < 200; version++) {
          final ids = [
            for (var i = 0; i < 20; i++)
              if (rng.nextBool()) '$i',
          ]..shuffle(rng);
          final after = {
            ..._rules(
              ids,
              edits: {for (final id in ids) id: '${rng.nextInt(5)}'},
            ),
            if (rng.nextBool())
              'unknown': {
                'field': [null, rng.nextInt(5)],
              },
          };
          final diff =
              jsonDecode(jsonEncode(syncDiff(before, after))) as SyncDoc;
          final replayed = applySyncDiff(before, diff);
          expect(replayed, after, reason: 'version $version');
          before = replayed;
        }
      },
    );

    test('keeps many unchanged rules out of field-edit history', () {
      final ids = [for (var i = 0; i < 5000; i++) '$i'];
      final before = _rules(ids);
      final after = _rules(ids, edits: {'3240': 'changed'});
      final delta = syncDiff(before, after);
      expect(delta.keys, ['/rules/@3240/value']);
      expect(applySyncDiff(before, delta), after);
    });
  });
}
