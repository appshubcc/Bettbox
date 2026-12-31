import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'device_info.dart';
import 'merge.dart';
import 'remote.dart';
import 'scope.dart';
import 'undo.dart';

typedef CaptureDocument = Future<SyncDoc> Function(SyncDoc baseline);
typedef DocumentAction = Future<void> Function(SyncDoc document);

enum SyncIssue { stale, absent, invalid, pending, stopped, busy, disabled }

class SyncFailure implements Exception {
  const SyncFailure(this.reason);
  final SyncIssue reason;
}

String _identifier() {
  final random = Random.secure();
  return base64Url.encode(List.generate(18, (_) => random.nextInt(256)));
}

SyncDoc _combine(
  SyncDoc current,
  SyncDoc incoming,
  Set<SyncCategory> categories, {
  bool local = false,
  bool alignProfiles = false,
}) {
  try {
    return overlayScope(
      current,
      incoming,
      categories,
      local: local,
      alignProfiles: alignProfiles,
    );
  } on SyncScopeDependency {
    throw const SyncFailure(SyncIssue.disabled);
  }
}

class SyncPlan {
  SyncPlan._({
    required this._generation,
    required this._edit,
    required this._remote,
    required this._local,
    required this._aligned,
    required this._base,
    required this._target,
    required this._categories,
    required this._alignProfiles,
    required this.merge,
    required this.first,
    required this.review,
    required this.scopeReview,
    this.rollbackId,
    this.undoId,
    this.undoPath,
  });

  final int _generation;
  final int _edit;
  final RemoteState _remote;
  final SyncDoc _local, _aligned, _base, _target;
  final Set<SyncCategory> _categories;
  final bool _alignProfiles;
  final SyncMerge merge;
  final bool first, review, scopeReview;
  final String? rollbackId, undoId, undoPath;
  bool get hasRemote => _remote.exists;
  SyncDoc get _cloud => withoutDevices(_remote.document);
  SyncDoc _download(SyncDoc value) => _combine(
    _local,
    value,
    _categories,
    local: true,
    alignProfiles: _alignProfiles,
  );
  SyncDoc _upload(SyncDoc value) => _combine(_cloud, value, _categories);
  SyncDoc get updates => changesFor(const {}).updates;
  SyncDoc get uploads => changesFor(const {}).uploads;
  SyncDoc get remoteUpdates =>
      syncDiff(_local, _download(scopedDocument(_cloud, _categories)));

  // Resolving a deleted item can expose another decision about its order.
  // Preview and acceptance must run the very same resolver.
  SyncMerge resolve(Map<String, bool> choices) => choices.isEmpty
      ? merge
      : mergeSync(_base, _aligned, _target, choices: choices);

  ({SyncDoc updates, SyncDoc uploads}) changesFor(Map<String, bool> choices) {
    final value = resolve(choices).value;
    return (
      updates: syncDiff(_local, _download(value)),
      uploads: syncDiff(_cloud, _upload(value)),
    );
  }

  List<SyncConflict> get conflicts => merge.conflicts;
  List<SyncDoc> get history => _remote.history;
  List<SyncDoc> get devices => registeredDevices(_remote.document);
  bool get needsConfirmation =>
      first ||
      scopeReview ||
      review ||
      conflicts.isNotEmpty ||
      rollbackId != null ||
      undoId != null;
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
    this.registerDevice = false,
    Set<SyncCategory> categories = allSyncCategories,
    required this.validate,
    required this.apply,
    required this.needsReview,
    required this.platform,
    required this.isCurrent,
  }) : _categories = Set.unmodifiable(normalizeCategories(categories));

  final bool registerDevice;
  Set<SyncCategory> _categories;
  Set<SyncCategory> get categories => _categories;
  String get alias => _journal?['alias'] as String? ?? '';
  String? get deviceId => _journal?['device'] as String?;
  final SyncRemote remote;
  final SyncJournal journal;
  final CaptureDocument capture;
  final DocumentAction validate;
  final Future<void> Function(SyncDoc, SyncDoc) apply;
  final SyncDoc Function(SyncDoc, SyncDoc)? align;
  final bool Function(SyncDoc, SyncDoc) needsReview;
  final String platform;
  final bool Function() isCurrent;
  int _generation = 0;
  int _edit = 0;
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

  Future<SyncDoc> _read() async {
    if (_journal case final state?) return state;
    final state =
        await journal.read() ??
        {'schema': 1, 'device': _identifier(), 'pending': <SyncDoc>[]};
    // Earlier clients recorded full-document changes, including opt-out
    // fields and the OS hostname. Re-derive their edits from the current
    // document rather than replaying a differently scoped pending batch.
    if (state['categories'] == null && state['observed'] != null) {
      state.remove('observed');
      state['pending'] = <SyncDoc>[];
    }
    if (state['categories'] case final List<Object?> saved) {
      _categories = Set.unmodifiable(
        normalizeCategories({
          for (final c in SyncCategory.values)
            if (saved.contains(c.name)) c,
        }),
      );
    }
    return _journal = state;
  }

  Future<void> initialize() => _serial(() async {
    await _read();
  });

  Future<void> _save(SyncDoc state) async {
    _check();
    state.putIfAbsent(
      'categories',
      () => [for (final c in _categories) c.name],
    );
    await journal.write(state);
    _journal = state;
  }

  Future<void> setAlias(String value) => _serial(() async {
    if (!validSyncAlias(value)) throw const SyncFailure(SyncIssue.invalid);
    final state = await _read();
    if (alias == value.trim()) return;
    ++_generation;
    await _save({...state, 'alias': value.trim()});
  });

  Set<SyncCategory> _rejoining(SyncDoc state) => {
    for (final c in _categories)
      if ((state['rejoining'] as List?)?.contains(c.name) ?? false) c,
  };

  Future<void> setCategories(Set<SyncCategory> value) => _serial(() async {
    final state = await _read();
    final next = normalizeCategories(value);
    if (next.containsAll(_categories) && _categories.containsAll(next)) return;
    if (state['intent'] != null) throw const SyncFailure(SyncIssue.pending);
    final added = {
      ..._rejoining(state),
      ...next.difference(_categories),
    }.intersection(next);
    // Old pending diffs may contain a now-disabled category, even inside a
    // single parent object. Re-diff the surviving local state on next sync.
    final updated = {
      ...state,
      'categories': [for (final c in next) c.name],
      'rejoining': [
        if (state['cached'] != null)
          for (final c in added) c.name,
      ],
      'pending': <SyncDoc>[],
    }..remove('observed');
    await _save(updated);
    _categories = Set.unmodifiable(next);
    ++_generation;
  });

  RemoteState? _cached(SyncDoc state) => state['cached'] == null
      ? null
      : RemoteState.fromJson(state['cached'] as SyncDoc);

  SyncDoc _anchor(SyncDoc state) =>
      state['rebase'] as SyncDoc? ??
      withoutDevices(_cached(state)?.document ?? const {});

  SyncDoc _visible(SyncDoc doc) =>
      scopedDocument(withoutDevices(doc), _categories);

  SyncDoc _metadata(SyncDoc state, {String? at}) => {
    'id': _identifier(),
    'device': state['device'],
    if (alias.isNotEmpty) 'alias': alias,
    'platform': platform,
    'at': at ?? DateTime.now().toUtc().toIso8601String(),
  };

  Future<SyncDoc> _observe({Future<SyncDoc>? snapshot, String? at}) async {
    final state = await _read();
    final base = _anchor(state);
    final local = await (snapshot ?? capture(base));
    _check();
    if (state['cached'] == null || _rejoining(state).isNotEmpty) return local;
    final before = state['observed'] as SyncDoc? ?? _visible(base);
    final visible = _visible(local);
    final delta = syncDiff(before, visible);
    if (delta.isNotEmpty) {
      final pending = List<SyncDoc>.from(state['pending'] as List);
      pending.add({..._metadata(state, at: at), 'delta': delta});
      await _save({...state, 'observed': visible, 'pending': pending});
    }
    return local;
  }

  Future<void> record({CaptureDocument? snapshot}) {
    ++_edit;
    // Start capture on notification, not when an in-flight network operation
    // finally releases the serial queue. Writes remain ordered by notification.
    final at = DateTime.now().toUtc().toIso8601String();
    final state = _journal;
    final image = state == null
        ? null
        : Future<SyncDoc>.sync(() => (snapshot ?? capture)(_anchor(state)));
    // The serial consumer below observes the original error, even if it occurs
    // while the previous operation is still awaiting its network response.
    image?.ignore();
    return _serial(() async {
      final captured = image ?? (snapshot ?? capture)(_anchor(await _read()));
      await _observe(snapshot: captured, at: at);
    });
  }

  Future<SyncPlan> plan({
    String? rollbackId,
    String? undoId,
    String? undoPath,
  }) => _serial(() => _plan(rollbackId, undoId: undoId, undoPath: undoPath));

  Future<SyncPlan> _plan(
    String? rollbackId, {
    String? undoId,
    String? undoPath,
  }) async {
    final generation = ++_generation;
    final edit = _edit;
    final state = await _read();
    final cached = _cached(state);
    final shared = await remote.pull(cached: cached);
    _check();
    if (cached != null && !shared.exists) {
      throw const SyncFailure(SyncIssue.absent);
    }
    if (state['intent'] != null) await _recover(state, shared);
    // A notification during pull is already queued with its own snapshot.
    // Do not first publish a later image and replay the older one afterwards.
    if (edit != _edit) throw const SyncFailure(SyncIssue.stale);
    final latest = await _read();
    final anchor = _cached(latest);
    final rejoining = _rejoining(latest);
    final local = await _observe();
    final cloud = withoutDevices(shared.document);
    final alignIds =
        (anchor == null || rejoining.contains(SyncCategory.profiles)) &&
        _categories.contains(SyncCategory.profiles) &&
        shared.exists;
    final aligned = _visible(
      alignIds ? align?.call(local, cloud) ?? local : local,
    );
    var base = _visible(_anchor(latest));
    if (rejoining.isNotEmpty) base = resetScopeBase(base, rejoining);
    var target = _visible(cloud);
    if ((undoId == null) != (undoPath == null) ||
        (undoId != null && rollbackId != null)) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    if (rollbackId != null || undoId != null) {
      if (anchor == null ||
          rejoining.isNotEmpty ||
          latest['rebase'] != null ||
          syncDiff(base, aligned).isNotEmpty ||
          anchor.version != shared.version) {
        throw const SyncFailure(SyncIssue.pending);
      }
      if (undoId != null) {
        final undo = prepareUndo(
          shared.document,
          shared.history,
          undoId,
          undoPath!,
        );
        base = _visible(undo.base);
        target = _visible(undo.target);
        if (syncDiff(base, target).isEmpty ||
            syncDiff(
              _combine(withoutDevices(undo.base), target, _categories),
              withoutDevices(undo.target),
            ).isNotEmpty) {
          throw const SyncFailure(SyncIssue.disabled);
        }
      } else {
        var cursor = shared.document;
        var found = false;
        for (final e in shared.history.reversed) {
          cursor = applySyncDiff(cursor, e['inverse'] as SyncDoc);
          if (e['id'] == rollbackId) {
            found = e['bootstrap'] != true && e['registration'] != true;
            break;
          }
        }
        if (!found || cursor.isEmpty) {
          throw const SyncFailure(SyncIssue.invalid);
        }
        target = _visible(cursor);
        if (syncDiff(
          _combine(cloud, target, _categories),
          withoutDevices(cursor),
        ).isNotEmpty) {
          throw const SyncFailure(SyncIssue.disabled);
        }
      }
    }
    final SyncMerge merged;
    try {
      merged = mergeSync(base, aligned, target);
    } on FormatException {
      // A historical binding may require another item that no longer exists.
      if (undoId != null) throw const SyncFailure(SyncIssue.disabled);
      rethrow;
    }
    final visibleLocal = _visible(local);
    return SyncPlan._(
      generation: generation,
      edit: edit,
      remote: shared,
      local: local,
      aligned: aligned,
      base: base,
      target: target,
      categories: _categories,
      alignProfiles: alignIds,
      merge: merged,
      first: anchor == null,
      review:
          needsReview(visibleLocal, merged.value) ||
          ((anchor == null || merged.conflicts.isNotEmpty) &&
              needsReview(visibleLocal, target)),
      scopeReview: rejoining.isNotEmpty,
      rollbackId: rollbackId,
      undoId: undoId,
      undoPath: undoPath,
    );
  }

  Future<void> _finish(RemoteState shared) async {
    final state = await _read();
    await _save({
      'schema': 1,
      'device': state['device'],
      if (alias.isNotEmpty) 'alias': alias,
      'categories': [for (final c in _categories) c.name],
      'cached': shared.toJson(),
      'pending': <SyncDoc>[],
    });
  }

  Future<void> _recover(SyncDoc state, RemoteState shared) async {
    final intent = state['intent'] as SyncDoc;
    final accepted = intent['accepted'] as SyncDoc?;
    final next = intent['next'] as SyncDoc;
    final current = await capture(next);
    _check();
    final eventId = intent['event'];
    final published =
        eventId != null &&
        (accepted != null ||
            shared.history.any((event) => event['id'] == eventId));
    if (accepted != null && syncDiff(next, current).isEmpty) {
      await _finish(RemoteState.fromJson(accepted));
      return;
    }
    final sameHead = syncDiff(
      _visible(next),
      _visible(shared.document),
    ).isEmpty;
    if (sameHead &&
        (syncDiff(next, current).isEmpty ||
            (intent['localOnly'] == true && published))) {
      await _finish(shared);
      return;
    }
    final restored = {...state}..remove('intent');
    if ((published ? intent['before'] : null) case final SyncDoc before) {
      // We published our changes but have not installed concurrent downloads.
      // The pre-publish LOCAL image is now the common ancestor. Using the old
      // cache resurrects an addition undone during PUT; using the accepted
      // cloud image misclassifies never-downloaded remote items as deletions.
      restored['rebase'] = before;
      final later = List<SyncDoc>.from(state['pending'] as List)
          .skip(intent['count'] as int)
          .toList();
      restored['pending'] = later;
      if (later.isEmpty) restored.remove('observed');
    }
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
    if (useRemote && (!(p.first || p.scopeReview) || !p.hasRemote)) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    final resolved = p.resolve(choices);
    if (!useRemote && resolved.conflicts.isNotEmpty) {
      throw const SyncFailure(SyncIssue.pending);
    }
    final value = useRemote ? _visible(p._cloud) : resolved.value;
    final next = p._download(value);
    final old = p._remote.document;
    final outgoing = useRemote ? p._cloud : p._upload(value);
    if (next.isEmpty &&
        _categories.isNotEmpty &&
        p._local.isNotEmpty &&
        outgoing.isEmpty) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    await validate(next);
    if (syncDiff(outgoing, next).isNotEmpty) await validate(outgoing);
    await _unchanged(p);
    final state = await _read();
    final delta = syncDiff(p._cloud, outgoing);
    final change = {
      ..._metadata(state),
      'delta': delta,
      'inverse': syncDiff(outgoing, p._cloud),
      if (!p.hasRemote) 'bootstrap': true,
      if (p.rollbackId != null) 'rollback': p.rollbackId,
      if (p.undoId != null) ...{'undo': p.undoId, 'undoPath': p.undoPath},
      if (choices.isNotEmpty) ...{
        'choices': choices,
        'alternative': syncDiff(value, p._aligned),
      },
    };
    final events = useRemote ? <SyncDoc>[] : _events(state, p, change);
    final actualEdit =
        !p.hasRemote ||
        delta.isNotEmpty ||
        (!useRemote &&
            (choices.isNotEmpty ||
                events.length > 1 ||
                p.rollbackId != null ||
                p.undoId != null ||
                change.containsKey('edits')));
    if (!actualEdit) events.clear();
    var published = {
      ...outgoing,
      if (old.containsKey('syncDevices')) 'syncDevices': old['syncDevices'],
    };
    if (registerDevice) {
      final metadata = _metadata(state);
      final registered = registerSyncDevice(published, metadata);
      if (!identical(published, registered)) {
        events.add({
          ...metadata,
          'registration': true,
          'delta': syncDiff(published, registered),
          'inverse': syncDiff(registered, published),
        });
        published = registered;
      }
    }
    final needsWrite = events.isNotEmpty;
    final localOnly = syncDiff(p._local, next).isEmpty;
    final intent = {
      'next': next,
      'before': p._local,
      'localOnly': localOnly,
      'count': (state['pending'] as List).length,
      if (needsWrite) 'event': events.last['id'],
    };
    if (needsWrite || !localOnly) await _save({...state, 'intent': intent});
    _check();
    final accepted = needsWrite
        ? await remote.commit(p._remote, published, events)
        : localOnly && !p.first && !p.scopeReview
        ? p._remote
        : await remote.pull(cached: p._remote);
    if (!needsWrite && p._remote.version != accepted.version) {
      throw const SyncFailure(SyncIssue.stale);
    }
    if (syncDiff(published, accepted.document).isNotEmpty) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    // Persist the receipt BEFORE checking for new edits. A stale result is a
    // successful remote write but not a successful local application.
    if (needsWrite || !localOnly) {
      await _save({
        ...state,
        'intent': {...intent, 'accepted': accepted.toJson()},
      });
    }
    await _unchanged(p);
    if (!localOnly) {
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
        state['rebase'] != null ||
        p.scopeReview ||
        needsWrite ||
        !localOnly) {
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

    if (plan.undoId != null ||
        plan.rollbackId != null ||
        plan.conflicts.isNotEmpty) {
      return grouped();
    }
    var branch = plan._base;
    var cursor = plan._cloud;
    final events = <SyncDoc>[];
    for (final event in pending) {
      final edited = applySyncDiff(branch, event['delta'] as SyncDoc);
      final SyncDoc full;
      try {
        final result = mergeSync(branch, edited, _visible(cursor));
        if (result.conflicts.isNotEmpty) return grouped();
        full = overlayScope(cursor, result.value, _categories);
      } on FormatException {
        // A multi-record edit can transiently refer to an item not yet saved.
        // The final merged document has already passed validation.
        return grouped();
      } on SyncScopeDependency {
        // A valid final edit may have intermediate references. Never expose
        // a half-applied configuration as an independently restorable state.
        return grouped();
      }
      events.add({
        ...event,
        'delta': syncDiff(cursor, full),
        'inverse': syncDiff(full, cursor),
      });
      cursor = full;
      branch = edited;
    }
    if (syncDiff(cursor, plan._upload(plan.merge.value)).isNotEmpty) {
      return grouped();
    }
    return events;
  }

  Future<void> _unchanged(SyncPlan p) async {
    _check();
    final current = await capture(_anchor(await _read()));
    _check();
    if (p._edit != _edit || syncDiff(p._local, current).isNotEmpty) {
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
