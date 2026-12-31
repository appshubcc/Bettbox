import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:bett_box/common/identity.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
import 'package:flutter_test/flutter_test.dart';

const _testKey = 'loopback-fixture-key-01';
const _sensitiveText = 'isolated subscription fixture not for plaintext';
const _empty = RemoteState();

SyncDoc _document(int value) => {
  'profiles': [
    {'id': 'profile', 'name': 'p$value', 'source': _sensitiveText},
  ],
  'selected': value,
  'unchanged': List.generate(192, (i) => 'fixture-with-unchanged-payload-$i'),
};

SyncDoc _event(int number, SyncDoc before, SyncDoc after) => {
  'id': 'event-$number',
  'device': 'fixture-${number % 2}',
  'platform': number.isEven ? 'macos' : 'android',
  'at': DateTime.utc(
    2026,
    1,
    1,
  ).add(Duration(seconds: number)).toIso8601String(),
  'delta': syncDiff(before, after),
  'inverse': syncDiff(after, before),
  'extra': [
    null,
    false,
    {'withoutInterpretation': number},
  ],
};

void main() {
  late DavSyncTestServer server;

  setUp(() async => server = await DavSyncTestServer.bind());
  tearDown(() async => server.close());

  test(
    'uses an isolated encrypted space and pulls only missing batches',
    () async {
      final legacy = '/dav/${AppIdentity.displayName}/backup.zip';
      server.seed(legacy, utf8.encode('existing backup fixture'));
      final remote = server.remote();

      final empty = await remote.pull();
      expect(empty.toJson(), _empty.toJson());
      expect(server.requests.map((r) => r.method), ['GET']);

      final event1 = _event(1, empty.document, _document(1));
      final first = await remote.commit(empty, _document(1), [event1]);
      final firstObject = server.objectPaths.single;
      final event2 = _event(2, first.document, _document(2));
      final second = await remote.commit(first, _document(2), [event2]);
      expect(second.exists, isTrue);
      expect(second.version, isNot(first.version));
      expect(second.history, [event1, event2]);
      expect(
        server.files[legacy]!.bytes,
        utf8.encode('existing backup fixture'),
      );
      expect(server.requests.where((r) => r.path == legacy), isEmpty);
      expect(
        server.requests
            .where((r) => r.method == 'PUT')
            .every((r) => r.ifMatch != null || r.ifNoneMatch == '*'),
        isTrue,
      );

      final batchObject = server.objectPaths.singleWhere(
        (p) => p != firstObject,
      );
      expect(
        server.files[batchObject]!.bytes.length,
        lessThan(server.files[firstObject]!.bytes.length),
      );
      for (final path in [...server.objectPaths, server.headPath]) {
        final wire = server.files[path]!.bytes;
        expect(latin1.decode(wire), isNot(contains(_sensitiveText)));
        final decoder = ZipDecoder();
        final archive = decoder.decodeBytes(wire, password: _testKey);
        expect(decoder.directory.fileHeaders.single.compressionMethod, 99);
        expect(archive.files.single.name, 'sync.json');
      }

      final cached = RemoteState.fromJson(
        jsonDecode(jsonEncode(first.toJson())) as Map<String, dynamic>,
      );
      server.requests.clear();
      final incremental = await server.remote().pull(cached: cached);
      expect(incremental.toJson(), second.toJson());
      expect(server.getPaths, [server.headPath, batchObject]);
      server.requests.clear();
      expect(
        (await server.remote().pull(cached: incremental)).toJson(),
        second.toJson(),
      );
      expect(server.getPaths, [server.headPath]);
      server.requests.clear();
      expect((await server.remote().pull()).toJson(), second.toJson());
      expect(server.getPaths, [server.headPath, firstObject, batchObject]);

      // A corrupted local cache with a valid version cannot be used as a base.
      final corrupt = RemoteState(
        exists: true,
        version: second.version,
        document: _document(111),
        history: second.history,
      );
      server.requests.clear();
      expect(
        (await server.remote().pull(cached: corrupt)).toJson(),
        second.toJson(),
      );
      expect(server.getPaths, [server.headPath, firstObject, batchObject]);
      await expectLater(
        remote.commit(corrupt, _document(3), []),
        throwsA(isA<SyncCorruptData>()),
      );
    },
  );

  test(
    'different backup filenames have independent synchronization spaces',
    () async {
      final a = server.remote();
      final b = server.remote(fileName: 'separate/backup.zip');
      final original = await a.commit(_empty, _document(1), []);
      expect((await b.pull()).exists, isFalse);
      final other = await b.commit(_empty, _document(2), []);
      expect((await a.pull()).toJson(), original.toJson());
      expect((await b.pull()).toJson(), other.toJson());
      for (final path in server.files.keys) {
        expect(path, isNot(contains('separate')));
      }
    },
  );

  test('offline batches keep the most recent 64 complete events', () async {
    final writer = server.remote();
    final first = await writer.commit(_empty, _document(0), []);
    final events = [
      for (var i = 1; i <= 70; i++) _event(i, _document(i - 1), _document(i)),
    ];
    final finalState = await writer.commit(first, _document(70), events);
    expect(finalState.history, events.sublist(6));
    expect(
      (await server.remote().pull(cached: first)).toJson(),
      finalState.toJson(),
    );
    expect((await server.remote().pull()).toJson(), finalState.toJson());
  });

  test(
    'initialization is create-only even with two concurrent clients',
    () async {
      server.blockNextHeadPuts(2);
      final outcomes = await Future.wait([
        for (var i = 1; i <= 2; i++)
          _raceOutcome(
            server.remote().commit(_empty, _document(i), [
              _event(i, {}, _document(i)),
            ]),
          ),
      ]);
      expect(outcomes.whereType<SyncRace>(), hasLength(1));
      final winner = outcomes.whereType<RemoteState>().single;
      expect((await server.remote().pull()).toJson(), winner.toJson());
      expect(server.objectPaths, hasLength(1));
      expect(server.headPreconditions, ['*', '*']);
    },
  );

  test(
    'five stale concurrent writers cannot clobber the winning update',
    () async {
      final writer = server.remote();
      final base = await writer.commit(_empty, _document(0), []);
      final initialETag = server.files[server.headPath]!.etag;
      server.requests.clear();
      server.blockNextHeadPuts(5);
      final outcomes = await Future.wait([
        for (var i = 1; i <= 5; i++)
          _raceOutcome(
            server.remote().commit(base, _document(i), [
              _event(i, base.document, _document(i)),
            ]),
          ),
      ]);
      expect(outcomes.whereType<SyncRace>(), hasLength(4));
      final winner = outcomes.whereType<RemoteState>().single;
      expect(server.headPreconditions, List.filled(5, initialETag));
      expect((await writer.pull()).toJson(), winner.toJson());
      expect(server.objectPaths, hasLength(2));
      await expectLater(
        writer.commit(base, _document(8), []),
        throwsA(isA<SyncRace>()),
      );
      expect(server.headPreconditions, List.filled(5, initialETag));
    },
  );

  test(
    'revalidates a transient weak tag without using it for writes',
    () async {
      final writer = server.remote();
      final seen = <String>{};
      server.beforeGet = (path) async {
        final data = server.files[path];
        if (data == null || path.contains('/object-')) return;
        if (data.etag.startsWith('W/')) {
          server.seed(path, data.bytes);
          seen.add(server.files[path]!.etag);
        } else if (seen.add(data.etag)) {
          server.files[path] = (bytes: data.bytes, etag: 'W/${data.etag}');
        }
      };
      final base = await writer.commit(_empty, _document(1), []);
      final strong = server.files[server.headPath]!.etag;
      await writer.commit(base, _document(2), []);
      expect(server.headPreconditions, ['*', strong]);
      expect((await writer.pull()).document, _document(2));
    },
  );

  for (final mode in _ServerMode.values.where(
    (mode) => mode != _ServerMode.safe,
  )) {
    test('probes and refuses ${mode.name} before staging sync data', () async {
      server._mode = mode;
      await expectLater(
        server.remote().commit(_empty, _document(1), []),
        throwsA(isA<SyncUnsafeServer>()),
      );
      expect(server.objectPaths, isEmpty);
      expect(server.headPreconditions, isEmpty);
      expect(server.files, isEmpty);
    });
  }

  test('reconciles a lost acknowledgment for both object and head', () async {
    final writer = server.remote();
    final base = await writer.commit(_empty, _document(1), []);
    server.requests.clear();
    server.failObjectPutAfter = 1;
    server.failHeadPutAfter = 1;
    final edit = _event(2, base.document, _document(2));
    final state = await writer.commit(base, _document(2), [edit]);
    expect((await server.remote().pull()).toJson(), state.toJson());
    expect(state.history, [edit]);
    expect(
      server.requests.where(
        (r) => r.method == 'PUT' && r.path.contains('/object-'),
      ),
      hasLength(1),
    );
    expect(server.headPreconditions, hasLength(1));
  });

  test('transient errors before writes retry exact staged bytes', () async {
    final writer = server.remote();
    final base = await writer.commit(_empty, _document(1), []);
    server.requests.clear();
    server.failHeadGet = 1;
    server.failObjectPutBefore = 1;
    server.failHeadPutBefore = 1;
    final state = await writer.commit(base, _document(2), []);
    final objectPuts = server.requests
        .where((r) => r.method == 'PUT' && r.path.contains('/object-'))
        .toList();
    expect(objectPuts, hasLength(2));
    expect(objectPuts.first.path, objectPuts.last.path);
    expect(server.headPreconditions, hasLength(2));
    expect(server.headPreconditions.toSet(), hasLength(1));
    expect((await writer.pull()).toJson(), state.toJson());
  });

  test(
    'persistent head failure leaves the last published version untouched',
    () async {
      final writer = server.remote();
      final base = await writer.commit(_empty, _document(1), []);
      server.failHeadPutBefore = 3;
      await expectLater(
        writer.commit(base, _document(2), []),
        throwsA(
          isA<SyncTransportError>().having(
            (e) => e.retryable,
            'retryable',
            isTrue,
          ),
        ),
      );
      expect((await server.remote().pull()).toJson(), base.toJson());
      expect(
        (await writer.commit(base, _document(3), [])).document,
        _document(3),
      );
    },
  );

  test(
    'fails closed if staged writes are replaced or head data is missing',
    () async {
      final writer = server.remote();
      final base = await writer.commit(_empty, _document(1), []);
      server.requests.clear();
      server.truncateObjectAfterPut = true;
      await expectLater(
        writer.commit(base, _document(2), []),
        throwsA(isA<SyncCorruptData>()),
      );
      expect(server.headPreconditions, isEmpty);
      expect((await writer.pull()).toJson(), base.toJson());
      server.files.remove(server.headPath);
      await expectLater(
        writer.pull(cached: base),
        throwsA(
          isA<SyncCorruptData>().having(
            (e) => e.missingHead,
            'missingHead',
            isTrue,
          ),
        ),
      );
      await expectLater(
        writer.commit(base, _document(4), []),
        throwsA(isA<SyncRace>()),
      );
      expect(server.headPreconditions, isEmpty);
    },
  );

  test(
    'an absent or corrupted referenced object is not an uninitialized space',
    () async {
      final writer = server.remote();
      await writer.commit(_empty, _document(1), []);
      final path = server.objectPaths.single;
      final valid = server.files[path]!;
      server.files.remove(path);
      await expectLater(
        writer.pull(),
        throwsA(
          isA<SyncCorruptData>().having(
            (e) => e.missingHead,
            'missingHead',
            isFalse,
          ),
        ),
      );
      final tampered = Uint8List.fromList(valid.bytes)..[25] ^= 1;
      server.seed(path, tampered);
      await expectLater(writer.pull(), throwsA(isA<SyncCorruptData>()));
    },
  );

  test(
    'password errors, plaintext, partial and unknown-format heads never write',
    () async {
      final writer = server.remote();
      final base = await writer.commit(_empty, _document(1), []);
      final head = server.headPath;
      final saved = server.files[head]!;
      server.requests.clear();
      await expectLater(
        server.remote(key: '').pull(),
        throwsA(isA<SyncPasswordError>()),
      );
      expect(server.requests, isEmpty);
      await expectLater(
        server.remote(key: 'different-test-key').commit(base, _document(2), []),
        throwsA(isA<SyncPasswordError>()),
      );
      final zip = ZipDecoder().decodeBytes(saved.bytes, password: _testKey);
      final payload = jsonDecode(
        utf8.decode(zip.files.single.content),
      ) as Map<String, dynamic>;
      final content = ArchiveFile.bytes(
        'sync.json',
        utf8.encode(jsonEncode(payload)),
      );
      server.seed(head, ZipEncoder().encodeBytes(Archive()..addFile(content)));
      await expectLater(
        writer.commit(base, _document(2), []),
        throwsA(isA<SyncCorruptData>()),
      );
      payload['format'] = 2;
      server.seed(
        head,
        ZipEncoder(password: _testKey).encodeBytes(
          Archive()..addFile(
            ArchiveFile.bytes('sync.json', utf8.encode(jsonEncode(payload))),
          ),
        ),
      );
      await expectLater(
        writer.commit(base, _document(2), []),
        throwsA(isA<SyncUnsupportedVersion>()),
      );
      server.files[head] = saved;
      server.partialHead = true;
      await expectLater(
        writer.commit(base, _document(2), []),
        throwsA(isA<SyncCorruptData>()),
      );
      server.partialHead = false;
      expect((await writer.pull()).toJson(), base.toJson());
      expect(server.requests.where((r) => r.method != 'GET'), isEmpty);
    },
  );

  test('refuses redirects on exact-resource sync requests', () async {
    final alternate = await DavSyncTestServer.bind();
    addTearDown(alternate.close);
    server.redirectHead = 'http://127.0.0.1:${alternate.port}/target';
    await expectLater(server.remote().pull(), throwsA(isA<SyncUnsafeServer>()));
    expect(alternate.requests, isEmpty);
    expect(server.headPreconditions, isEmpty);
  });

  test('compacts, cleans retired objects, and rebuilds an offline reader with rollback data', () async {
    final writer = server.remote();
    final initial = await writer.commit(_empty, _document(1), [
      _event(1, {}, _document(1)),
    ]);
    final oldSnapshot = server.objectPaths.single;
    final unrelated = oldSnapshot.replaceFirst(
      RegExp(r'object-[0-9a-f]+\.zip$'),
      'unrelated.zip',
    );
    server.seed(unrelated, [9, 8, 7]);
    final paused = Completer<void>();
    final release = Completer<void>();
    server.beforeGet = (path) async {
      if (path == oldSnapshot && !paused.isCompleted) {
        paused.complete();
        await release.future;
      }
    };
    final offlineRead = server.remote().pull();
    var latest = initial;
    try {
      await paused.future.timeout(const Duration(seconds: 5));
      for (var i = 2; i <= 66; i++) {
        final next = _document(i);
        latest = await writer.commit(latest, next, [
          _event(i, latest.document, next),
        ]);
        if (i == 17) expect(server.files.containsKey(oldSnapshot), isTrue);
      }
    } finally {
      release.complete();
    }
    expect(server.files.containsKey(oldSnapshot), isFalse);
    expect(server.files.containsKey(unrelated), isTrue);
    expect(server.objectPaths.length, lessThan(30));
    final rebuilt = await offlineRead;
    expect(rebuilt.toJson(), latest.toJson());
    expect(rebuilt.history.map((e) => e['id']), [
      for (var i = 3; i <= 66; i++) 'event-$i',
    ]);
    server.requests.clear();
    expect(
      (await server.remote().pull(cached: initial)).toJson(),
      latest.toJson(),
    );
    expect(server.getPaths.length, 3); // head, compacted snapshot, newest batch
    final reversed = applySyncDiff(
      rebuilt.document,
      rebuilt.history.last['inverse'] as SyncDoc,
    );
    expect(reversed, _document(65));
    final rollback = await writer.commit(latest, reversed, [
      _event(67, latest.document, reversed),
    ]);
    expect(rollback.version, isNot(initial.version));
    expect(rollback.version, isNot(latest.version));
    expect(rollback.history.last['id'], 'event-67');
    expect((await writer.pull()).toJson(), rollback.toJson());
  }, timeout: const Timeout(Duration(minutes: 2)));
}

Future<Object> _raceOutcome(Future<RemoteState> result) async {
  try {
    return await result;
  } on SyncRace catch (e) {
    return e;
  }
}

enum _ServerMode { safe, weakTags, fixedTags, ignoreIfMatch, ignoreIfNoneMatch }

typedef _Call = ({
  String method,
  String path,
  String? ifMatch,
  String? ifNoneMatch,
});
typedef _Stored = ({Uint8List bytes, String etag});

final class DavSyncTestServer {
  DavSyncTestServer(this._server) {
    _subscription = _server.listen(_serve);
  }

  static Future<DavSyncTestServer> bind() async =>
      DavSyncTestServer(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  static const testKey = _testKey;

  final HttpServer _server;
  late final StreamSubscription<HttpRequest> _subscription;
  final files = <String, _Stored>{};
  final requests = <_Call>[];
  final _directories = <String>{'/dav/'};
  int _generation = 0;
  Completer<void>? _headGate;
  int _gateRemaining = 0;
  _ServerMode _mode = _ServerMode.safe;
  int failHeadGet = 0;
  int failObjectPutBefore = 0;
  int failObjectPutAfter = 0;
  int failHeadPutBefore = 0;
  int failHeadPutAfter = 0;
  bool truncateObjectAfterPut = false;
  bool partialHead = false;
  String? redirectHead;
  Future<void> Function(String path)? beforeGet;

  int get port => _server.port;
  Iterable<String> get objectPaths =>
      files.keys.where((p) => p.contains('/object-'));
  String get headPath => files.keys.singleWhere((p) => p.endsWith('/head.zip'));
  List<String> get getPaths =>
      requests.where((r) => r.method == 'GET').map((r) => r.path).toList();
  List<String?> get headPreconditions => requests
      .where((r) => r.method == 'PUT' && r.path.endsWith('/head.zip'))
      .map((r) => r.ifMatch ?? r.ifNoneMatch)
      .toList();

  WebDavSyncRemote remote({
    String key = _testKey,
    String fileName = 'backup.zip',
  }) => WebDavSyncRemote(dav(fileName: fileName), key);

  DAV dav({String fileName = 'backup.zip'}) => DAV(
    uri: 'http://127.0.0.1:$port/dav/',
    user: 'fixture-user',
    password: 'fixture-login',
    fileName: fileName,
  );

  void seed(String path, List<int> bytes) {
    final etag = switch (_mode) {
      _ServerMode.weakTags => 'W/"${++_generation}"',
      _ServerMode.fixedTags => '"fixed"',
      _ => '"${++_generation}"',
    };
    files[path] = (bytes: Uint8List.fromList(bytes), etag: etag);
  }

  void blockNextHeadPuts(int count) {
    _headGate = Completer<void>();
    _gateRemaining = count;
  }

  Future<void> _serve(HttpRequest req) async {
    final path = req.uri.path;
    final response = req.response;
    final ifMatch = req.headers.value(HttpHeaders.ifMatchHeader);
    final ifNoneMatch = req.headers.value(HttpHeaders.ifNoneMatchHeader);
    final isHead = path.endsWith('/head.zip');
    final isObject = path.contains('/object-');
    requests.add((
      method: req.method,
      path: path,
      ifMatch: ifMatch,
      ifNoneMatch: ifNoneMatch,
    ));
    try {
      switch (req.method) {
        case 'MKCOL':
          response.statusCode = _directories.add(path)
              ? HttpStatus.created
              : HttpStatus.methodNotAllowed;
        case 'GET':
          await beforeGet?.call(path);
          final data = files[path];
          if (isHead && redirectHead != null) {
            response.statusCode = HttpStatus.temporaryRedirect;
            response.headers.set(HttpHeaders.locationHeader, redirectHead!);
          } else if (isHead && failHeadGet > 0) {
            failHeadGet--;
            response.statusCode = HttpStatus.serviceUnavailable;
          } else if (data == null) {
            response.statusCode = HttpStatus.notFound;
          } else {
            response.headers.set(HttpHeaders.etagHeader, data.etag);
            if (isHead && partialHead) {
              response.statusCode = HttpStatus.partialContent;
              response.headers.set(
                'content-range',
                'bytes 0-0/${data.bytes.length}',
              );
              response.add(data.bytes.take(1).toList());
            } else {
              response.contentLength = data.bytes.length;
              response.add(data.bytes);
            }
          }
        case 'PUT':
          final body = await req.fold<BytesBuilder>(
            BytesBuilder(copy: false),
            (buffer, chunk) => buffer..add(chunk),
          );
          final gate = _headGate;
          if (isHead && gate != null && _gateRemaining > 0) {
            if (--_gateRemaining == 0) gate.complete();
            await gate.future.timeout(const Duration(seconds: 10));
          }
          final current = files[path];
          final missing = !_directories.contains(
            path.substring(0, path.lastIndexOf('/') + 1),
          );
          if (missing) {
            response.statusCode = HttpStatus.conflict;
          } else if ((_mode != _ServerMode.ignoreIfNoneMatch &&
                  ifNoneMatch == '*' &&
                  current != null) ||
              (_mode != _ServerMode.ignoreIfMatch &&
                  ifMatch != null &&
                  ifMatch != current?.etag)) {
            response.statusCode = HttpStatus.preconditionFailed;
          } else if (isObject && failObjectPutBefore > 0) {
            failObjectPutBefore--;
            response.statusCode = HttpStatus.serviceUnavailable;
          } else if (isHead && failHeadPutBefore > 0) {
            failHeadPutBefore--;
            response.statusCode = HttpStatus.serviceUnavailable;
          } else {
            seed(
              path,
              isObject && truncateObjectAfterPut ? [1] : body.takeBytes(),
            );
            if (isHead && failHeadPutAfter > 0) {
              failHeadPutAfter--;
              response.statusCode = HttpStatus.serviceUnavailable;
            } else if (isObject && failObjectPutAfter > 0) {
              failObjectPutAfter--;
              response.statusCode = HttpStatus.serviceUnavailable;
            } else {
              response.statusCode = current == null
                  ? HttpStatus.created
                  : HttpStatus.noContent;
            }
          }
        case 'DELETE':
          response.statusCode = files.remove(path) == null
              ? HttpStatus.notFound
              : HttpStatus.noContent;
        default:
          response.statusCode = HttpStatus.methodNotAllowed;
      }
    } finally {
      await response.close();
    }
  }

  Future<void> close() async {
    await _server.close(force: true);
    await _subscription.cancel();
  }
}
