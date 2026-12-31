import 'dart:convert';

import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/undo.dart';
import 'package:flutter_test/flutter_test.dart';

SyncDoc _event(String id, SyncDoc before, SyncDoc after) => {
  'id': id,
  'delta': syncDiff(before, after),
  'inverse': syncDiff(after, before),
};

SyncDoc _rules(List<String> ids, {String value = 'old'}) => {
  'rules': [
    for (final id in ids) {'id': id, if (id == 'a') 'value': value},
  ],
};

void main() {
  test('rewinds newer events including registrations in a trimmed history', () {
    const before = {'flag': false, 'other': 0};
    const after = {'flag': true, 'other': 1};
    const joined = {
      ...after,
      'syncDevices': [
        {'device': 'new'},
      ],
    };
    const head = {...joined, 'later': 'keep'};
    final history = [
      _event('edit', before, after),
      {..._event('join', after, joined), 'registration': true},
      _event('later', joined, head),
    ];
    final undo = prepareUndo(head, history, 'edit', '/flag');
    expect(undo.base, after);
    expect(undo.target, {...after, 'flag': false});
    final result = mergeSync(undo.base, head, undo.target);
    expect(result.conflicts, isEmpty);
    expect(result.value, {...head, 'flag': false});
    expect(
      () => prepareUndo(head, history.sublist(1), 'edit', '/flag'),
      throwsFormatException,
    );
  });

  test(
    'later edits to the same field remain reviewable in the usual merge',
    () {
      const before = {'count': 1, 'other': 'before'};
      const after = {'count': 2, 'other': 'same batch'};
      const head = {'count': 3, 'other': 'later'};
      final history = [
        _event('edit', before, after),
        _event('later', after, head),
      ];
      final undo = prepareUndo(head, history, 'edit', '/count');
      final conflict = mergeSync(undo.base, head, undo.target).conflicts.single;
      expect(conflict.path, '/count');
      expect(conflict.base, 2);
      expect(conflict.local, 3);
      expect(conflict.remote, 1);
      expect(
        mergeSync(
          undo.base,
          head,
          undo.target,
          choices: {'/count': false},
        ).value,
        {...head, 'count': 1},
      );
    },
  );

  test(
    'undoing a list insertion or deletion retains sibling changes and order',
    () {
      final before = _rules(['a', 'b', 'c', 'd']);
      final after = _rules(['x', 'a', 'd', 'y'], value: 'new');
      final event =
          jsonDecode(jsonEncode(_event('batch', before, after))) as SyncDoc;
      expect(undoPaths(event), [
        '/rules/@a/value',
        '/rules/@b',
        '/rules/@c',
        '/rules/@x',
        '/rules/@y',
      ]);
      SyncDoc undo(String key) =>
          prepareUndo(after, [event], 'batch', '/rules/$key').target;
      expect(undo('@x'), _rules(['a', 'd', 'y'], value: 'new'));
      expect(undo('@b'), _rules(['x', 'a', 'b', 'd', 'y'], value: 'new'));
      expect(undo('@c'), _rules(['x', 'a', 'c', 'd', 'y'], value: 'new'));
      expect(undo('@a/value'), _rules(['x', 'a', 'd', 'y']));
      expect(() => undo('#order'), throwsFormatException);
      expect(after, _rules(['x', 'a', 'd', 'y'], value: 'new'));
      expect(event, _event('batch', before, after));
    },
  );

  test('undo of an insertion conflicts with a later edit to the same item', () {
    final before = _rules(['b']);
    final after = _rules(['a', 'b']);
    final head = _rules(['a', 'b', 'c'], value: 'later');
    final history = [
      _event('insert', before, after),
      _event('edit', after, head),
    ];
    const path = '/rules/@a';
    final undo = prepareUndo(head, history, 'insert', path);
    final result = mergeSync(undo.base, head, undo.target);
    expect(result.conflicts.single.path, path);
    expect(result.conflicts.single.remote, same(syncMissing));
    expect(result.value, head);
    final accepted = mergeSync(
      undo.base,
      head,
      undo.target,
      choices: {path: false},
    );
    expect(accepted.conflicts, isEmpty);
    expect(accepted.value, _rules(['b', 'c']));
  });

  test(
    'restores the old relative order without undoing edits or membership',
    () {
      final before = _rules(['a', 'b', 'c']);
      for (final ids in [
        ['c', 'b', 'a'],
        ['c', 'x', 'a'],
      ]) {
        final after = _rules(ids, value: 'new');
        final event = _event('sort', before, after);
        expect(undoPaths(event), contains('/rules/#order'));
        final undo = prepareUndo(after, [event], 'sort', '/rules/#order');
        expect(undo.target, _rules(['a', ids[1], 'c'], value: 'new'));
        expect(syncDiff(undo.base, undo.target).keys, ['/rules/#order']);
      }
    },
  );

  test(
    'nested items use escaped paths and raw IDs; null differs from absence',
    () {
      SyncDoc doc(List<String> ids) => {
        'groups': [
          {'id': 'g/1', ..._rules(ids)},
        ],
      };
      final before = {
        ...doc(['#@/~', 'b']),
        '#order': null,
      };
      final after = {
        ...doc(['x', 'b']),
        'other': null,
      };
      final history = [_event('edit', before, after)];
      SyncDoc undo(String path) =>
          prepareUndo(after, history, 'edit', path).target;
      expect(undo('/groups/@g~11/rules/@~3~2~1~0'), {
        ...doc(['x', '#@/~', 'b']),
        'other': null,
      });
      expect(undo('/~3order'), {...after, '#order': null});
      expect(undo('/other'), doc(['x', 'b']));
    },
  );

  test('device metadata and bootstrap events are never selectable', () {
    const before = {
      'syncDevices': {'alias': 'old'},
      'flag': false,
    };
    const after = {
      'syncDevices': {'alias': 'new'},
      'flag': true,
    };
    final event = _event('edit', before, after);
    expect(undoPaths(event), ['/flag']);
    expect(undoPaths(_event('registry', {}, after)), ['/flag']);
    expect(
      () => prepareUndo(after, [event], 'edit', '/syncDevices/alias'),
      throwsFormatException,
    );
    for (final key in ['bootstrap', 'registration']) {
      final excluded = {...event, key: true};
      expect(undoPaths(excluded), isEmpty);
      expect(
        () => prepareUndo(after, [excluded], 'edit', '/flag'),
        throwsFormatException,
      );
    }
  });

  test('rejects unknown paths, ambiguous events and broken histories', () {
    const after = {'flag': true};
    final event = _event('edit', {'flag': false}, after);
    expect(
      () => prepareUndo(after, [event], 'edit', '/other'),
      throwsFormatException,
    );
    for (final history in <List<SyncDoc>>[
      [],
      [event, event],
      [
        {...event, 'inverse': {}},
      ],
      [
        {
          ...event,
          'inverse': syncDiff(after, {'flag': 'wrong previous value'}),
        },
      ],
      [
        {...event, 'delta': null},
      ],
      [
        event,
        {'id': 'later', 'inverse': null},
      ],
      [
        event,
        _event('later', after, {'flag': 'changed'}),
      ],
    ]) {
      expect(
        () => prepareUndo(after, history, 'edit', '/flag'),
        throwsFormatException,
      );
    }
  });
}
