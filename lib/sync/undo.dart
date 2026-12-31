import 'merge.dart';

const _orderSuffix = '/#order';

/// User changes in an accepted event, not raw local edits or device metadata.
List<String> undoPaths(SyncDoc event) {
  final delta = event['delta'];
  if (event['bootstrap'] == true ||
      event['registration'] == true ||
      delta is! SyncDoc) {
    return const [];
  }
  return [
    for (final MapEntry(key: path, value: change) in delta.entries)
      if (path.startsWith('/') &&
          path != '/syncDevices' &&
          !path.startsWith('/syncDevices/') &&
          change is SyncDoc &&
          (change.containsKey('before') || change.containsKey('after')) &&
          (!path.endsWith(_orderSuffix) || _undoReorder(change) != null))
        path,
  ];
}

/// Rewind only the newer events in the retained suffix. The caller merges
/// [head] with the single-operation target relative to the post-event base.
({SyncDoc base, SyncDoc target}) prepareUndo(
  SyncDoc head,
  List<SyncDoc> history,
  String eventId,
  String path,
) {
  bool selected(SyncDoc event) => event['id'] == eventId;
  final index = history.indexWhere(selected);
  if (eventId.isEmpty ||
      index < 0 ||
      history.lastIndexWhere(selected) != index ||
      !undoPaths(history[index]).contains(path)) {
    throw const FormatException('Unavailable sync operation');
  }
  var base = head;
  for (var i = history.length - 1; i > index; i--) {
    base = applySyncDiff(base, _inverse(history[i]));
  }

  // Validate the complete change before extracting a partial list patch.
  final delta = history[index]['delta'] as SyncDoc;
  final inverse = _inverse(history[index]);
  final previous = applySyncDiff(base, inverse);
  final change = inverse[path];
  if (change is! SyncDoc ||
      syncDiff(applySyncDiff(previous, delta), base).isNotEmpty) {
    throw const FormatException('Inconsistent sync history');
  }
  final patch = <String, dynamic>{path: change};
  final split = path.lastIndexOf('/');
  if (path.endsWith(_orderSuffix)) {
    patch[path] = {
      'before': change['before'],
      'after': _undoReorder(delta[path]),
    };
  } else if (path.substring(split + 1).startsWith('@') &&
      change.containsKey('before') != change.containsKey('after')) {
    final orderPath = '${path.substring(0, split)}$_orderSuffix';
    patch[orderPath] = _undoMembership(change, inverse[orderPath]);
  }
  return (base: base, target: applySyncDiff(base, patch));
}

SyncDoc _inverse(SyncDoc event) {
  final inverse = event['inverse'];
  if (inverse is! SyncDoc) {
    throw const FormatException('Missing sync inverse');
  }
  return inverse;
}

List<String>? _ids(Object? value) =>
    value is List<Object?> &&
        value.every((id) => id is String && id.isNotEmpty) &&
        value.toSet().length == value.length
    ? value.cast<String>()
    : null;

// Only common IDs can have been reordered. Leave new items in their slots
// and do not offer a second undo for the side effect of an add or delete.
List<String>? _undoReorder(Object? change) {
  if (change is! SyncDoc) return null;
  final before = _ids(change['before']);
  final after = _ids(change['after']);
  if (before == null || after == null) return null;
  final shared = before.toSet()..retainAll(after);
  final old = before.where(shared.contains).iterator;
  final restored = [...after];
  var reordered = false;
  for (var i = 0; i < after.length; i++) {
    if (!shared.contains(after[i])) continue;
    old.moveNext();
    restored[i] = old.current;
    reordered |= old.current != after[i];
  }
  return reordered ? restored : null;
}

SyncDoc _undoMembership(SyncDoc change, Object? order) {
  final item = change['after'] ?? change['before'];
  if (order is! SyncDoc || item is! SyncDoc || item['id'] is! String) {
    throw const FormatException('Missing sync item or order');
  }
  final id = item['id'] as String;
  final current = _ids(order['before']);
  final previous = _ids(order['after']);
  if (current == null || previous == null) {
    throw const FormatException('Invalid sync item order');
  }
  final restored = [...current];
  if (change.containsKey('after')) {
    restored.insert(_restoreIndex(previous, current, id), id);
  } else {
    restored.remove(id);
  }
  return {'before': current, 'after': restored};
}

// Place a deleted item next to a surviving neighbor without moving any
// siblings, even if others were deleted or reordered in the same event.
int _restoreIndex(List<String> previous, List<String> current, String id) {
  final positions = {for (var i = 0; i < current.length; i++) current[i]: i};
  final index = previous.indexOf(id);
  for (var i = index - 1; i >= 0; i--) {
    final anchor = positions[previous[i]];
    if (anchor != null) return anchor + 1;
  }
  for (var i = index + 1; i < previous.length; i++) {
    final anchor = positions[previous[i]];
    if (anchor != null) return anchor;
  }
  return 0;
}
