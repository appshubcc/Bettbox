import 'dart:convert';
import 'dart:io';

import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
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
  _Device(this.server, this.file, this.name) {
    restart();
  }
  final SyncRemote server;
  final File file;
  final String name;
  late SyncService sync;
  bool active = true, failApply = false;
  SyncDoc doc = {'profiles': [], 'rules': [], 'color': 'blue'};

  void restart() {
    sync = SyncService(
      platform: name,
      label: name,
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
