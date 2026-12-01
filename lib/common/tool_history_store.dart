import 'dart:convert';
import 'dart:io';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/path.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:synchronized/synchronized.dart';

class ToolHistoryStore {
  static const maxItems = 10;

  final _lock = Lock();
  final _cache = <ToolHistoryKey, List<String>>{};
  bool _migrated = false;

  ToolHistoryStore._();

  static final instance = ToolHistoryStore._();

  String _storeKey(String key) => 'history:$key';

  Future<void> _migrate() async {
    if (_migrated) return;
    final file = File(await appPath.toolHistoryPath);
    if (!await file.exists()) {
      _migrated = true;
      return;
    }
    var legacy = <String, List<String>>{};
    try {
      final decoded = json.decode(await file.readAsString());
      if (decoded is Map) {
        legacy = {
          for (final MapEntry(:key, :value) in decoded.entries)
            if (key is String && value is List)
              key: value.whereType<String>().take(maxItems).toList(),
        };
      }
    } catch (_) {}
    for (final MapEntry(:key, :value) in legacy.entries) {
      if (!await clashCore.storeSet(
        StoreSpace.toolbox,
        _storeKey(key),
        value,
      )) {
        return;
      }
    }
    await file.delete();
    _migrated = true;
  }

  Future<List<String>> _read(String key) async {
    await _migrate();
    final raw = await clashCore.storeGet(StoreSpace.toolbox, _storeKey(key));
    try {
      final decoded = raw.isEmpty ? null : json.decode(raw);
      return decoded is List
          ? decoded.whereType<String>().take(maxItems).toList()
          : <String>[];
    } catch (_) {
      return <String>[];
    }
  }

  List<String>? cached(ToolHistoryKey key) => _cache[key];

  Future<void> preload() => _lock.synchronized(() async {
    for (final key in ToolHistoryKey.values) {
      if (_cache.containsKey(key)) continue;
      _cache[key] = List.unmodifiable(await _read(key.name));
    }
  });

  Future<List<String>> load(ToolHistoryKey key) => _lock.synchronized(
    () async => _cache[key] = List.unmodifiable(await _read(key.name)),
  );

  Future<List<String>> add(ToolHistoryKey key, String value) =>
      _lock.synchronized(() async {
        final items = [
          value,
          ...(await _read(key.name)).where((item) => item != value),
        ].take(maxItems).toList();
        await clashCore.storeSet(
          StoreSpace.toolbox,
          _storeKey(key.name),
          items,
        );
        return _cache[key] = List.unmodifiable(items);
      });

  Future<void> clear(ToolHistoryKey key) => _lock.synchronized(() async {
    _cache[key] = const [];
    await _migrate();
    await clashCore.storeSet(
      StoreSpace.toolbox,
      _storeKey(key.name),
      const <String>[],
    );
  });
}
