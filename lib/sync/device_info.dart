import 'merge.dart';

// Only explicit user aliases may be displayed. Never fall back to OS hostnames.
final _unsafeAlias = RegExp(r'[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]');

bool validSyncAlias(String value) =>
    value.runes.length <= 32 && !_unsafeAlias.hasMatch(value);

const _registry = 'syncDevices';
const _maxDevices = 128;

SyncDoc withoutDevices(SyncDoc document) => document.containsKey(_registry)
    ? ({...document}..remove(_registry))
    : document;

List<SyncDoc> registeredDevices(SyncDoc document) {
  final registry = document[_registry];
  if (registry == null) return const [];
  if (registry is! List || registry.length > _maxDevices) {
    throw const FormatException('Invalid device list');
  }
  final ids = <String>{};
  return [
    for (final row in registry)
      if (row is SyncDoc &&
          row['device'] is String &&
          (row['device'] as String).length <= 128 &&
          (row['device'] as String).isNotEmpty &&
          ids.add(row['device'] as String) &&
          (row['alias'] == null ||
              row['alias'] is String && validSyncAlias(row['alias'] as String)))
        row
      else
        throw const FormatException('Invalid device entry'),
  ];
}

/// Registration is only written on join and rename, not every poll. It lives
/// outside user configuration, including when restoring an old revision.
SyncDoc registerSyncDevice(SyncDoc document, SyncDoc metadata) {
  final devices = registeredDevices(document);
  final id = metadata['device'];
  for (final row in devices) {
    if (row['device'] == id &&
        row['alias'] == metadata['alias'] &&
        row['platform'] == metadata['platform']) {
      return document;
    }
  }
  final others = devices.where((row) => row['device'] != id);
  return {
    ...document,
    _registry: [
      {
        for (final key in ['device', 'alias', 'platform', 'at'])
          if (metadata.containsKey(key)) key: metadata[key],
      },
      ...others.take(_maxDevices - 1),
    ],
  };
}
