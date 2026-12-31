import 'dart:convert';
import 'dart:io';

import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
import 'package:bett_box/sync/scope.dart';
import 'package:bett_box/sync/service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'remote_test.dart' show DavSyncTestServer;

SyncDoc _copy(SyncDoc doc) => jsonDecode(jsonEncode(doc)) as SyncDoc;

class _Server implements SyncRemote {
  RemoteState head = const RemoteState();
  int serial = 0;
  bool offline = false;
  void Function()? onWrite;

  @override
  Future<RemoteState> pull({RemoteState? cached}) async {
    if (offline) throw const SyncTransportError();
    return RemoteState.fromJson(_copy(head.toJson()));
  }

  @override
  Future<RemoteState> commit(
    RemoteState previous,
    SyncDoc document,
    List<SyncDoc> events,
  ) async {
    if (previous.version != head.version) throw const SyncRace();
    var cursor = head.document;
    for (final event in events) {
      final next = applySyncDiff(cursor, event['delta'] as SyncDoc);
      expect(applySyncDiff(next, event['inverse'] as SyncDoc), cursor);
      cursor = next;
    }
    expect(cursor, document);
    head = RemoteState(
      version: '${++serial}',
      exists: true,
      document: _copy(document),
      history: [...head.history, ...events.map(_copy)],
    );
    final hook = onWrite;
    onWrite = null;
    hook?.call();
    return head;
  }
}

class _Device {
  _Device(this.server, this.file, this.name, {this.register = false}) {
    restart();
  }
  final bool register;
  final SyncRemote server;
  final File file;
  final String name;
  late SyncService sync;
  bool active = true, failApply = false;
  SyncDoc doc = {'profiles': [], 'rules': [], 'color': 'blue'};

  void restart() {
    sync = SyncService(
      registerDevice: register,
      platform: name,
      remote: server,
      journal: SyncJournal(file),
      isCurrent: () => active,
      needsReview: (a, b) => a['script'] != b['script'],
      capture: (_) async => _copy(doc),
      validate: (next) async {
        if (next['invalid'] == true) throw const FormatException();
      },
      apply: (next, expected) async {
        expect(doc, expected);
        if (failApply) throw const FileSystemException();
        doc = _copy(next);
      },
    );
  }

  Future<void> join() async {
    final plan = await sync.synchronize();
    expect(plan!.first, isTrue);
    await sync.accept(plan, useRemote: plan.hasRemote);
  }
}

void main() {
  late Directory root;
  late _Server server;
  late _Device a, b;
  _Device device(String name) =>
      _Device(server, File('${root.path}/$name'), name);
  setUp(() async {
    root = await Directory.systemTemp.createTemp('bettbox_sync_');
    server = _Server();
    a = device('linux');
    b = device('android');
    a.doc['profiles'] = [
      {'id': 'expired'},
    ];
    await a.join();
    await b.join();
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'five independent journals exchange changes over encrypted WebDAV',
    () async {
      final http = await DavSyncTestServer.bind();
      addTearDown(http.close);
      final clients = [
        for (final name in [
          'linux',
          'android',
          'windows',
          'macos',
          'android-2',
        ])
          _Device(http.remote(), File('${root.path}/http-$name'), name),
      ];
      final writer = clients.first;
      final mobile = clients[1];
      writer.doc['profiles'] = [
        {'id': 'expired'},
      ];
      for (final client in clients) {
        await client.join();
      }
      writer.doc['rules'] = [
        {'id': 'desktop'},
      ];
      writer.doc['profiles'] = [];
      mobile.doc['rules'] = [
        {'id': 'phone'},
      ];
      final competing = await Future.wait([
        writer.sync.synchronize(),
        mobile.sync.synchronize(),
      ]);
      expect(competing, everyElement(isNull));
      final shared = await http.remote().pull();
      expect(
        shared.document['rules'],
        unorderedEquals([
          {'id': 'desktop'},
          {'id': 'phone'},
        ]),
      );
      expect(shared.document['profiles'], isEmpty);
      for (final client in clients) {
        client.restart();
        expect(await client.sync.synchronize(), isNull);
        expect(client.doc, shared.document);
      }
      final previous = _copy(writer.doc);
      writer.doc['color'] = 'gold';
      await writer.sync.synchronize();
      final event = (await writer.sync.plan()).history.last;
      final preview = await writer.sync.plan(rollbackId: event['id'] as String);
      expect(preview.merge.value, previous);
      await writer.sync.accept(preview);
      final latest = await http.remote().pull();
      expect(latest.document, previous);
      expect(latest.history.last['rollback'], event['id']);
      expect(latest.version, isNot(shared.version));
      expect(await mobile.sync.synchronize(), isNull);
      expect(mobile.doc, previous);
    },
  );

  test(
    'five replicas converge after a competing write and offline delete',
    () async {
      final others = [device('macos'), device('windows'), device('android-2')];
      for (final other in others) {
        await other.join();
      }
      a.doc['rules'] = [
        {'id': 'A'},
      ];
      a.doc['profiles'] = [];
      b.doc['rules'] = [
        {'id': 'B'},
      ];
      final stale = await b.sync.plan();
      await a.sync.synchronize();
      await expectLater(b.sync.accept(stale), throwsA(isA<SyncRace>()));
      b.restart();
      expect(await b.sync.synchronize(), isNull);
      final expected = server.head.document;
      expect(expected['profiles'], isEmpty);
      expect(
        expected['rules'],
        unorderedEquals([
          {'id': 'A'},
          {'id': 'B'},
        ]),
      );
      for (final other in [a, b, ...others]) {
        expect(await other.sync.synchronize(), isNull);
        expect(other.doc, expected);
      }
      expect(server.serial, 3);
    },
  );

  test(
    'offline edits survive restart, keep identity, and roll back individually',
    () async {
      server.offline = true;
      a.doc['color'] = 'orange';
      await a.sync.record();
      a.doc['color'] = 'red';
      await a.sync.record();
      await expectLater(
        a.sync.synchronize(),
        throwsA(isA<SyncTransportError>()),
      );
      final pending =
          (await a.sync.journal.read())!['pending'] as List<dynamic>;
      expect(pending, hasLength(2));
      a.restart();
      server.offline = false;
      b.doc['width'] = 9;
      await b.sync.synchronize();
      await a.sync.synchronize();
      final last = server.head.history.last;
      expect(last['id'], (pending.last as SyncDoc)['id']);
      expect(last['device'], server.head.history.first['device']);
      final before = server.serial;
      final rollback = await a.sync.plan(rollbackId: last['id'] as String);
      expect(rollback.merge.value['color'], 'orange');
      await a.sync.accept(rollback);
      expect(server.serial, before + 1);
      expect(server.head.history.last['rollback'], last['id']);
      await b.sync.synchronize();
      expect(b.doc, a.doc);
      expect(b.doc['color'], 'orange');
      expect(b.doc['width'], 9);
    },
  );

  test(
    'same-field conflicts are not auto-accepted; retain the losing edit',
    () async {
      a.doc['color'] = 'red';
      b.doc['color'] = 'green';
      await a.sync.synchronize();
      final plan = (await b.sync.synchronize())!;
      expect(plan.conflicts.single.path, '/color');
      await expectLater(b.sync.accept(plan), throwsA(isA<SyncFailure>()));
      expect(b.doc['color'], 'green');
      await b.sync.accept(plan, choices: {'/color': false});
      expect(b.doc['color'], 'red');
      final alternative = server.head.history.last['alternative'] as SyncDoc;
      expect(applySyncDiff(b.doc, alternative)['color'], 'green');
    },
  );

  test(
    'lost acknowledgement, restart and retry do not duplicate a commit',
    () async {
      a.doc['color'] = 'red';
      server.onWrite = () => throw const SyncTransportError();
      await expectLater(
        a.sync.synchronize(),
        throwsA(isA<SyncTransportError>()),
      );
      a.restart();
      expect(await a.sync.synchronize(), isNull);
      expect(server.serial, 2);
      expect(server.head.history, hasLength(2));
      expect((await a.sync.journal.read())!.containsKey('intent'), isFalse);
    },
  );

  test('user edit while publishing is never overwritten', () async {
    a.doc['color'] = 'red';
    server.onWrite = () => a.doc['color'] = 'green';
    await expectLater(a.sync.synchronize(), throwsA(isA<SyncFailure>()));
    expect(a.doc['color'], 'green');
    a.restart();
    expect(await a.sync.synchronize(), isNull);
    expect(server.head.document['color'], 'green');
  });

  test(
    'new script requires approval, even after an interrupted apply',
    () async {
      a.doc['script'] = 'changed';
      await a.sync.accept(await a.sync.plan());
      final plan = (await b.sync.synchronize())!;
      expect(plan.review, isTrue);
      b.failApply = true;
      await expectLater(
        b.sync.accept(plan),
        throwsA(isA<FileSystemException>()),
      );
      b.restart();
      b.failApply = false;
      expect(b.doc.containsKey('script'), isFalse);
      final retry = (await b.sync.synchronize())!;
      expect(retry.review, isTrue);
      await b.sync.accept(retry);
      expect(b.doc, a.doc);
      expect(server.serial, 2);
    },
  );

  test(
    'stale previews, disabled spaces and missing collections fail closed',
    () async {
      final preview = await a.sync.plan();
      a.doc['color'] = 'green';
      await expectLater(a.sync.accept(preview), throwsA(isA<SyncFailure>()));
      a.active = false;
      await expectLater(a.sync.plan(), throwsA(isA<SyncFailure>()));
      server.head = const RemoteState();
      await expectLater(b.sync.synchronize(), throwsA(isA<SyncFailure>()));
      expect(server.serial, 1);
      expect(b.doc['profiles'], isNotEmpty);
    },
  );

  test('publishing X while pulling Y cannot resurrect an undo during the HTTP acknowledgement', () async {
    final http = await DavSyncTestServer.bind();
    addTearDown(http.close);
    final desktop = _Device(
      http.remote(),
      File('${root.path}/desktop-http'),
      'macos',
    );
    final phone = _Device(
      http.remote(),
      File('${root.path}/phone-http'),
      'android',
    );
    await desktop.join();
    await phone.join();
    phone.doc['rules'] = [
      {'id': 'Y'},
    ];
    await phone.sync.record();
    expect(await phone.sync.synchronize(), isNull);
    desktop.doc['rules'] = [
      {'id': 'X'},
    ];
    await desktop.sync.record();
    final writes = http.headPreconditions.length;
    Future<void>? edit;
    http.beforeGet = (path) async {
      if (edit == null &&
          path == http.headPath &&
          http.headPreconditions.length > writes) {
        desktop.doc['rules'] = [];
        edit = desktop.sync.record();
      }
    };
    await expectLater(
      desktop.sync.synchronize(),
      throwsA(
        isA<SyncFailure>().having((e) => e.reason, 'reason', SyncIssue.stale),
      ),
    );
    expect(edit, isNotNull);
    await edit;
    expect(desktop.doc['rules'], isEmpty);
    expect((await http.remote().pull()).document['rules'], hasLength(2));
    desktop.restart();
    expect(await desktop.sync.synchronize(), isNull);
    expect(await phone.sync.synchronize(), isNull);
    expect(desktop.doc['rules'], [
      {'id': 'Y'},
    ]);
    expect(phone.doc, desktop.doc);
    expect((await http.remote().pull()).document, desktop.doc);
  });

  test('lost acknowledgement and a later peer edit keep both the undo and new remote data', () async {
    b.doc['rules'] = [
      {'id': 'phone'},
    ];
    await b.sync.synchronize();
    a.doc['rules'] = [
      {'id': 'desktop'},
    ];
    server.onWrite = () {
      a.doc['rules'] = [];
      throw const SyncTransportError();
    };
    await expectLater(a.sync.synchronize(), throwsA(isA<SyncTransportError>()));
    await b.sync.synchronize();
    b.doc['width'] = 4;
    await b.sync.synchronize();
    a.restart();
    expect(await a.sync.synchronize(), isNull);
    expect(server.head.document['rules'], [
      {'id': 'phone'},
    ]);
    expect(a.doc['width'], 4);
  });

  test('captures rapid edits before the asynchronous queue drains', () async {
    a.doc['color'] = 'orange';
    final first = a.sync.record();
    a.doc['color'] = 'blue';
    final second = a.sync.record();
    await Future.wait([first, second]);
    final pending = (await a.sync.journal.read())!['pending'] as List;
    expect(pending, hasLength(2));
    a.restart();
    expect(await a.sync.synchronize(), isNull);
    expect(server.head.history, hasLength(3));
    expect(server.head.document['color'], 'blue');
  });

  test(
    'an opt-out survives restart without either side losing its own values',
    () async {
      final noTheme = {...allSyncCategories}..remove(SyncCategory.appearance);
      a.doc['themeProps'] = {'themeMode': 'dark'};
      await a.sync.record();
      await a.sync.setCategories(noTheme);
      a.restart();
      b.doc['themeProps'] = {'themeMode': 'light'};
      b.doc['color'] = 'green';
      await b.sync.synchronize();
      a.doc['width'] = 16;
      expect(await a.sync.synchronize(), isNull);
      expect(a.sync.categories, noTheme);
      expect(a.doc['themeProps'], {'themeMode': 'dark'});
      expect(a.doc['color'], 'green');
      expect(server.head.document['themeProps'], {'themeMode': 'light'});
      expect(server.head.document['width'], 16);
      expect(jsonEncode(server.head.history.last), isNot(contains('dark')));
      await a.sync.setCategories(allSyncCategories);
      a.restart();
      final review = (await a.sync.synchronize())!;
      expect(review.scopeReview, isTrue);
      expect(review.conflicts.single.path, '/themeProps/themeMode');
      await a.sync.accept(review, useRemote: true);
      expect(a.doc['themeProps'], {'themeMode': 'light'});
      expect(await a.sync.synchronize(), isNull);
    },
  );

  test('device registrations and explicit aliases survive rename, history and rollback', () async {
    final http = await DavSyncTestServer.bind();
    addTearDown(http.close);
    final desktop = _Device(
      http.remote(),
      File('${root.path}/pc'),
      'linux',
      register: true,
    );
    final phone = _Device(
      http.remote(),
      File('${root.path}/tablet'),
      'android',
      register: true,
    );
    await desktop.sync.setAlias('  Office  ');
    await desktop.join();
    await phone.join();
    expect(desktop.doc, phone.doc);
    expect(desktop.doc, isNot(contains('syncDevices')));
    final seen = await desktop.sync.plan();
    expect(
      seen.devices.map((d) => d['platform']),
      unorderedEquals(['linux', 'android']),
    );
    expect(
      seen.devices.singleWhere(
        (d) => d['device'] == desktop.sync.deviceId,
      )['alias'],
      'Office',
    );
    expect(seen.history.where((e) => e.containsKey('name')), isEmpty);
    await desktop.sync.accept(seen);
    desktop.doc['color'] = 'rose';
    await desktop.sync.synchronize();
    final id = (await desktop.sync.plan()).history.last['id'] as String;
    await phone.sync.setAlias('手机');
    await phone.sync.synchronize();
    await desktop.sync.synchronize();
    final plan = await desktop.sync.plan(rollbackId: id);
    await desktop.sync.accept(plan);
    desktop.restart();
    await desktop.sync.initialize();
    expect(desktop.sync.alias, 'Office');
    expect(desktop.doc['color'], 'blue');
    expect(
      (await desktop.sync.plan()).devices.map((r) => r['alias']),
      unorderedEquals(['Office', '手机']),
    );
    final version = (await http.remote().pull()).version;
    await desktop.sync.synchronize();
    expect((await http.remote().pull()).version, version);
    await expectLater(
      desktop.sync.setAlias('x\ny'),
      throwsA(isA<SyncFailure>()),
    );
  });

  test(
    'undo is scoped to one selected change and three-way merges later edits',
    () async {
      a.doc['color'] = 'red';
      a.doc['width'] = 20;
      await a.sync.synchronize();
      final event = server.head.history.last['id'] as String;
      b.doc['height'] = 10;
      await b.sync.synchronize();
      await a.sync.synchronize();
      final undo = await a.sync.plan(undoId: event, undoPath: '/color');
      expect(undo.needsConfirmation, isTrue);
      expect(undo.updates.keys, ['/color']);
      await a.sync.accept(undo);
      expect(a.doc['color'], 'blue');
      expect(a.doc['width'], 20);
      expect(a.doc['height'], 10);
      expect(server.head.history.last['undo'], event);
      a.doc['width'] = 30;
      await a.sync.synchronize();
      final conflict = await a.sync.plan(undoId: event, undoPath: '/width');
      expect(conflict.conflicts.single.path, '/width');
      await expectLater(a.sync.accept(conflict), throwsA(isA<SyncFailure>()));
      await a.sync.accept(conflict, choices: {'/width': false});
      expect(server.head.document.containsKey('width'), isFalse);
      expect(server.head.document['height'], 10);
    },
  );

  test('a category change invalidates previews and disabled items cannot be undone', () async {
    a.doc['themeProps'] = {'themeMode': 'dark'};
    await a.sync.synchronize();
    final event = server.head.history.last['id'] as String;
    final old = await a.sync.plan();
    await a.sync.setCategories(
      {...allSyncCategories}..remove(SyncCategory.appearance),
    );
    await expectLater(a.sync.accept(old), throwsA(isA<SyncFailure>()));
    await expectLater(
      a.sync.plan(undoId: event, undoPath: '/themeProps'),
      throwsA(
        isA<SyncFailure>().having(
          (f) => f.reason,
          'reason',
          SyncIssue.disabled,
        ),
      ),
    );
    expect(server.head.document['themeProps'], {'themeMode': 'dark'});
  });

  test('queued notifications invalidate an earlier preview even after an edit is undone', () async {
    final preview = await a.sync.plan();
    a.doc['color'] = 'temporary';
    final edit = a.sync.record();
    a.doc['color'] = 'blue';
    final undo = a.sync.record();
    await Future.wait([edit, undo]);
    await expectLater(
      a.sync.accept(preview),
      throwsA(
        isA<SyncFailure>().having((f) => f.reason, 'reason', SyncIssue.stale),
      ),
    );
    await a.sync.synchronize();
    expect(server.head.history, hasLength(3));
    expect(server.head.document['color'], 'blue');
  });

  test(
    'a device that opts out of everything can still manage its own alias',
    () async {
      final isolated = _Device(
        server,
        File('${root.path}/isolated'),
        'android',
        register: true,
      );
      isolated.doc = {
        'color': 'private',
        'themeProps': {'themeMode': 'private-local'},
      };
      await isolated.sync.setCategories({});
      await isolated.sync.setAlias('Tablet');
      await isolated.join();
      expect(isolated.doc['color'], 'private');
      expect(server.head.document['color'], 'blue');
      expect(
        jsonEncode(server.head.toJson()),
        isNot(contains('private-local')),
      );
      expect((await isolated.sync.plan()).devices.single['alias'], 'Tablet');
      isolated.restart();
      await isolated.sync.initialize();
      expect(isolated.sync.categories, isEmpty);
      final serial = server.serial;
      isolated.doc['color'] = 'still local';
      expect(await isolated.sync.synchronize(), isNull);
      expect(server.serial, serial);
      expect(isolated.doc['color'], 'still local');
    },
  );

  test(
    're-enabling a category does not treat an absent local item as a deletion',
    () async {
      await a.sync.setCategories(
        {...allSyncCategories}..remove(SyncCategory.appearance),
      );
      b.doc['themeProps'] = {'themeMode': 'remote'};
      await b.sync.synchronize();
      await a.sync.synchronize();
      expect(a.doc.containsKey('themeProps'), isFalse);
      await a.sync.setCategories(allSyncCategories);
      final preview = (await a.sync.synchronize())!;
      expect(preview.scopeReview, isTrue);
      expect(preview.uploads, isEmpty);
      await a.sync.accept(preview);
      expect(a.doc['themeProps'], {'themeMode': 'remote'});
      expect(a.doc, server.head.document);
    },
  );

  test(
    'legacy pending changes cannot upload excluded values or a prior host name',
    () async {
      final journal = a.sync.journal;
      final state = (await journal.read())!;
      final old = {
        ...a.doc,
        'themeProps': {'themeMode': 'private-theme'},
        'width': 10,
      };
      await journal.write({
        ...state..remove('categories'),
        'observed': old,
        'pending': [
          {'name': 'private-host', 'delta': syncDiff(a.doc, old)},
        ],
      });
      a.doc = old;
      a.sync = SyncService(
        remote: server,
        journal: journal,
        platform: 'linux',
        isCurrent: () => true,
        categories: defaultSyncCategories,
        capture: (_) async => _copy(a.doc),
        validate: (doc) async {
          expect(doc.containsKey('invalid'), isFalse);
        },
        needsReview: (before, after) => false,
        apply: (value, expected) async {
          expect(a.doc, expected);
          a.doc = value;
        },
      );
      await a.sync.synchronize();
      expect(server.head.document['width'], 10);
      expect(a.doc['themeProps'], {'themeMode': 'private-theme'});
      expect(jsonEncode(server.head.toJson()), isNot(contains('private-')));
    },
  );

  test('an accepted registration is not a signal to overwrite edits after a stale plan', () async {
    final client = _Device(
      server,
      File('${root.path}/registered'),
      'android',
      register: true,
    );
    await client.join();
    a.doc['width'] = 15;
    await a.sync.synchronize();
    await client.sync.setAlias('Desk');
    client.doc['color'] = 'lime';
    server.onWrite = () {
      client.doc['color'] = 'blue';
    };
    await expectLater(client.sync.synchronize(), throwsA(isA<SyncFailure>()));
    client.restart();
    expect(await client.sync.synchronize(), isNull);
    expect(client.doc['color'], 'blue');
    expect(server.head.document['color'], 'blue');
    expect(client.doc['width'], 15);
    expect((await client.sync.plan()).devices.single['alias'], 'Desk');
  });

  test('rejects invalid shared data without advancing baseline', () async {
    server.head = RemoteState(
      exists: true,
      version: '2',
      document: {...server.head.document, 'invalid': true},
    );
    await expectLater(a.sync.synchronize(), throwsFormatException);
    expect(a.doc.containsKey('invalid'), isFalse);
    final cached = (await a.sync.journal.read())!['cached'] as SyncDoc;
    expect(cached['version'], '1');
  });
}
