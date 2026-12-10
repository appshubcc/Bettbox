part of '../system.dart';

class Linux {
  static Linux? _instance;
  static const _dnsBackupFileName = 'linux_system_dns_backup.json';
  static const _hijackDns = '223.5.5.5';
  final Lock _dnsLock = Lock();

  Linux._internal();

  factory Linux() => _instance ??= Linux._internal();

  Future<void> updateDns(bool restore) {
    return _dnsLock.synchronized(() async {
      await _restoreDns();
      if (!restore) await _setDns();
    });
  }

  Future<ProcessResult?> _run(String executable, List<String> arguments) async {
    try {
      return await Process.run(executable, arguments);
    } on ProcessException catch (e) {
      commonPrint.warn(
        'Run $executable failed: ${e.message}',
        module: 'System',
      );
      return null;
    }
  }

  Future<String?> get _defaultDevice async {
    final result = await _run('ip', ['route', 'show', 'default']);
    if (result == null || result.exitCode != 0) return null;
    return RegExp(r'\bdev\s+(\S+)')
        .firstMatch(result.stdout.toString())
        ?.group(1);
  }

  Future<bool> get _usesResolvedStub async {
    try {
      final content = await File('/etc/resolv.conf').readAsString();
      return RegExp(
        r'^\s*nameserver\s+127\.0\.0\.53\b',
        multiLine: true,
      ).hasMatch(content);
    } catch (e) {
      commonPrint.warn('Read resolv.conf failed: $e', module: 'System');
      return false;
    }
  }

  Future<void> _setDns() async {
    if (await _usesResolvedStub) return;
    final device = await _defaultDevice;
    if (device == null) return;
    try {
      final backupFile = await _dnsBackupFile;
      await backupFile.parent.create(recursive: true);
      final temporaryFile = File('${backupFile.path}.tmp');
      await temporaryFile.writeAsString(
        jsonEncode({'device': device}),
        flush: true,
      );
      await temporaryFile.rename(backupFile.path);
    } catch (e) {
      commonPrint.warn('Save DNS device failed: $e', module: 'System');
      return;
    }
    final result = await _run('nmcli', [
      'device',
      'modify',
      device,
      'ipv4.dns',
      _hijackDns,
    ]);
    if (result == null || result.exitCode != 0) {
      commonPrint.warn(
        'Set system DNS failed: ${result?.stderr.toString().trim()}',
        module: 'System',
      );
      await _deleteBackup();
    }
  }

  Future<void> _restoreDns() async {
    final backupFile = await _dnsBackupFile;
    if (!await backupFile.exists()) return;
    try {
      final backup = jsonDecode(await backupFile.readAsString());
      final device = backup is Map ? backup['device'] : null;
      if (device is String && device.isNotEmpty) {
        final result = await _run('nmcli', ['device', 'reapply', device]);
        if (result != null && result.exitCode != 0) {
          commonPrint.warn(
            'Restore system DNS failed: ${result.stderr.toString().trim()}',
            module: 'System',
          );
        }
      }
    } catch (e) {
      commonPrint.warn('Read system DNS backup failed: $e', module: 'System');
    }
    await _deleteBackup();
  }

  Future<void> _deleteBackup() async {
    final backupFile = await _dnsBackupFile;
    if (await backupFile.exists()) await backupFile.delete();
  }

  Future<File> get _dnsBackupFile async {
    return File(join(await appPath.homeDirPath, _dnsBackupFileName));
  }
}

final linux = system.isLinux ? Linux() : null;
