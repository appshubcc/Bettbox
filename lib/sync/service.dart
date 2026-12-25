import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'merge.dart';
import 'remote.dart';

/// Each instance is bound to a single account, collection and installation.
/// No credentials, URLs or raw errors are exported as diagnostic messages.
typedef CaptureDocument = Future<SyncDoc> Function(SyncDoc baseline);
typedef DocumentAction = Future<void> Function(SyncDoc document);

enum SyncIssue { stale, absent, invalid, pending, stopped, busy }

class SyncFailure implements Exception {
  const SyncFailure(this.reason);
  final SyncIssue reason;
}

String _identifier() {
  final random = Random.secure();
  return base64Url.encode(List.generate(18, (_) => random.nextInt(256)));
}

class SyncPlan {
  SyncPlan._(
    this._generation,
    this._remote,
    this._local,
    this._aligned,
    this._base,
    this._target,
    this.merge,
    this.first,
    this.review,
    this.rollbackId,
  );

  final int _generation;
  final RemoteState _remote;
  final SyncDoc _local, _aligned, _base, _target;
  final SyncMerge merge;
  final bool first, review;
  final String? rollbackId;
  bool get hasRemote => _remote.exists;
  SyncDoc get updates => syncDiff(_local, merge.value);
  SyncDoc get remoteUpdates => syncDiff(_local, _remote.document);
  SyncDoc get uploads => syncDiff(_remote.document, merge.value);
  ({SyncDoc updates, SyncDoc uploads}) changesFor(Map<String, bool> choices) {
    final value = choices.isEmpty
        ? merge.value
        : mergeSync(_base, _aligned, _target, choices: choices).value;
    return (
      updates: syncDiff(_local, value),
      uploads: syncDiff(_remote.document, value),
    );
  }

  List<SyncConflict> get conflicts => merge.conflicts;
  List<SyncDoc> get history => _remote.history;
  bool get needsConfirmation =>
      first || review || conflicts.isNotEmpty || rollbackId != null;
}

/// A single replaceable JSON journal. The journal lives outside backups and is
/// never transmitted as-is. A durable intent bridges remote CAS and local apply.
class SyncJournal {
  SyncJournal(this.file);
  final File file;

  Future<SyncDoc?> read() async {
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString());
    if (json is! SyncDoc || json['schema'] != 1 || json['device'] is! String) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    return json;
  }

  Future<void> write(SyncDoc value) async {
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.${_identifier()}.tmp');
    try {
      await temp.writeAsString(jsonEncode(value), flush: true);
      await temp.rename(file.path);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }
}

/// The transport stores a bounded commit history. Local edits are captured even
/// while offline. Only *accepted* transitions have inverses in shared history:
/// replaying raw offline edits there would undo unrelated concurrent changes.
class SyncService {
  SyncService({
    required this.remote,
    required this.journal,
    required this.capture,
    this.align,
    required this.validate,
    required this.apply,
    required this.needsReview,
    required this.platform,
    required this.label,
    required this.isCurrent,
  });

  final SyncRemote remote;
  final SyncJournal journal;
  final CaptureDocument capture;
  final DocumentAction validate;
  final Future<void> Function(SyncDoc, SyncDoc) apply;
  final SyncDoc Function(SyncDoc, SyncDoc)? align;
  final bool Function(SyncDoc, SyncDoc) needsReview;
  final String platform, label;
  final bool Function() isCurrent;
  int _generation = 0;
  Future<void> _tail = Future.value();
  SyncDoc? _journal;
  bool applying = false;

  void _check() {
    if (!isCurrent()) throw const SyncFailure(SyncIssue.stopped);
  }

  Future<T> _serial<T>(Future<T> Function() run) {
    final result = _tail.then((_) async {
      _check();
      return run();
    });
    _tail = result.then<void>(
      (_) {},
      onError: (Object _) {
        // The caller receives the original failure; do not poison the queue.
      },
    );
    return result;
  }

  Future<SyncDoc> _read() async => _journal ??=
      await journal.read() ??
      {'schema': 1, 'device': _identifier(), 'pending': <SyncDoc>[]};

  Future<void> _save(SyncDoc state) async {
    await journal.write(state);
    _journal = state;
  }

  RemoteState? _cached(SyncDoc state) => state['cached'] == null
      ? null
      : RemoteState.fromJson(state['cached'] as SyncDoc);

  SyncDoc _metadata(SyncDoc state) => {
    'id': _identifier(),
    'device': state['device'],
    'name': label,
    'platform': platform,
    'at': DateTime.now().toUtc().toIso8601String(),
  };

  Future<SyncDoc> _observe() async {
    final state = await _read();
    final cached = _cached(state);
    final base = cached?.document ?? <String, dynamic>{};
    final local = await capture(base);
    _check();
    if (cached == null || state['intent'] != null) return local;
    final before = state['observed'] as SyncDoc? ?? base;
    final delta = syncDiff(before, local);
    if (delta.isNotEmpty) {
      final pending = List<SyncDoc>.from(state['pending'] as List);
      pending.add({..._metadata(state), 'delta': delta});
      await _save({...state, 'observed': local, 'pending': pending});
    }
    return local;
  }

  Future<void> record() => _serial(() async {
    await _observe();
  });

  Future<SyncPlan> plan({String? rollbackId}) =>
      _serial(() => _plan(rollbackId));

  Future<SyncPlan> _plan(String? rollbackId) async {
    final generation = ++_generation;
    final state = await _read();
    final cached = _cached(state);
    final shared = await remote.pull(cached: cached);
    _check();
    // Disappearance of the collection is never an instruction to erase data.
    if (cached != null && !shared.exists) {
      throw const SyncFailure(SyncIssue.absent);
    }
    if (state['intent'] != null) await _recover(state, shared);
    final latest = await _read();
    final anchor = _cached(latest);
    final base = anchor?.document ?? <String, dynamic>{};
    final local = await _observe();
    var target = shared.document;
    if (rollbackId != null) {
      if (anchor == null ||
          syncDiff(base, local).isNotEmpty ||
          anchor.version != shared.version) {
        throw const SyncFailure(SyncIssue.pending);
      }
      var found = false;
      for (final e in shared.history.reversed) {
        target = applySyncDiff(target, e['inverse'] as SyncDoc);
        if (e['id'] == rollbackId) {
          found = true;
          break;
        }
      }
      if (!found || target.isEmpty) throw const SyncFailure(SyncIssue.invalid);
    }
    final aligned = anchor == null && shared.exists
        ? align?.call(local, target) ?? local
        : local;
    final merged = mergeSync(base, aligned, target);
    return SyncPlan._(
      generation,
      shared,
      local,
      aligned,
      base,
      target,
      merged,
      anchor == null,
      needsReview(local, merged.value) ||
          ((anchor == null || merged.conflicts.isNotEmpty) &&
              needsReview(local, target)),
      rollbackId,
    );
  }

  Future<void> _finish(RemoteState shared) async {
    final state = await _read();
    await _save({
      'schema': 1,
      'device': state['device'],
      'cached': shared.toJson(),
      'pending': <SyncDoc>[],
    });
  }

  Future<void> _recover(SyncDoc state, RemoteState shared) async {
    final intent = state['intent'] as SyncDoc;
    final accepted = intent['accepted'] as SyncDoc?;
    // A lost PUT acknowledgement must not cause duplicate history entries.
    final next = intent['next'] as SyncDoc;
    final current = await capture(next);
    _check();
    if (accepted != null && syncDiff(next, current).isEmpty) {
      await _finish(RemoteState.fromJson(accepted));
      return;
    }
    if (syncDiff(next, shared.document).isEmpty) {
      if (syncDiff(next, current).isEmpty ||
          (intent['localOnly'] == true &&
              shared.history.any((event) => event['id'] == intent['event']))) {
        await _finish(shared);
        return;
      }
    }
    // Rebase from the old, last *applied* version, never from an unconfirmed
    // response. In particular, changes during network I/O must survive.
    final restored = {...state}..remove('intent');
    await _save(restored);
  }

  Future<void> accept(
    SyncPlan plan, {
    Map<String, bool> choices = const {},
    bool useRemote = false,
  }) => _serial(() => _accept(plan, choices, useRemote));

  Future<void> _accept(
    SyncPlan p,
    Map<String, bool> choices,
    bool useRemote,
  ) async {
    if (p._generation != _generation) throw const SyncFailure(SyncIssue.stale);
    if (useRemote && (!p.first || !p.hasRemote)) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    if (!useRemote && p.conflicts.any((c) => !choices.containsKey(c.path))) {
      throw const SyncFailure(SyncIssue.pending);
    }
    final resolved = mergeSync(
      p._base,
      p._aligned,
      p._target,
      choices: choices,
    );
    if (!useRemote && resolved.conflicts.isNotEmpty) {
      throw const SyncFailure(SyncIssue.pending);
    }
    final next = useRemote ? p._remote.document : resolved.value;
    if (next.isEmpty) throw const SyncFailure(SyncIssue.invalid);
    await validate(next);
    await _unchanged(p);
    final state = await _read();
    final old = p._remote.document;
    final delta = syncDiff(old, next);
    final change = {
      ..._metadata(state),
      'delta': delta,
      'inverse': syncDiff(next, old),
      if (!p.hasRemote) 'bootstrap': true,
      if (p.rollbackId != null) 'rollback': p.rollbackId,
      if (p.conflicts.isNotEmpty) 'choices': choices,
      if (p.conflicts.isNotEmpty) 'alternative': syncDiff(next, p._local),
    };
    final events = useRemote ? <SyncDoc>[] : _events(state, p, change);
    final needsWrite =
        !p.hasRemote ||
        delta.isNotEmpty ||
        (!useRemote &&
            (choices.isNotEmpty ||
                events.length > 1 ||
                p.rollbackId != null ||
                change.containsKey('edits')));
    final localOnly = syncDiff(p._local, next).isEmpty;
    final intent = {
      'next': next,
      'localOnly': localOnly,
      if (needsWrite) 'event': events.last['id'],
    };
    if (needsWrite || !localOnly) {
      await _save({...state, 'intent': intent});
    }
    _check();
    final accepted = needsWrite
        ? await remote.commit(p._remote, next, events)
        : localOnly && !p.first
        ? p._remote
        : await remote.pull(cached: p._remote);
    if (!needsWrite && p._remote.version != accepted.version) {
      throw const SyncFailure(SyncIssue.stale);
    }
    if (syncDiff(next, accepted.document).isNotEmpty) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    await _unchanged(p);
    if (!localOnly) {
      await _save({
        ...state,
        'intent': {...intent, 'accepted': accepted.toJson()},
      });
      await _unchanged(p);
      applying = true;
      try {
        await apply(next, p._local);
      } finally {
        applying = false;
      }
    }
    ++_generation;
    if (_cached(state)?.version != accepted.version ||
        state['observed'] != null ||
        (await _read())['intent'] != null) {
      await _finish(accepted);
    }
  }

  List<SyncDoc> _events(SyncDoc state, SyncPlan plan, SyncDoc change) {
    final pending = List<SyncDoc>.from(state['pending'] as List);
    if (pending.isEmpty) return [change];
    List<SyncDoc> grouped() {
      change['edits'] = pending;
      return [change];
    }

    if (plan.rollbackId != null || plan.conflicts.isNotEmpty) return grouped();
    // Replay the local branch one edit at a time against the shared head.
    // Its before values can differ after a concurrent insert or reorder.
    var branch = plan._base;
    var cursor = plan._remote.document;
    final events = <SyncDoc>[];
    for (final event in pending) {
      final edited = applySyncDiff(branch, event['delta'] as SyncDoc);
      final result = mergeSync(branch, edited, cursor);
      if (result.conflicts.isNotEmpty) return grouped();
      events.add({
        ...event,
        'delta': syncDiff(cursor, result.value),
        'inverse': syncDiff(result.value, cursor),
      });
      cursor = result.value;
      branch = edited;
    }
    if (syncDiff(cursor, plan.merge.value).isNotEmpty) return grouped();
    return events;
  }

  Future<void> _unchanged(SyncPlan p) async {
    _check();
    final current = await capture(p._base);
    _check();
    if (syncDiff(p._local, current).isNotEmpty) {
      throw const SyncFailure(SyncIssue.stale);
    }
  }

  /// Automatic mode never answers a conflict or executes new script content.
  Future<SyncPlan?> synchronize() => _serial(() async {
    for (var attempt = 0; ; attempt++) {
      try {
        final preview = await _plan(null);
        if (preview.needsConfirmation) return preview;
        await _accept(preview, const {}, false);
        return null;
      } on SyncRace {
        if (attempt >= 2) rethrow;
      }
    }
  });
}
