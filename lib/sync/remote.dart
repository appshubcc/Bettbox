import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:dio/dio.dart';

import '../common/dav_client.dart';
import '../common/identity.dart';
import '../models/models.dart';
import 'merge.dart';

abstract interface class SyncRemote {
  Future<RemoteState> pull({RemoteState? cached});
  Future<RemoteState> commit(
    RemoteState previous,
    SyncDoc document,
    List<SyncDoc> events,
  );
}

final class RemoteState {
  const RemoteState({
    this.document = const {},
    this.version = '',
    this.exists = false,
    this.history = const [],
  });

  final SyncDoc document;
  final String version;
  final bool exists;

  /// Complete events, oldest first, within the retention window.
  final List<SyncDoc> history;

  factory RemoteState.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    final exists = json['exists'];
    if (version is! String || exists is! bool) throw const SyncCorruptData();
    return RemoteState(
      document: _asDoc(json['document']),
      version: version,
      exists: exists,
      history: _asDocs(json['history']),
    );
  }

  Map<String, dynamic> toJson() => {
    'document': document,
    'version': version,
    'exists': exists,
    'history': history,
  };
}

sealed class SyncRemoteException implements Exception {
  const SyncRemoteException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class SyncRace extends SyncRemoteException {
  const SyncRace() : super('The remote sync version changed');
}

final class SyncUnsupportedVersion extends SyncRemoteException {
  const SyncUnsupportedVersion() : super('Unsupported remote sync format');
}

final class SyncUnsafeServer extends SyncRemoteException {
  const SyncUnsafeServer()
    : super('WebDAV does not provide safe conditional sync writes');
}

final class SyncPasswordError extends SyncRemoteException {
  const SyncPasswordError()
    : super('Missing or incorrect sync backup password');
}

final class SyncCorruptData extends SyncRemoteException {
  const SyncCorruptData({this.missingHead = false})
    : super('Invalid or incomplete remote sync data');

  final bool missingHead;
}

final class SyncPayloadTooLarge extends SyncRemoteException {
  const SyncPayloadTooLarge() : super('Sync data exceeds the supported size');
}

final class SyncTransportError extends SyncRemoteException {
  const SyncTransportError({this.statusCode, this.retryable = false})
    : super('WebDAV sync request failed');

  final int? statusCode;
  final bool retryable;
}

/// Commits are visible only by changing the encrypted head. Snapshots and
/// batches are write-once, each named with a client-generated unique ID.
final class WebDavSyncRemote implements SyncRemote {
  WebDavSyncRemote(DAV dav, String password)
    : _dav = DAVTransport(uri: dav.uri, user: dav.user, password: dav.password),
      _password = password,
      _space = _digest(utf8.encode(dav.fileName));

  static const _parent = '/${AppIdentity.displayName}/device-sync';
  final DAVTransport _dav;
  final String _password;
  final String _space;
  Future<void>? _writeProbe;

  String get _root => '$_parent/$_space';
  String get _headPath => '$_root/head.zip';
  String _objectPath(String id) => '$_root/object-$id.zip';

  @override
  Future<RemoteState> pull({RemoteState? cached}) async {
    _requirePassword();
    var head = await _readHead();
    if (head == null) {
      if (cached?.exists ?? false) {
        throw const SyncCorruptData(missingHead: true);
      }
      return const RemoteState();
    }
    for (var attempt = 0; ; attempt++) {
      final manifest = head!.manifest;
      if (cached != null && cached.exists) {
        final revision = _Revision.tryParse(cached.version);
        if (revision != null) {
          final distance = manifest.latest.revision.number - revision.number;
          if (distance < 0 ||
              (distance < manifest.recent.length &&
                  manifest.recent[manifest.recent.length - 1 - distance] !=
                      cached.version)) {
            throw const SyncCorruptData();
          }
        }
      }
      try {
        return await _readState(manifest, cached);
      } on _MissingObject {
        // A reader can be paused across multiple compactions. Only a newer
        // authenticated head explains a referenced object disappearing.
        head = await _readHead();
        if (head == null ||
            head.manifest.latest.revision.number <=
                manifest.latest.revision.number) {
          throw const SyncCorruptData();
        }
        if (attempt >= 2) throw const SyncRace();
      }
    }
  }

  @override
  Future<RemoteState> commit(
    RemoteState previous,
    SyncDoc document,
    List<SyncDoc> events,
  ) async {
    _requirePassword();
    // Take a copy before asynchronous work; callers can still edit locally.
    final nextDocument = _asDoc(_normalized(document));
    final newEvents = _keepHistory(
      const [],
      _asDocs(_normalized(events)),
      writing: true,
    );
    final baseDocument = _asDoc(_normalized(previous.document));
    final baseHistory = _asDocs(_normalized(previous.history));
    final head = await _readHead();
    if (head == null
        ? previous.exists
        : head.manifest.latest.version != previous.version ||
              !previous.exists) {
      throw const SyncRace();
    }
    final old = head?.manifest;
    final tag = head?.etag;
    if (old != null) {
      if (tag == null) throw const SyncUnsafeServer();
      if (await _stateHash(baseDocument, baseHistory) != old.latest.stateHash) {
        throw const SyncCorruptData();
      }
    }
    await _ensureWrites();

    final version = '${(old?.latest.revision.number ?? 0) + 1}:${_randomId()}';
    final next = RemoteState(
      exists: true,
      version: version,
      document: nextDocument,
      history: _keepHistory(baseHistory, newEvents),
    );
    final stateHash = await _stateHash(next.document, next.history);
    final retired = await _pruneRetired(old);
    final snapshot = old == null || old.batches.length >= _maxBatches;
    final object = snapshot
        ? <String, dynamic>{'document': next.document, 'history': next.history}
        : <String, dynamic>{
            'parent': previous.version,
            'delta': syncDiff(baseDocument, next.document),
            'events': newEvents,
          };
    final objectBytes = await _encode(
      snapshot ? 'snapshot' : 'batch',
      version,
      object,
    );
    final reference = _Ref(version, _digest(objectBytes), stateHash);
    if (snapshot && old != null) {
      for (final ref in old.live) {
        retired[ref.version] = reference.revision.number;
      }
    }
    // Don't block future commits if the server doesn't allow deletion. The
    // ledger contains only previously authenticated, no-longer-live objects.
    final recent = [...?old?.recent, version];
    final manifest = _Manifest(
      snapshot: snapshot ? reference : old.snapshot,
      batches: snapshot ? const [] : [...old.batches, reference],
      recent: _suffix(recent, _recentVersions),
      retired: Map.fromEntries(_suffix(retired.entries.toList(), _maxRetired)),
    );
    final manifestBytes = await _encode('head', version, manifest.toJson());
    final path = _objectPath(reference.revision.id);
    await _putImmutable(path, objectBytes);
    await _publish(head, manifest, manifestBytes, path);
    return next;
  }

  Future<RemoteState> _readState(
    _Manifest manifest,
    RemoteState? cached,
  ) async {
    final live = manifest.live;
    var index = -1;
    if (cached != null && cached.exists) {
      index = live.indexWhere((ref) => ref.version == cached.version);
      if (index != -1 &&
          await _stateHash(cached.document, cached.history) !=
              live[index].stateHash) {
        index = -1;
      }
    }
    SyncDoc document;
    List<SyncDoc> history;
    if (index == -1) {
      final payload = await _readObject(manifest.snapshot, 'snapshot');
      document = _asDoc(payload['document']);
      history = _keepHistory(const [], _asDocs(payload['history']));
      await _verifyState(manifest.snapshot, document, history);
      index = 0;
    } else {
      document = cached!.document;
      history = cached.history;
    }
    for (var i = index + 1; i < live.length; i++) {
      final ref = live[i];
      final payload = await _readObject(ref, 'batch');
      if (payload['parent'] != live[i - 1].version) {
        throw const SyncCorruptData();
      }
      try {
        document = applySyncDiff(document, _asDoc(payload['delta']));
      } on FormatException {
        throw const SyncCorruptData();
      }
      history = _keepHistory(history, _asDocs(payload['events']));
      await _verifyState(ref, document, history);
    }
    return RemoteState(
      document: document,
      version: manifest.latest.version,
      exists: true,
      history: history,
    );
  }

  Future<void> _verifyState(
    _Ref ref,
    SyncDoc document,
    List<SyncDoc> history,
  ) async {
    if (await _stateHash(document, history) != ref.stateHash) {
      throw const SyncCorruptData();
    }
  }

  // Apache may emit a weak validator during the file's modification second.
  // Revalidate once across that boundary. Never strip W/ or combine the first
  // body with a later validator: another writer may have changed the resource.
  Future<DAVResource?> _readMutable(String path, int limit) async {
    Future<DAVResource?> read() =>
        _retry(() => _dav.getSyncResource(path, maxBytes: limit));
    final initial = await read();
    if (initial == null || !initial.weakETag) return initial;
    await Future<void>.delayed(const Duration(seconds: 1));
    final fresh = await read();
    if (fresh == null) throw const SyncCorruptData();
    if (fresh.strongETag == null) throw const SyncUnsafeServer();
    return fresh;
  }

  Future<_Head?> _readHead() async {
    final resource = await _readMutable(_headPath, _maxHeadBytes);
    if (resource == null) return null;
    final payload = await _decode(resource.bytes, 'head', _maxHeadBytes);
    return _Head(_Manifest.fromJson(payload), resource.strongETag);
  }

  Future<SyncDoc> _readObject(_Ref ref, String kind) async {
    final data = await _retry(
      () => _dav.getSyncResource(
        _objectPath(ref.revision.id),
        maxBytes: _maxObjectBytes + _zipOverhead,
      ),
    );
    if (data == null) throw const _MissingObject();
    if (_digest(data.bytes) != ref.hash) throw const SyncCorruptData();
    final payload = await _decode(data.bytes, kind, _maxObjectBytes);
    if (payload['version'] != ref.version) throw const SyncCorruptData();
    return payload;
  }

  Future<void> _putImmutable(String path, Uint8List bytes) async {
    final hash = _digest(bytes);
    for (var i = 0; ; i++) {
      final error = await _putAttempt(path, bytes);
      final readback = await _retry(
        () => _dav.getSyncResource(path, maxBytes: bytes.length),
      );
      if (readback != null) {
        if (_digest(readback.bytes) != hash) throw const SyncCorruptData();
        return;
      }
      if (error == null || error.statusCode == 412) {
        throw const SyncUnsafeServer();
      }
      if (i >= 2) throw error;
      await _backoff(i);
    }
  }

  Future<void> _publish(
    _Head? before,
    _Manifest next,
    Uint8List bytes,
    String staged,
  ) async {
    for (var i = 0; ; i++) {
      final error = await _putAttempt(_headPath, bytes, ifMatch: before?.etag);
      // Never repeat or report failure for an ambiguous write without reading
      // the head. A newer writer may already have advanced past our commit.
      final after = await _readHead();
      if (after?.manifest.recent.contains(next.latest.version) ?? false) {
        if (after!.etag == null || after.etag == before?.etag) {
          throw const SyncUnsafeServer();
        }
        if (after.manifest.latest.version == next.latest.version &&
            after.manifest.latest.hash != next.latest.hash) {
          throw const SyncCorruptData();
        }
        return;
      }
      if (after?.manifest.latest.version != before?.manifest.latest.version) {
        if (after != null &&
            (before == null ||
                after.manifest.latest.revision.number >
                    before.manifest.latest.revision.number)) {
          // A definite 412 on the first request plus a newer head means this
          // object cannot have been published or be published in the future.
          if (i == 0 && error?.statusCode == 412) await _tryDelete(staged);
          throw const SyncRace();
        }
        throw const SyncCorruptData();
      }
      if (after?.etag != before?.etag ||
          error == null ||
          error.statusCode == 412) {
        throw const SyncUnsafeServer();
      }
      if (i >= 2) throw error;
      await _backoff(i);
    }
  }

  Future<SyncTransportError?> _putAttempt(
    String path,
    Uint8List bytes, {
    String? ifMatch,
  }) async {
    try {
      await _io(() => _dav.putSyncResource(path, bytes, ifMatch: ifMatch));
      return null;
    } on SyncTransportError catch (error) {
      if (error.statusCode != 412 && !error.retryable) rethrow;
      return error;
    }
  }

  Future<Map<String, int>> _pruneRetired(_Manifest? manifest) async {
    if (manifest == null) return {};
    final remaining = Map<String, int>.of(manifest.retired);
    var budget = 4;
    for (final entry in manifest.retired.entries) {
      if (budget == 0) break;
      if (manifest.latest.revision.number - entry.value < _retirementGrace) {
        continue;
      }
      budget--;
      final id = _Revision.parse(entry.key).id;
      if (await _tryDelete(_objectPath(id))) remaining.remove(entry.key);
    }
    return remaining;
  }

  Future<bool> _tryDelete(String path) async {
    try {
      await _io(() => _dav.deleteSyncResource(path));
      return true;
    } on SyncRemoteException {
      // Cleanup is best effort; future commits retry known retired objects.
      return false;
    }
  }

  Future<void> _ensureWrites() async {
    final probe = _writeProbe ??= _probeWrites();
    try {
      await probe;
    } on SyncRemoteException {
      if (identical(_writeProbe, probe)) _writeProbe = null;
      rethrow;
    }
  }

  Future<void> _probeWrites() async {
    for (final path in ['/${AppIdentity.displayName}', _parent, _root]) {
      await _retry(() => _dav.makeSyncCollection(path));
    }
    final path = '$_root/probe-${_randomId()}.tmp';
    final first = Uint8List.fromList([1]);
    final second = Uint8List.fromList([2]);
    final third = Uint8List.fromList([3]);
    try {
      final created = await _probePut(path, first);
      if (!created) throw const SyncUnsafeServer();
      final original = await _probeRead(path);
      if (original.bytes[0] != 1 ||
          await _probePut(path, second) ||
          await _probePut(path, second, ifMatch: '"missing-${_randomId()}"')) {
        throw const SyncUnsafeServer();
      }
      final unchanged = await _probeRead(path);
      if (unchanged.bytes[0] != 1 ||
          unchanged.strongETag != original.strongETag) {
        throw const SyncUnsafeServer();
      }
      final results = await Future.wait([
        _probePut(path, second, ifMatch: original.strongETag),
        _probePut(path, third, ifMatch: original.strongETag),
      ]);
      final updated = await _probeRead(path);
      if (results[0] == results[1] ||
          updated.bytes[0] != (results[0] ? 2 : 3) ||
          updated.strongETag == original.strongETag ||
          await _probePut(path, first, ifMatch: original.strongETag)) {
        throw const SyncUnsafeServer();
      }
      final finalRead = await _probeRead(path);
      if (finalRead.strongETag != updated.strongETag ||
          finalRead.bytes[0] != updated.bytes[0]) {
        throw const SyncUnsafeServer();
      }
    } on SyncTransportError catch (e) {
      if (const {400, 404, 405, 409, 422, 428, 501}.contains(e.statusCode)) {
        throw const SyncUnsafeServer();
      }
      rethrow;
    } on SyncCorruptData {
      throw const SyncUnsafeServer();
    } finally {
      await _tryDelete(path);
    }
  }

  Future<DAVResource> _probeRead(String path) async {
    final resource = await _readMutable(path, 32);
    if (resource == null ||
        resource.strongETag == null ||
        resource.bytes.length != 1) {
      throw const SyncUnsafeServer();
    }
    return resource;
  }

  Future<bool> _probePut(
    String path,
    Uint8List bytes, {
    String? ifMatch,
  }) async {
    try {
      await _io(() => _dav.putSyncResource(path, bytes, ifMatch: ifMatch));
      return true;
    } on SyncTransportError catch (e) {
      if (e.statusCode == 412) return false;
      rethrow;
    }
  }

  Future<Uint8List> _encode(String kind, String version, SyncDoc payload) {
    final limit = kind == 'head'
        ? _maxHeadBytes - _zipOverhead
        : _maxObjectBytes;
    return _encodeAsync(
      {
        'format': _format,
        'space': _space,
        'kind': kind,
        'version': version,
        ...payload,
      },
      _password,
      limit,
    );
  }

  Future<SyncDoc> _decode(Uint8List bytes, String kind, int limit) async {
    final payload = await _decodeAsync(bytes, _password, limit);
    final format = payload['format'];
    if (format is! int) throw const SyncCorruptData();
    if (format != _format) throw const SyncUnsupportedVersion();
    if (payload['kind'] != kind ||
        payload['space'] != _space ||
        _Revision.tryParse(payload['version']) == null) {
      throw const SyncCorruptData();
    }
    return payload;
  }

  void _requirePassword() {
    if (_password.isEmpty ||
        _password.codeUnits.any((unit) => unit < 0x20 || unit > 0x7e)) {
      throw const SyncPasswordError();
    }
  }
}

const _format = 1;
const _maxBatches = 15;
const _recentVersions = 64;
const _historyCount = 64;
const _historyBytes = 72 * 1024 * 1024;
const _maxObjectBytes = 112 * 1024 * 1024;
const _maxHeadBytes = 256 * 1024;
const _zipOverhead = 64 * 1024;
const _retirementGrace = 3;
const _maxRetired = 512;
const _entryName = 'sync.json';
final _idPattern = RegExp(r'^[0-9a-f]{32}$');
final _hashPattern = RegExp(r'^[0-9a-f]{64}$');

final class _Head {
  const _Head(this.manifest, this.etag);
  final _Manifest manifest;
  final String? etag;
}

final class _MissingObject implements Exception {
  const _MissingObject();
}

final class _Revision {
  const _Revision(this.number, this.id);
  final int number;
  final String id;

  static _Revision? tryParse(Object? value) {
    if (value is! String || value.length < 34 || value.length > 49) return null;
    final sep = value.length - 33;
    if (value[sep] != ':') return null;
    final number = int.tryParse(value.substring(0, sep));
    final id = value.substring(sep + 1);
    if (number == null ||
        number < 1 ||
        value.substring(0, sep) != '$number' ||
        !_idPattern.hasMatch(id)) {
      return null;
    }
    return _Revision(number, id);
  }

  static _Revision parse(Object? value) =>
      tryParse(value) ?? (throw const SyncCorruptData());
}

final class _Ref {
  _Ref(this.version, this.hash, this.stateHash)
    : revision = _Revision.parse(version);

  final String version;
  final String hash;
  final String stateHash;
  final _Revision revision;

  factory _Ref.fromJson(Object? value) {
    if (value is! List<Object?> || value.length != 3) {
      throw const SyncCorruptData();
    }
    final [version, hash, stateHash] = value;
    if (version is! String ||
        hash is! String ||
        hash.length != 64 ||
        !_hashPattern.hasMatch(hash) ||
        stateHash is! String ||
        stateHash.length != 64 ||
        !_hashPattern.hasMatch(stateHash)) {
      throw const SyncCorruptData();
    }
    return _Ref(version, hash, stateHash);
  }

  List<String> toJson() => [version, hash, stateHash];
}

final class _Manifest {
  const _Manifest({
    required this.snapshot,
    required this.batches,
    required this.recent,
    required this.retired,
  });
  final _Ref snapshot;
  final List<_Ref> batches;
  final List<String> recent;
  final Map<String, int> retired;

  _Ref get latest => batches.lastOrNull ?? snapshot;
  List<_Ref> get live => [snapshot, ...batches];

  factory _Manifest.fromJson(SyncDoc json) {
    final snapshot = _Ref.fromJson(json['snapshot']);
    final rawBatches = json['batches'];
    final rawRecent = json['recent'];
    final rawRetired = _asDoc(json['retired']);
    if (rawBatches is! List<Object?> ||
        rawBatches.length > _maxBatches ||
        rawRecent is! List<Object?> ||
        rawRecent.length > _recentVersions ||
        rawRecent.length <= rawBatches.length ||
        rawRetired.length > _maxRetired) {
      throw const SyncCorruptData();
    }
    final batches = rawBatches.map(_Ref.fromJson).toList();
    final latest = batches.lastOrNull ?? snapshot;
    if (latest.version != json['version'] || rawRecent.last != latest.version) {
      throw const SyncCorruptData();
    }
    final recent = <String>[];
    final recentIds = <String>{};
    for (var i = 0; i < rawRecent.length; i++) {
      final v = rawRecent[i];
      final revision = _Revision.parse(v);
      if (revision.number !=
              latest.revision.number - rawRecent.length + 1 + i ||
          !recentIds.add(revision.id)) {
        throw const SyncCorruptData();
      }
      recent.add(v as String);
    }
    final live = [snapshot, ...batches];
    final offset = recent.length - live.length;
    final liveIds = <String>{};
    for (var i = 0; i < live.length; i++) {
      if (recent[offset + i] != live[i].version) throw const SyncCorruptData();
      liveIds.add(live[i].revision.id);
    }
    final retired = <String, int>{};
    for (final item in rawRetired.entries) {
      final revision = _Revision.parse(item.key);
      final at = item.value;
      if (at is! int ||
          at <= revision.number ||
          at > snapshot.revision.number ||
          !liveIds.add(revision.id)) {
        throw const SyncCorruptData();
      }
      retired[item.key] = at;
    }
    return _Manifest(
      snapshot: snapshot,
      batches: batches,
      recent: recent,
      retired: retired,
    );
  }

  SyncDoc toJson() => {
    'snapshot': snapshot.toJson(),
    'batches': batches.map((ref) => ref.toJson()).toList(),
    'recent': recent,
    'retired': retired,
  };
}

String _digest(List<int> bytes) => crypto.sha256.convert(bytes).toString();

String _randomId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

List<T> _suffix<T>(List<T> list, int limit) =>
    list.length <= limit ? list : list.sublist(list.length - limit);

SyncDoc _asDoc(Object? value) {
  if (value is! Map<String, dynamic>) throw const SyncCorruptData();
  return value;
}

List<SyncDoc> _asDocs(Object? value) {
  if (value is! List<Object?>) throw const SyncCorruptData();
  return value.map(_asDoc).toList();
}

Object? _normalized(Object? value, [int depth = 0]) {
  if (depth > 128) throw const SyncCorruptData();
  return switch (value) {
    null || bool() || String() || int() => value,
    double() when value.isFinite => value,
    Map<String, Object?>() => {
      for (final key in value.keys.toList()..sort())
        key: _normalized(value[key], depth + 1),
    },
    List<Object?>() =>
      value.map((item) => _normalized(item, depth + 1)).toList(),
    _ => throw const SyncCorruptData(),
  };
}

Future<String> _stateHash(SyncDoc document, List<SyncDoc> history) =>
    Isolate.run(
      () => _digest(utf8.encode(jsonEncode(_normalized([document, history])))),
    );

List<SyncDoc> _keepHistory(
  List<SyncDoc> previous,
  List<SyncDoc> events, {
  bool writing = false,
}) {
  final next = <SyncDoc>[];
  var bytes = 0;
  if (writing) {
    for (final event in events) {
      if (utf8.encode(jsonEncode(event)).length > _historyBytes) {
        throw const SyncPayloadTooLarge();
      }
    }
  }
  for (final event in events.reversed.followedBy(previous.reversed)) {
    if (next.length >= _historyCount) break;
    bytes += utf8.encode(jsonEncode(event)).length;
    if (bytes > _historyBytes) break;
    next.add(event);
  }
  if (!writing && next.length < events.length) {
    throw const SyncCorruptData();
  }
  return next.reversed.toList();
}

Future<Uint8List> _encodeAsync(SyncDoc payload, String password, int limit) =>
    Isolate.run(() {
      final json = utf8.encode(jsonEncode(payload));
      if (json.length > limit) throw const SyncPayloadTooLarge();
      final bytes = ZipEncoder(password: password)
          .encodeBytes(Archive()..addFile(ArchiveFile.bytes(_entryName, json)));
      if (bytes.length > json.length + _zipOverhead) {
        throw const SyncPayloadTooLarge();
      }
      return bytes;
    });

Future<SyncDoc> _decodeAsync(Uint8List bytes, String password, int limit) =>
    Isolate.run(() {
      try {
        // Validate the single-entry AES ZIP envelope and the declared output
        // size before asking the archive library to authenticate and inflate.
        final directory = ZipDirectory()
          ..read(InputMemoryStream(bytes), password: password, verify: true);
        if (directory.filePosition < 0 || directory.fileHeaders.length != 1) {
          throw const SyncCorruptData();
        }
        final header = directory.fileHeaders.single;
        if (header.filename != _entryName ||
            header.generalPurposeBitFlag & 1 == 0 ||
            header.compressionMethod != ZipFile.zipCompressionAexEncryption ||
            header.uncompressedSize <= 0 ||
            header.uncompressedSize > limit) {
          throw const SyncCorruptData();
        }
        final file = header.file;
        if (file == null ||
            file.flags & 1 == 0 ||
            !_isAes256(file.extraField)) {
          throw const SyncCorruptData();
        }
        file.verify = true;
        file.throwOnError = true;
        final content = file.getStream().toUint8List();
        return _asDoc(jsonDecode(utf8.decode(content)));
      } on ArchivePasswordException {
        throw const SyncPasswordError();
      } on ArchiveException {
        throw const SyncCorruptData();
      } on FormatException {
        throw const SyncCorruptData();
      } on RangeError {
        throw const SyncCorruptData();
      }
    });

// WinZip AES extra field 0x9901 (ZIP APPNOTE). Reject plaintext and ZipCrypto;
// all cipher/KDF/MAC operations are performed by the archive library.
bool _isAes256(Uint8List? extras) {
  if (extras == null) return false;
  final bytes = ByteData.sublistView(extras);
  var offset = 0;
  var found = false;
  while (offset + 4 <= extras.length) {
    final type = bytes.getUint16(offset, Endian.little);
    final size = bytes.getUint16(offset + 2, Endian.little);
    offset += 4;
    if (offset + size > extras.length) return false;
    if (type == 0x9901) {
      if (found ||
          size != 7 ||
          extras[offset + 2] != 0x41 ||
          extras[offset + 3] != 0x45 ||
          extras[offset + 4] != 3) {
        return false;
      }
      final version = bytes.getUint16(offset, Endian.little);
      final method = bytes.getUint16(offset + 5, Endian.little);
      if ((version != 1 && version != 2) || (method != 0 && method != 8)) {
        return false;
      }
      found = true;
    }
    offset += size;
  }
  return found && offset == extras.length;
}

Future<T> _io<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on DAVException catch (e) {
    final status = e.statusCode;
    if (status != null && status >= 300 && status < 400) {
      throw const SyncUnsafeServer();
    }
    if (status == 206) throw const SyncCorruptData();
    throw SyncTransportError(
      statusCode: status,
      retryable:
          status == null ||
          status == 408 ||
          status == 429 ||
          (status >= 500 && status != 501 && status != 507),
    );
  } on DioException catch (e) {
    final retryable = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.unknown =>
        e.error is SocketException ||
            e.error is HttpException ||
            e.error is TimeoutException,
      _ => false,
    };
    throw SyncTransportError(retryable: retryable);
  } on FormatException {
    throw const SyncCorruptData();
  } on IOException {
    throw const SyncTransportError(retryable: true);
  } on TimeoutException {
    throw const SyncTransportError(retryable: true);
  }
}

Future<T> _retry<T>(Future<T> Function() operation) async {
  for (var attempt = 0; ; attempt++) {
    try {
      return await _io(operation);
    } on SyncTransportError catch (e) {
      if (!e.retryable || attempt >= 2) rethrow;
      await _backoff(attempt);
    }
  }
}

Future<void> _backoff(int attempt) =>
    Future<void>.delayed(Duration(milliseconds: 150 << attempt));
