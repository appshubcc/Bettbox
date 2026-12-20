import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:bett_box/common/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

void main() {
  late Directory homeDir;

  setUp(() async {
    homeDir = await Directory.systemTemp.createTemp('bettbox_archive_test');
  });

  tearDown(() async {
    try {
      await homeDir.delete(recursive: true);
    } catch (_) {}
  });

  group('createRestoreStaging', () {
    test('stages inside the data directory', () async {
      final staging = await createRestoreStaging(homeDir.path);

      expect(
        isWithin(canonicalize(homeDir.path), canonicalize(staging.path)),
        isTrue,
      );
      expect(basename(staging.parent.path), restoreStagingDirectoryName);
      expect(staging.listSync(), isEmpty);
    });

    test('returns a fresh directory and keeps recent ones intact', () async {
      final recentEmpty = await createRestoreStaging(homeDir.path);
      final recentWithFile = await createRestoreStaging(homeDir.path);
      await File(join(recentWithFile.path, '1794415677857.yaml'))
          .writeAsString('proxies: []');

      final third = await createRestoreStaging(homeDir.path);

      expect(third.path, isNot(recentEmpty.path));
      expect(third.path, isNot(recentWithFile.path));
      expect(third.listSync(), isEmpty);
      expect(recentEmpty.existsSync(), isTrue);
      expect(recentWithFile.existsSync(), isTrue);
    });

    test('removes leftovers from interrupted restores', () async {
      final staleTime = DateTime.now().subtract(const Duration(hours: 2));
      final root = Directory(join(homeDir.path, restoreStagingDirectoryName));
      final staleDir = await Directory(join(root.path, 'restore_stale'))
          .create(recursive: true);
      final staleFile = File(join(staleDir.path, '1794415677857.yaml'));
      await staleFile.writeAsString('proxies: []');
      await staleFile.setLastModified(staleTime);
      final orphan = File(join(root.path, 'orphan.tmp'));
      await orphan.writeAsString('');
      await orphan.setLastModified(staleTime);

      final staging = await createRestoreStaging(homeDir.path);

      expect(staleDir.existsSync(), isFalse);
      expect(orphan.existsSync(), isFalse);
      expect(staging.listSync(), isEmpty);
    });
  });

  group('restoreBackupFiles', () {
    test('restores entries with backslash separators', () async {
      final content = utf8.encode('proxies: []');
      await restoreBackupFiles([
        ArchiveFile('profiles\\123.yaml', content.length, content),
      ], homeDir.path);

      final restored = File(join(homeDir.path, 'profiles', '123.yaml'));
      expect(restored.existsSync(), isTrue);
      expect(restored.readAsStringSync(), 'proxies: []');
    });

    test('skips entries escaping the data directory', () async {
      final content = utf8.encode('evil');
      final entries = [
        ArchiveFile('../evil.yaml', content.length, content),
        ArchiveFile('profiles/../../evil.yaml', content.length, content),
        ArchiveFile('sub/../../evil.yaml', content.length, content),
      ];

      await restoreBackupFiles(entries, homeDir.path);

      expect(
        File(join(homeDir.parent.path, 'evil.yaml')).existsSync(),
        isFalse,
      );
      expect(File(join(homeDir.path, 'evil.yaml')).existsSync(), isFalse);
      expect(Directory(join(homeDir.path, 'profiles')).existsSync(), isFalse);
      expect(Directory(join(homeDir.path, 'sub')).existsSync(), isFalse);
    });
  });
}
