import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart';

extension ArchiveExt on Archive {
  Future<void> addDirectoryToArchive(String dirPath, String parentPath) async {
    final dir = Directory(dirPath);
    final entities = await dir.list(recursive: false).toList();
    for (final entity in entities) {
      final relativePath = relative(
        entity.path,
        from: parentPath,
      ).replaceAll('\\', '/');
      if (entity is File) {
        final data = await entity.readAsBytes();
        final archiveFile = ArchiveFile(relativePath, data.length, data);
        addFile(archiveFile);
      } else if (entity is Directory) {
        await addDirectoryToArchive(entity.path, parentPath);
      }
    }
  }

  void add<T>(String name, T raw) {
    final data = json.encode(raw);
    addFile(ArchiveFile(name, data.length, utf8.encode(data)));
  }
}

const restoreStagingDirectoryName = 'restore';

/// Creates a fresh staging directory under `<homeDirPath>/restore` for
/// restoring a backup. It must stay inside the data directory so the core's
/// privileged path guard accepts its temporary output files.
Future<Directory> createRestoreStaging(String homeDirPath) async {
  final root = Directory(join(homeDirPath, restoreStagingDirectoryName));
  await root.create(recursive: true);
  final expire = DateTime.now().subtract(const Duration(hours: 1));
  try {
    await for (final entity in root.list()) {
      if (await _isStaleRestoreLeftover(entity, expire)) {
        await entity.delete(recursive: true);
      }
    }
  } catch (_) {}
  return root.createTemp('restore');
}

/// A leftover is stale when nothing inside it was touched after [expire],
/// so the staging directory of a restore still in progress is kept.
Future<bool> _isStaleRestoreLeftover(
  FileSystemEntity entity,
  DateTime expire,
) async {
  if (entity is Directory) {
    var stale = true;
    await for (final child in entity.list()) {
      if (!await _isStaleRestoreLeftover(child, expire)) {
        stale = false;
      }
    }
    return stale;
  }
  return (await entity.stat()).modified.isBefore(expire);
}

Future<void> restoreBackupFiles(
  Iterable<ArchiveFile> profiles,
  String homeDirPath,
) async {
  final canonicalHome = canonicalize(homeDirPath);
  for (final profile in profiles) {
    final normalizedName = profile.name.replaceAll('\\', '/');
    if (!profile.isFile || normalizedName.endsWith('/')) continue;
    final targetPath = canonicalize(join(homeDirPath, normalizedName));
    if (!isWithin(canonicalHome, targetPath)) continue;
    final file = File(targetPath);
    await file.create(recursive: true);
    await file.writeAsBytes(profile.content);
  }
}

class BackupPasswordException implements Exception {
  final bool wrong;

  const BackupPasswordException({required this.wrong});
}

bool isValidBackupPassword(String password) {
  return password.codeUnits.every((unit) => unit >= 0x20 && unit <= 0x7e);
}

({Archive archive, bool encrypted}) decodeBackupArchive(
  InputStream input,
  String? password,
) {
  final decoder = ZipDecoder();
  final archive = decoder.decodeStream(input, password: password);
  final encrypted = decoder.directory.fileHeaders.any(
    (header) => header.generalPurposeBitFlag & 0x1 != 0,
  );
  if (encrypted && password == null) {
    throw const BackupPasswordException(wrong: false);
  }
  final result = Archive();
  for (final file in archive.files) {
    if (!file.isFile) continue;
    try {
      result.addFile(ArchiveFile.bytes(file.name, file.content));
    } catch (_) {
      if (encrypted) throw const BackupPasswordException(wrong: true);
      rethrow;
    }
  }
  return (archive: result, encrypted: encrypted);
}
