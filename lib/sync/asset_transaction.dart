part of 'document.dart';

/// Checked access to the exact same filenames as AppPath. Only synced profile
/// and script resources may be targets; download caches and settings are never
/// swept. A symlink below the trusted application data directory is rejected.
class SyncAssetStore {
  SyncAssetStore(this.root);

  final String root;

  static String profile(String id) => _asset('profiles', id, 'yaml');
  static String script(String id) => _asset('scripts', id, 'js');

  static String _asset(String directory, String id, String ext) {
    if (!isSyncFileId(id)) _bad('resource ID');
    return '$directory/$id.$ext';
  }

  static final _file = RegExp(
    r'^(profiles|scripts)/([A-Za-z0-9_-]+)\.(yaml|js)$',
  );

  File _target(String asset) {
    final match = _file.firstMatch(asset);
    if (match == null ||
        !isSyncFileId(match.group(2)!) ||
        (match.group(1) == 'profiles') != (match.group(3) == 'yaml')) {
      _bad('resource path');
    }
    final directory = _directory(p.join(root, match.group(1)!));
    return _fileAt(
      p.join(directory.path, '${match.group(2)}.${match.group(3)}'),
    );
  }

  bool exists(String asset) => _target(asset).existsSync();

  String readRequired(String asset) =>
      read(asset) ??
      (throw const FormatException('Local sync resource is missing'));

  String? read(String asset) {
    final file = _target(asset);
    if (!file.existsSync()) return null;
    final max = asset.startsWith('profiles/')
        ? syncProfileBytes
        : syncScriptBytes;
    final stream = file.openSync();
    try {
      if (stream.lengthSync() > max) _bad('resource size');
      final bytes = stream.readSync(max + 1);
      if (bytes.length > max) _bad('resource size');
      try {
        return utf8.decode(bytes);
      } on FormatException {
        _bad('resource encoding');
      }
    } finally {
      stream.closeSync();
    }
  }

  /// Reconcile profile files here, not in the shared document: an HTTP(S)
  /// subscription may have local edits indistinguishable from a download.
  /// Moving an unambiguous match keeps its original bytes and timestamp.
  void _planProfiles(
    _Json before,
    _Json document,
    Map<String, String?> changes,
    Map<String, String> moves,
    Set<String> preserve,
  ) {
    final old = _byId(before['profiles']);
    final next = _byId(document['profiles']);
    final aliases = _profileAliases(old.values, next.values);
    final oldNames = old.keys.map((id) => id.toLowerCase()).toSet();
    for (final id in next.keys) {
      if (old.containsKey(id)) continue;
      if (oldNames.contains(id.toLowerCase()) || exists(profile(id))) {
        throw const FileSystemException(
          'Sync would replace an unrelated profile',
        );
      }
    }
    for (final entry in old.entries) {
      final asset = profile(entry.key);
      if (!exists(asset)) continue;
      if (aliases[entry.key] case final newId?) {
        moves[asset] = profile(newId);
        continue;
      }
      final incoming = next[entry.key];
      final source = _source(entry.value);
      if (source != null) {
        if (incoming != null && source == _source(incoming)) continue;
        preserve.add(asset);
      } else if (incoming != null &&
          (incoming['file'] != null ||
              (incoming['bundle'] != null && entry.value['bundle'] != null))) {
        continue;
      }
      changes[asset] = null;
    }
    for (final entry in next.entries) {
      if (entry.value['file'] case final String body) {
        final asset = profile(entry.key);
        if (preserve.contains(asset) || read(asset) != body) {
          changes[asset] = body;
        }
      }
    }
  }

  // POSIX file locks protect against other processes, not calls in this isolate.
  static final _active = <String>{};
  RandomAccessFile _lock() {
    if (!_active.add(root)) throw StateError('Sync transaction already active');
    RandomAccessFile? lock;
    try {
      lock = _fileAt(p.join(root, '.sync-assets.lock'))
          .openSync(mode: FileMode.append);
      lock.lockSync();
      return lock;
    } catch (_) {
      _active.remove(root);
      lock?.closeSync();
      rethrow;
    }
  }

  /// Called before reading config.json on a normal and a service cold start.
  /// Never reapply a rollback to a committed transaction awaiting cleanup.
  void recover() {
    final transaction = _AssetTransaction(this);
    if (!transaction.stage.existsSync()) return;
    final lock = _lock();
    try {
      transaction.recover();
    } finally {
      _active.remove(root);
      lock.closeSync();
    }
  }

  Future<void> replace(
    Map<String, String?> changes, {
    Map<String, dynamic>? before,
    Map<String, dynamic>? document,
    required Future<void> Function() commit,
    required Future<void> Function() restore,
    void Function(Object)? onCleanupError,
  }) async {
    final files = {...changes};
    final moves = <String, String>{};
    final preserve = <String>{};
    if (before != null && document != null) {
      _planProfiles(before, document, files, moves, preserve);
    }
    final transaction = _AssetTransaction(this);
    if (files.isEmpty && moves.isEmpty && !transaction.stage.existsSync()) {
      try {
        await commit();
      } catch (_) {
        await restore();
        rethrow;
      }
      return;
    }
    Directory(root).createSync(recursive: true);
    final lock = _lock();
    try {
      // Recovery of pending work changes the in-memory snapshot as well as
      // files. Only startup may do that, never a second sync in this process.
      if (transaction.pending.existsSync()) {
        throw StateError('Sync transaction needs startup recovery');
      }
      transaction.recover();
      var triedCommit = false;
      try {
        transaction.prepare(files, moves, preserve, before);
        transaction.install();
        triedCommit = true;
        await commit();
        transaction.pending.renameSync(transaction.committed.path);
      } catch (_) {
        try {
          if (transaction.pending.existsSync()) {
            transaction.rollback();
          }
        } finally {
          if (triedCommit) await restore();
        }
        if (transaction.stage.existsSync()) transaction.cleanup();
        rethrow;
      }
      try {
        transaction.finish();
      } on Object catch (error) {
        // Persistence succeeded. Retry cleanup, not the swap, at next startup.
        if (onCleanupError == null) rethrow;
        onCleanupError(error);
      }
    } finally {
      _active.remove(root);
      lock.closeSync();
    }
  }
}

Directory _directory(String path) {
  final kind = FileSystemEntity.typeSync(path, followLinks: false);
  if (kind != FileSystemEntityType.notFound &&
      kind != FileSystemEntityType.directory) {
    _bad('unsafe resource directory');
  }
  return Directory(path);
}

File _fileAt(String path) {
  final kind = FileSystemEntity.typeSync(path, followLinks: false);
  if (kind != FileSystemEntityType.notFound &&
      kind != FileSystemEntityType.file) {
    _bad('unsafe resource file');
  }
  return File(path);
}

// A single local transaction, outside both the shared document and the ZIP.
// pending.json is published only after all inputs have been flushed. Renaming
// that journal after saveConfig is the commit point. A crash earlier restores
// *both* sides, including when saveConfig had just replaced config.json.
class _AssetTransaction {
  _AssetTransaction(this.store);
  final SyncAssetStore store;
  Directory get stage => _directory(p.join(store.root, '.sync-assets'));
  File _staged(String name) => _fileAt(p.join(stage.path, name));
  File get pending => _staged('pending.json');
  File get committed => _staged('committed.json');
  File get _config => _fileAt(p.join(store.root, 'config.json'));
  File get _original => _staged('config.old');
  Directory get _copies => _directory(p.join(store.root, 'sync-recovery'));

  static final _copyName = RegExp(r'^\d{16,20}-[A-Za-z0-9_-]{1,128}\.yaml$');
  static final _scratchName = RegExp(
    r'^(?:\d+\.(?:new|old)|config\.old|pending\.tmp)$',
  );
  final _files = <_AssetChange>[];
  String? _configHash;

  void prepare(
    Map<String, String?> changes,
    Map<String, String> moves,
    Set<String> preserve,
    _Json? before,
  ) {
    stage.createSync();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final rows = <_Json>[];
    for (final entry in changes.entries) {
      final asset = entry.key;
      final body = entry.value;
      String? hash;
      if (body != null) {
        _checkText(
          body,
          asset.startsWith('profiles/') ? syncProfileBytes : syncScriptBytes,
          'resource',
        );
        final bytes = utf8.encode(body);
        _staged('${rows.length}.new').writeAsBytesSync(bytes, flush: true);
        hash = sha256.convert(bytes).toString();
      }
      rows.add({
        'asset': asset,
        'existed': store.exists(asset),
        'hash': ?hash,
        if (preserve.contains(asset)) 'retain': stamp + rows.length,
      });
    }
    for (final entry in moves.entries) {
      rows.add({'asset': entry.key, 'existed': true, 'move': entry.value});
    }
    if (before != null) {
      final bytes = utf8.encode(jsonEncode(before));
      _original.writeAsBytesSync(bytes, flush: true);
      _configHash = sha256.convert(bytes).toString();
    }
    final data = {'version': 1, 'files': rows, 'config': ?_configHash};
    _preflight(data, preparing: true);
    _staged('pending.tmp').writeAsStringSync(jsonEncode(data), flush: true);
    _staged('pending.tmp').renameSync(pending.path);
  }

  // The journal contains only portable identifiers, never filesystem paths
  // to follow blindly. Check every target, backup and link before any rename.
  void _preflight(Object? data, {bool preparing = false}) {
    if (data is! _Json || data['version'] != 1) _bad('resource journal');
    final rows = data['files'];
    if (rows is! List || rows.length > 40001) _bad('resource journal entries');
    final paths = <String>{};
    File checked(String asset) {
      if (!paths.add(asset.toLowerCase())) _bad('duplicate resource path');
      return store._target(asset);
    }

    final config = data['config'];
    if (config != null) {
      if (config is! String) _bad('resource journal config');
      _configHash = config;
      if (_original.existsSync()) {
        if (sha256.convert(_original.readAsBytesSync()).toString() != config) {
          _bad('resource journal config mismatch');
        }
      }
      final current = _config;
      if (!_original.existsSync() &&
          (!current.existsSync() ||
              sha256.convert(current.readAsBytesSync()).toString() != config)) {
        _bad('missing config backup');
      }
    }
    for (final row in rows) {
      if (row is! Map) _bad('resource journal entry');
      final asset = row['asset'], existed = row['existed'];
      final move = row['move'], hash = row['hash'], retain = row['retain'];
      if (asset is! String ||
          existed is! bool ||
          (hash != null && hash is! String) ||
          (move != null &&
              (move is! String ||
                  !move.startsWith('profiles/') ||
                  !asset.startsWith('profiles/') ||
                  hash != null ||
                  !existed)) ||
          (retain != null &&
              (retain is! int ||
                  move != null ||
                  !existed ||
                  !asset.startsWith('profiles/')))) {
        _bad('resource journal fields');
      }
      final file = checked(asset);
      final destination = move is String ? checked(move) : null;
      if (preparing &&
          (file.existsSync() != existed || destination?.existsSync() == true)) {
        throw const FileSystemException('Resource changed during sync');
      }
      File? copy;
      if (retain != null) {
        final name = '$retain-${p.basename(file.path)}';
        if (!_copyName.hasMatch(name)) _bad('resource recovery name');
        copy = _fileAt(p.join(_copies.path, name));
        if (preparing && copy.existsSync()) _bad('duplicate recovery copy');
      }
      final index = _files.length;
      _files.add(
        _AssetChange(
          file,
          existed,
          hash as String?,
          destination,
          copy,
          _staged('$index.new'),
          _staged('$index.old'),
        ),
      );
    }
  }

  void install() {
    for (final row in _files) {
      if (row.destination case final destination?) {
        row.target.renameSync(destination.path);
      } else {
        if (row.existed) row.target.renameSync(row.backup.path);
        if (row.hash != null) {
          row.target.parent.createSync();
          row.staged.renameSync(row.target.path);
        }
      }
    }
  }

  void recover() {
    if (!stage.existsSync()) return;
    final saved = committed.existsSync();
    if (saved && pending.existsSync()) _bad('ambiguous resource journal');
    if (saved || pending.existsSync()) {
      final journal = saved ? committed : pending;
      if (journal.lengthSync() > syncDocumentBytes) {
        _bad('resource journal size');
      }
      if (saved) {
        _preflight(jsonDecode(journal.readAsStringSync()));
        finish();
      } else {
        rollback();
        cleanup();
      }
    } else {
      cleanup(); // Interrupted staging or cleanup; no live targets to change.
    }
    _files.clear();
    _configHash = null;
  }

  void rollback() {
    // Re-check paths after asynchronous preference saves.
    _files.clear();
    _preflight(jsonDecode(pending.readAsStringSync()));
    for (final row in _files.reversed) {
      if (row.destination case final destination?) {
        if (row.target.existsSync() && destination.existsSync()) {
          throw const FileSystemException('Subscription changed during sync');
        }
        if (!row.target.existsSync()) {
          destination.renameSync(row.target.path);
        }
        continue;
      }
      // No backup means an existing file was never touched, or has already
      // been restored. The same check makes interruption of rollback safe.
      if (row.existed && !row.backup.existsSync()) {
        if (!row.target.existsSync()) {
          throw const FileSystemException('Missing sync backup');
        }
        continue;
      }
      if (row.target.existsSync()) {
        if (row.hash == null ||
            row.staged.existsSync() ||
            row.target.lengthSync() > syncProfileBytes ||
            sha256.convert(row.target.readAsBytesSync()).toString() !=
                row.hash) {
          throw const FileSystemException('Resource changed during sync');
        }
        row.target.renameSync(row.staged.path);
      }
      if (row.existed) row.backup.renameSync(row.target.path);
    }
    if (_configHash != null && _original.existsSync()) {
      _original.renameSync(_config.path);
    }
  }

  void finish() {
    // Only incoming changes can displace a URL body here. Manual deletions
    // already removed the local profile and must not create a recovery copy.
    if (_files.any((row) => row.copy != null)) {
      _copies.createSync();
      for (final row in _files) {
        final copy = row.copy;
        if (copy == null || !row.backup.existsSync()) continue;
        if (copy.existsSync()) _bad('duplicate recovery copy');
        row.backup.renameSync(copy.path);
      }
      final copies =
          _copies
              .listSync(followLinks: false)
              .whereType<File>()
              .where((file) => _copyName.hasMatch(p.basename(file.path)))
              .toList()
            ..sort((a, b) => b.path.compareTo(a.path));
      for (final file in copies.skip(5)) {
        file.deleteSync();
      }
    }
    cleanup();
  }

  void cleanup() {
    // Retire the marker first, before deleting even one backup. A failed
    // cleanup can never turn a committed exchange back into a rollback.
    if (pending.existsSync()) pending.deleteSync();
    if (committed.existsSync()) committed.deleteSync();
    for (final entry in stage.listSync(followLinks: false)) {
      if (entry is! File || !_scratchName.hasMatch(p.basename(entry.path))) {
        _bad('unexpected transaction file');
      }
      entry.deleteSync();
    }
    stage.deleteSync();
  }
}

class _AssetChange {
  const _AssetChange(
    this.target,
    this.existed,
    this.hash,
    this.destination,
    this.copy,
    this.staged,
    this.backup,
  );
  final File target, staged, backup;
  final bool existed;
  final String? hash;
  final File? destination, copy;
}
