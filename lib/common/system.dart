import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:ffi/ffi.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/common/helper_auth.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/helper/helper.dart';
import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/input.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:restart_app/restart_app.dart';
import 'package:synchronized/synchronized.dart';

part 'system/windows.dart';
part 'system/macos.dart';
part 'system/linux.dart';

class System {
  static System? _instance;

  System._internal();

  factory System() {
    _instance ??= System._internal();
    return _instance!;
  }

  bool get isDesktop => isWindows || isMacOS || isLinux;

  bool get isWindows => Platform.isWindows;

  bool get isMacOS => Platform.isMacOS;

  bool get isAndroid => Platform.isAndroid;

  bool get isLinux => Platform.isLinux;

  Future<bool> revealFile(String path) async {
    if (path.isEmpty) return false;
    final target = isMacOS ? _macBundleOf(path) : path;
    final directory = dirname(target);
    try {
      if (await FileSystemEntity.type(target) ==
          FileSystemEntityType.notFound) {
        if (!await Directory(directory).exists()) return false;
        return await _openDirectory(directory);
      }
      if (isMacOS) {
        return (await Process.run('open', ['-R', target])).exitCode == 0;
      }
      if (isWindows) {
        await Process.run('explorer.exe', ['/select,$target']);
        return true;
      }
      final uri = Uri.file(target).toString().replaceAll("'", '%27');
      final result = await Process.run('gdbus', [
        'call',
        '--session',
        '--dest',
        'org.freedesktop.FileManager1',
        '--object-path',
        '/org/freedesktop/FileManager1',
        '--method',
        'org.freedesktop.FileManager1.ShowItems',
        "['$uri']",
        '',
      ]);
      if (result.exitCode == 0) return true;
    } catch (_) {}
    return _openDirectory(directory);
  }

  String _macBundleOf(String path) {
    final index = path.indexOf('.app/');
    return index == -1 ? path : path.substring(0, index + 4);
  }

  Future<bool> _openDirectory(String directory) async {
    try {
      if (isWindows) {
        await Process.run('explorer.exe', [directory]);
        return true;
      }
      final result = await Process.run(isMacOS ? 'open' : 'xdg-open', [
        directory,
      ]);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  Future<int> get version async {
    final deviceInfo = await DeviceInfoPlugin().deviceInfo;
    return switch (Platform.operatingSystem) {
      'macos' => (deviceInfo as MacOsDeviceInfo).majorVersion,
      'android' => (deviceInfo as AndroidDeviceInfo).version.sdkInt,
      'windows' => (deviceInfo as WindowsDeviceInfo).majorVersion,
      String() => 0,
    };
  }

  Future<String> get deviceName async {
    try {
      if (isAndroid) {
        final info = await DeviceInfoPlugin().androidInfo;
        return info.model.isNotEmpty ? info.model : info.device;
      }
      final host = Platform.localHostname;
      return host.endsWith('.local')
          ? host.substring(0, host.length - '.local'.length)
          : host;
    } catch (_) {
      return '';
    }
  }

  Future<void> updateDns(bool restore) async {
    await macOS?.restoreDns();
    await linux?.updateDns(restore);
  }

  static String _shellEscape(String value) {
    return "'${value.replaceAll("'", "'\\''")}'";
  }

  static Future<bool> _isSetuidRootOwned(
    String corePath,
    String ownerPrefix,
  ) async {
    final macOS = system.isMacOS;
    final result = await Process.run('stat', [
      if (macOS) '-f' else '-c',
      if (macOS) '%Su:%Sg %Sp' else '%U:%G %A',
      corePath,
    ]);
    if (result.exitCode != 0) return false;
    final parts = result.stdout.toString().trim().split(' ');
    if (parts.length < 2) return false;
    return parts.first.startsWith(ownerPrefix) && parts.last.contains('s');
  }

  static Future<bool> _hasCoreCapabilities() async {
    for (final getcap in [
      'getcap',
      '/usr/sbin/getcap',
      '/sbin/getcap',
      '/usr/bin/getcap',
      '/bin/getcap',
    ]) {
      try {
        final result = await Process.run(getcap, [appPath.corePath]);
        final output = result.stdout.toString();
        return result.exitCode == 0 &&
            output.contains('cap_net_admin') &&
            output.contains('cap_sys_ptrace');
      } catch (_) {}
    }
    return false;
  }

  Future<bool> checkIsAdmin() async {
    if (system.isWindows) {
      if (!(windows?.usesHelper ?? false)) {
        return windows?.isUserAnAdmin ?? false;
      }
      final result = await windows?.checkService();
      return result == WindowsHelperServiceStatus.running;
    }

    if (system.isMacOS) {
      return _isSetuidRootOwned(appPath.corePath, 'root:admin');
    }

    if (Platform.isLinux) {
      if (appPath.isAppImage) {
        await appPath.ensureAppImageCoreSynced();
      }
      return await _isSetuidRootOwned(appPath.corePath, 'root:') ||
          await _hasCoreCapabilities();
    }

    return true;
  }

  Future<AuthorizeCode> authorizeCore() async {
    if (system.isAndroid) return AuthorizeCode.none;

    if (Platform.isLinux) return _authorizeLinuxCore();

    if (await checkIsAdmin()) return AuthorizeCode.none;

    if (system.isWindows) {
      if (!(windows?.usesHelper ?? false)) return AuthorizeCode.error;
      if (await windows?.isHelperHealthy() ?? false) return AuthorizeCode.none;
      final result = await windows?.registerService();
      return result == true ? AuthorizeCode.success : AuthorizeCode.error;
    }

    if (system.isMacOS) {
      if (await _isOnReadOnlyMount(appPath.corePath)) {
        globalState.showNotifier(appLocalizations.coreMountReadOnly);
        return AuthorizeCode.error;
      }
      var quarantineCleared = true;
      const quarantineAttr = 'com.apple.quarantine';
      final core = _shellEscape(appPath.corePath);

      final xattrCheck = await Process.run('/usr/bin/xattr', [
        '-p',
        quarantineAttr,
        appPath.corePath,
      ]);
      if (xattrCheck.exitCode == 0) {
        final removeResult = await Process.run('/usr/bin/xattr', [
          '-d',
          quarantineAttr,
          appPath.corePath,
        ]);
        if (removeResult.exitCode == 0) {
          commonPrint.log('Core quarantine cleared', module: 'System');
        } else {
          quarantineCleared = false;
          commonPrint.warn(
            'Clear core quarantine failed: ${removeResult.stderr.toString().trim()}',
            module: 'System',
          );
        }
      }

      final shell = 'chown root:admin $core && chmod u+s $core';
      final result = await Process.run('osascript', [
        '-e',
        'do shell script "$shell" with administrator privileges',
      ]);

      if (result.exitCode != 0) {
        globalState.showNotifier(
          !quarantineCleared
              ? 'Failed to authorize BettboxCore. Try: xattr -dr com.apple.quarantine /Applications/Bettbox.app'
              : appLocalizations.tunEnableRequireAdmin,
        );
        return AuthorizeCode.error;
      }
      return AuthorizeCode.success;
    }

    return AuthorizeCode.error;
  }

  Future<AuthorizeCode> _authorizeLinuxCore() async {
    if (appPath.isAppImage) {
      await appPath.ensureAppImageCoreSynced();
    }
    final corePath = appPath.corePath;
    if (await _isOnNosuidMount(corePath)) {
      globalState.showNotifier(
        appPath.isAppImage
            ? appLocalizations.coreMountNosuidAppImage
            : appLocalizations.coreMountNosuid,
      );
      return AuthorizeCode.error;
    }
    if (await _isSetuidRootOwned(corePath, 'root:')) return AuthorizeCode.none;

    final needCapabilities = !await _hasCoreCapabilities();
    final gid = await _idField('-g');
    if (needCapabilities && gid == null) {
      globalState.showNotifier(appLocalizations.tunEnableRequireAdmin);
      return AuthorizeCode.error;
    }
    final dataDirRepair = await _dataDirRepairScript;
    final stagedRule = await _stagePolkitRule();
    if (!needCapabilities && dataDirRepair == null && stagedRule == null) {
      return AuthorizeCode.none;
    }

    final script = [
      _legacyPolkitRuleCleanupScript,
      ?dataDirRepair,
      if (stagedRule != null) _polkitRuleInstallScript(stagedRule.path),
      if (needCapabilities && gid != null)
        _linuxCapabilityScript(corePath, gid),
    ].join('\n');
    final result = await _runPrivileged(script);
    await stagedRule?.delete();
    if (stagedRule != null && result != null) {
      await _recordPolkitRuleOutcome(result.stdout);
    }

    if (!needCapabilities) {
      if (result?.exitCode != 0) {
        commonPrint.warn(
          'Privileged repair failed: ${result?.stderr.trim()}',
          module: 'System',
        );
      }
      return AuthorizeCode.none;
    }

    final fallback = switch (result?.exitCode) {
      _setcapNotInstalledExit => appLocalizations.setcapNotInstalledFallback,
      _xattrUnsupportedExit => appLocalizations.xattrUnsupportedFallback,
      _setcapFailedExit => appLocalizations.setcapFailedFallback,
      _ => null,
    };
    if (fallback != null) {
      commonPrint.warn(
        'Setcap failed, using setuid: ${result?.stderr.trim()}',
        module: 'System',
      );
      globalState.showNotifier(fallback);
      return AuthorizeCode.success;
    }
    if (result?.exitCode == 0) return AuthorizeCode.success;

    globalState.showNotifier(appLocalizations.tunEnableRequireAdmin);
    return AuthorizeCode.error;
  }

  static const _setcapNotInstalledExit = 10;

  static const _xattrUnsupportedExit = 11;

  static const _setcapFailedExit = 12;

  static const _polkitRuleFileName = '90-bettbox.rules';

  static const _legacyPolkitRuleFileName = '99-bettbox.rules';

  static const _polkitRuleSystemPath =
      '/usr/share/polkit-1/rules.d/$_polkitRuleFileName';

  static String _linuxCapabilityScript(String corePath, int gid) {
    final core = _shellEscape(corePath);
    const capabilities =
        'cap_net_admin,cap_net_bind_service,cap_net_raw,cap_sys_ptrace=+ep';
    return [
      'export PATH="/usr/sbin:/sbin:/usr/bin:/bin:\$PATH"',
      'if command -v setcap >/dev/null 2>&1; then',
      "  if output=\$(setcap '$capabilities' $core 2>&1); then",
      '    sync',
      '    exit 0',
      '  fi',
      '  echo "\$output" >&2',
      '  case "\$output" in',
      '    *"not supported"*) fallback=$_xattrUnsupportedExit ;;',
      '    *) fallback=$_setcapFailedExit ;;',
      '  esac',
      'else',
      '  fallback=$_setcapNotInstalledExit',
      'fi',
      'chown root:$gid $core && chmod 4750 $core && sync || exit 1',
      'exit "\$fallback"',
    ].join('\n');
  }

  static const _legacyPolkitRuleCleanupScript =
      'rm -f /etc/polkit-1/rules.d/$_legacyPolkitRuleFileName '
      '/usr/share/polkit-1/rules.d/$_legacyPolkitRuleFileName';

  static const _polkitRuleEtcPath =
      '/etc/polkit-1/rules.d/$_polkitRuleFileName';

  static const _polkitRuleEtcMarker = 'bettbox-polkit-rule:etc';

  static const _polkitRuleFailedMarker = 'bettbox-polkit-rule:failed';

  static const _polkitRuleSettledKey = 'linux_polkit_rule_settled';

  static String _polkitRuleInstallScript(String stagedPath) {
    final staged = _shellEscape(stagedPath);
    return [
      'if ! install -Dm644 $staged $_polkitRuleSystemPath 2>/dev/null; then',
      '  if install -Dm644 $staged $_polkitRuleEtcPath; then',
      '    echo $_polkitRuleEtcMarker',
      '  else',
      '    echo $_polkitRuleFailedMarker',
      '  fi',
      'fi',
    ].join('\n');
  }

  static Future<void> _recordPolkitRuleOutcome(String stdout) async {
    final settled =
        stdout.contains(_polkitRuleEtcMarker) ||
        stdout.contains(_polkitRuleFailedMarker);
    if (!settled) return;
    commonPrint.log('Polkit rule ${stdout.trim()}', module: 'System');
    final prefs = await preferences.sharedPreferencesCompleter.future;
    await prefs?.setBool(_polkitRuleSettledKey, true);
  }

  static Future<bool> _isOnReadOnlyMount(String path) async {
    if (path.contains('/AppTranslocation/')) return true;
    final result = await Process.run('/usr/bin/find', [
      path,
      '-prune',
      '-fstype',
      'rdonly',
    ]);
    return result.stdout.toString().trim().isNotEmpty;
  }

  static Future<bool> _isOnNosuidMount(String path) async {
    try {
      final target = await File(path).resolveSymbolicLinks();
      final lines = await File('/proc/self/mountinfo').readAsLines();
      final octal = RegExp(r'\\([0-7]{3})');
      var bestLength = -1;
      var nosuid = false;
      for (final line in lines) {
        final fields = line.split(' ');
        if (fields.length < 6) continue;
        final mountPoint = fields[4].replaceAllMapped(
          octal,
          (m) => String.fromCharCode(int.parse(m[1] ?? '0', radix: 8)),
        );
        final contains =
            mountPoint == '/' ||
            target == mountPoint ||
            target.startsWith('$mountPoint/');
        if (!contains || mountPoint.length < bestLength) continue;
        bestLength = mountPoint.length;
        nosuid = fields[5].split(',').contains('nosuid');
      }
      return nosuid;
    } catch (_) {
      return false;
    }
  }

  Future<void> verifyCoreProcessPrivileges(int pid) async {
    if (!Platform.isLinux || !globalState.appState.realTunEnable) return;
    final corePath = appPath.corePath;
    if (!await _isSetuidRootOwned(corePath, 'root:') &&
        !await _hasCoreCapabilities()) {
      return;
    }
    try {
      for (var attempt = 0; attempt < 3; attempt++) {
        final lines = await File('/proc/$pid/status').readAsLines();
        String? field(String name) => lines
            .where((line) => line.startsWith('$name:'))
            .map((line) => line.substring(name.length + 1).trim())
            .firstOrNull;
        final effectiveUid = field('Uid')
            ?.split(RegExp(r'\s+'))
            .elementAtOrNull(1);
        final capEff = int.tryParse(field('CapEff') ?? '', radix: 16) ?? 0;
        const capNetAdmin = 1 << 12;
        if (effectiveUid == '0' || capEff & capNetAdmin != 0) return;
        await Future.delayed(const Duration(milliseconds: 100));
      }
      commonPrint.warn('Core lacks CAP_NET_ADMIN', module: 'System');
      globalState.showNotifier(appLocalizations.coreCapabilityNotEffective);
    } catch (e) {
      commonPrint.debug('Core privilege check skipped: $e', module: 'System');
    }
  }

  static Future<File?> _stagePolkitRule() async {
    final bundled = File(join(appPath.executableDirPath, _polkitRuleFileName));
    if (!await bundled.exists()) return null;
    if (await File(_polkitRuleSystemPath).exists()) return null;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (prefs?.getBool(_polkitRuleSettledKey) ?? false) return null;
    return bundled.copy(join(await appPath.homeDirPath, _polkitRuleFileName));
  }

  static Future<String?> get _dataDirRepairScript async {
    final uid = await _idField('-u');
    final gid = await _idField('-g');
    if (uid == null || gid == null) return null;

    final homeDir = await appPath.homeDirPath;
    try {
      final result = await Process.run('find', [
        homeDir,
        '!',
        '-user',
        '$uid',
        '-print',
        '-quit',
      ]);
      if (result.stdout.toString().trim().isEmpty) return null;
    } catch (_) {
      return null;
    }
    return 'chown -R $uid:$gid ${_shellEscape(homeDir)}';
  }

  static Future<int?> _idField(String flag) async {
    try {
      final result = await Process.run('id', [flag]);
      if (result.exitCode != 0) return null;
      return int.tryParse(result.stdout.toString().trim());
    } catch (_) {
      return null;
    }
  }

  Future<({int exitCode, String stdout, String stderr})?> _runPrivileged(
    String script,
  ) async {
    try {
      final result = await Process.run('pkexec', ['sh', '-c', script]);
      if (result.exitCode != 127) {
        return (
          exitCode: result.exitCode,
          stdout: result.stdout.toString(),
          stderr: result.stderr.toString(),
        );
      }
    } catch (e) {
      commonPrint.warn('pkexec failed: $e', module: 'System');
    }

    unawaited(window?.show());
    final password = await globalState.showCommonDialog<String>(
      child: InputDialog(
        obscureText: true,
        title: appLocalizations.pleaseInputAdminPassword,
        value: '',
      ),
    );
    if (password == null || password.isEmpty) return null;

    final Process process;
    try {
      process = await Process.start('sudo', [
        '-S',
        '-p',
        '',
        'sh',
        '-c',
        script,
      ]);
    } catch (e) {
      commonPrint.warn('sudo failed: $e', module: 'System');
      return null;
    }
    final stdout = process.stdout.transform(utf8.decoder).join();
    final stderr = process.stderr.transform(utf8.decoder).join();
    process.stdin.writeln(password);
    await process.stdin.close();
    return (
      exitCode: await process.exitCode,
      stdout: await stdout,
      stderr: await stderr,
    );
  }

  Future<void> back() async {
    if (system.isAndroid) await app.moveTaskToBack();
    await window?.hide();
  }

  Future<void> exit() async {
    if (system.isAndroid) {
      try {
        await app.exitApp();
        return;
      } catch (_) {
        await SystemNavigator.pop();
        return;
      }
    }
    await window?.close();
  }

  Future<void> restartAsAdmin() async {
    final executable = Platform.resolvedExecutable.replaceAll("'", "''");
    final command =
        '-NoProfile -WindowStyle Hidden -Command "Wait-Process -Id $pid -ErrorAction SilentlyContinue; Start-Process -FilePath \'$executable\'"';
    if (!(windows?.runas('powershell.exe', command) ?? false)) return;
    await globalState.appController.handleExit();
  }

  Future<void> restartApp() async {
    if (Platform.isLinux) {
      final appImage = Platform.environment['APPIMAGE'];
      final executable = (appImage != null && appImage.isNotEmpty)
          ? appImage
          : Platform.resolvedExecutable;
      await Process.start('sh', [
        '-c',
        'while kill -0 \$1 2>/dev/null; do sleep 0.1; done; exec "\$2"',
        '--',
        '$pid',
        executable,
      ], mode: ProcessStartMode.detached);
      await globalState.appController.handleExit();
      return;
    }
    if (isAndroid) {
      await globalState.appController.restartAndroidApp();
      return;
    }
    await Restart.restartApp();
  }

  Future<void> setProcessPriority(String processName, bool enable) async {
    if (!isWindows) return;

    if (processName == '${AppIdentity.mainExecutableName}.exe') {
      try {
        windows?.setCurrentProcessPriority(enable);
        return;
      } catch (e) {
        commonPrint.warn('Set process priority failed: $e', module: 'System');
      }
    }

    final result = await Process.run('wmic', [
      'process',
      'where',
      'name="$processName"',
      'call',
      'setpriority',
      enable ? 'above normal' : 'normal',
    ]);

    if (result.exitCode != 0) {
      throw Exception('Failed to set process priority: ${result.stderr}');
    }
  }

  void purgeMemory() {
    if (!isLinux && !isMacOS) return;
    try {
      final process = DynamicLibrary.process();
      if (isLinux) {
        process
            .lookupFunction<Int32 Function(UintPtr pad), int Function(int pad)>(
              'malloc_trim',
            )(0);
      } else {
        process.lookupFunction<
          UintPtr Function(Pointer<Void> zone, UintPtr goal),
          int Function(Pointer<Void> zone, int goal)
        >('malloc_zone_pressure_relief')(nullptr, 0);
      }
    } catch (_) {}
  }

  Future<void> releaseCodePages() async {
    if (!isAndroid && !isLinux) return;
    try {
      await Isolate.run(_releaseCodePages);
    } catch (_) {}
  }

  static void _releaseCodePages() {
    final libc = Platform.isAndroid
        ? DynamicLibrary.open('libc.so')
        : DynamicLibrary.process();
    final madvise = libc
        .lookupFunction<
          Int32 Function(Pointer<Void> addr, UintPtr length, Int32 advice),
          int Function(Pointer<Void> addr, int length, int advice)
        >('madvise');
    for (final line in File('/proc/self/maps').readAsLinesSync()) {
      final fields = line.split(' ');
      if (fields.length < 5 || fields[1] != 'r-xp' || fields[4] == '0') {
        continue;
      }
      final pathStart = line.indexOf('/');
      if (pathStart < 0) continue;
      final path = line.substring(pathStart);
      if (path.startsWith('/dev/') ||
          path.startsWith('/memfd:') ||
          path.endsWith(' (deleted)')) {
        continue;
      }
      final range = fields[0].split('-');
      final start = int.parse(range.first, radix: 16);
      madvise(
        Pointer.fromAddress(start),
        int.parse(range.last, radix: 16) - start,
        Platform.isAndroid ? 4 : 21,
      );
    }
  }
}

final system = System();
