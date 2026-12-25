import 'dart:convert';
import 'dart:math';

import 'package:bett_box/sync/merge.dart';
import 'package:flutter_test/flutter_test.dart';

SyncDoc _rules(List<String> ids, {Map<String, String> edits = const {}}) => {
  'rules': [
    for (final id in ids) {'id': id, 'value': edits[id] ?? id},
  ],
};

void main() {
  group('three-way sync merge', () {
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
