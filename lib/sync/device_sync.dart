import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

import '../common/common.dart';
import '../models/models.dart';
import '../state.dart';
import 'document.dart';
import 'remote.dart';
import 'scope.dart';
import 'service.dart';

/// Bound to the app lifetime rather than a particular navigator context.
class DeviceSync extends ChangeNotifier {
  DeviceSync._();
  static final instance = DeviceSync._();

  SyncService? _service;
  Timer? _poll, _push;
  int _epoch = 0;
  bool _active = false, _ready = false, _foreground = false;
  bool _enabled = false, _busy = false, _attention = false;
  DateTime? _last;
  Object? _error;
  (DAV?, String)? _connection;
  String? _key;
  SyncPlan? _preview;
  Future<void> _binding = Future.value();
  bool get busy => _busy;
  bool get enabled => _enabled;
  bool get needsAttention => _attention;
  Object? get error => _error;
  DateTime? get lastSuccess => _last;
  bool get configured =>
      _connection?.$1 != null &&
      _connection!.$1!.uri.trim().isNotEmpty &&
      _connection!.$2.trim().isNotEmpty;
  String get alias => _service?.alias ?? '';
  String? get deviceId => _service?.deviceId;
  Set<SyncCategory> get categories =>
      _service?.categories ?? defaultSyncCategories;

  void start(DAV? dav, String password, {required bool foreground}) {
    _active = true;
    _foreground = foreground;
    configure(dav, password);
    _poll?.cancel();
    _poll = Timer.periodic(
      const Duration(minutes: 3),
      (_) => _schedule(immediate: true),
    );
  }

  void stop() {
    _active = false;
    _poll?.cancel();
    _push?.cancel();
    ++_epoch;
    _connection = null;
    _service = null;
    _preview = null;
  }

  void foreground(bool value) {
    _foreground = value;
    if (value) {
      _schedule(immediate: true);
    } else {
      _push?.cancel();
    }
  }

  void configure(DAV? dav, String password) {
    if (!_active || _connection == (dav, password)) return;
    _connection = (dav, password);
    _push?.cancel();
    final epoch = ++_epoch;
    _enabled = _attention = _ready = false;
    _error = null;
    _last = null;
    _preview = null;
    _key = null;
    _service = null;
    _binding = _bind(dav, password, epoch).catchError((Object failure) {
      if (epoch == _epoch) _report(failure);
    });
  }

  Future<void> _bind(DAV? dav, String password, int epoch) async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (epoch != _epoch) return;
    if (dav == null || !configured) {
      notifyListeners();
      return;
    }
    final space = sha256
        .convert(utf8.encode(jsonEncode([dav.uri, dav.user, dav.fileName])))
        .toString();
    final root = await appPath.homeDirPath;
    if (epoch != _epoch) return;
    final key = 'sync_v1_$space';
    _key = key;
    _enabled = prefs?.getBool(key) ?? false;
    _last = DateTime.tryParse(prefs?.getString('${key}_last') ?? '');
    final service = SyncService(
      categories: defaultSyncCategories,
      registerDevice: true,
      remote: WebDavSyncRemote(dav, password),
      journal: SyncJournal(
        File(path.join(root, '.device-sync', '$space.json')),
      ),
      capture: (base) => globalState.appController.captureSyncDocument(base),
      validate: (doc) => globalState.appController.validateSyncDocument(doc),
      align: alignSyncIdentities,
      apply: (doc, expected) =>
          globalState.appController.applySyncDocument(doc, expected: expected),
      needsReview: syncNeedsReview,
      platform: Platform.operatingSystem,
      isCurrent: () => epoch == _epoch && _active,
    );
    await service.initialize();
    if (epoch != _epoch) return;
    _service = service;
    _ready = true;
    notifyListeners();
    _schedule(immediate: true);
  }

  Future<void> setEnabled(bool value) async {
    await _binding;
    if (_busy) throw const SyncFailure(SyncIssue.busy);
    if (!_ready || _key == null) throw const SyncFailure(SyncIssue.stopped);
    final epoch = _epoch;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (epoch != _epoch ||
        prefs == null ||
        !await prefs.setBool(_key!, value)) {
      throw const SyncFailure(SyncIssue.stopped);
    }
    if (epoch != _epoch) return;
    _enabled = value;
    _push?.cancel();
    notifyListeners();
    if (value) _schedule(immediate: true);
  }

  Future<void> setCategories(Set<SyncCategory> value) =>
      _run((service, epoch) async {
        await service.setCategories(value);
        if (epoch != _epoch) return;
        _preview = null;
        _attention = false;
        _schedule(immediate: true);
      });

  Future<void> setAlias(String value) => _run((service, epoch) async {
    await service.setAlias(value);
    if (epoch != _epoch) return;
    _preview = null;
    _schedule(immediate: true);
  });

  void changed([Config? snapshot]) {
    final service = _service;
    if (!_enabled || service == null || service.applying) return;
    final epoch = _epoch;
    unawaited(
      service
          .record(
            snapshot: snapshot == null
                ? null
                : (base) => globalState.appController.captureSyncDocument(
                    base,
                    snapshot: snapshot,
                  ),
          )
          .catchError((Object failure) {
            if (epoch == _epoch) _report(failure);
          }),
    );
    _schedule();
  }

  void _schedule({bool immediate = false}) {
    if (!_active || !_enabled || !_ready || !_foreground || _attention) return;
    _push?.cancel();
    _push = Timer(immediate ? Duration.zero : const Duration(seconds: 10), () async {
      if (!_enabled ||
          !_foreground ||
          _busy ||
          _attention ||
          _preview != null) {
        return;
      }
      try {
        await _run((service, epoch) async {
          final plan = await service.synchronize();
          if (epoch != _epoch) return;
          if (plan != null) {
            _attention = true;
          } else {
            await _success(epoch);
          }
        });
      } catch (failure) {
        // _run reports the failure to the status view. Retry on the next poll.
        commonPrint.debug('Device sync deferred: ${failure.runtimeType}');
      }
    });
  }

  void _report(Object failure) {
    _error = failure;
    notifyListeners();
  }

  Future<void> _success(int epoch, {bool first = false}) async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (_epoch != epoch || prefs == null) {
      throw const SyncFailure(SyncIssue.stopped);
    }
    final key = _key!;
    final time = DateTime.now();
    if (first && !_enabled && !await prefs.setBool(key, true)) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    if (!await prefs.setString('${key}_last', time.toIso8601String())) {
      throw const SyncFailure(SyncIssue.invalid);
    }
    if (_epoch != epoch) return;
    _last = time;
    if (first) _enabled = true;
    _attention = false;
    _preview = null;
  }

  Future<T> _run<T>(Future<T> Function(SyncService, int) action) async {
    await _binding;
    if (_busy) throw const SyncFailure(SyncIssue.busy);
    final service = _service;
    if (service == null) throw _error ?? const SyncFailure(SyncIssue.stopped);
    final epoch = _epoch;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await action(service, epoch);
      if (_epoch != epoch) throw const SyncFailure(SyncIssue.stopped);
      return result;
    } catch (failure) {
      if (_epoch == epoch) _error = failure;
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<SyncPlan> preview({
    String? rollbackId,
    String? undoId,
    String? undoPath,
  }) => _run((service, epoch) async {
    final plan = await service.plan(
      rollbackId: rollbackId,
      undoId: undoId,
      undoPath: undoPath,
    );
    if (_epoch == epoch) _preview = plan;
    return plan;
  });

  void dismissPreview() {
    _preview = null;
    _schedule();
  }

  Future<void> accept(
    SyncPlan plan, {
    Map<String, bool> choices = const {},
    bool useRemote = false,
  }) => _run((service, epoch) async {
    if (!identical(plan, _preview)) throw const SyncFailure(SyncIssue.stale);
    try {
      await service.accept(plan, choices: choices, useRemote: useRemote);
      await _success(epoch, first: plan.first);
    } finally {
      if (_epoch == epoch) _preview = null;
    }
  });
}
