import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bett_box/plugins/clipboard_ext.dart';
import 'package:bett_box/plugins/service.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application.dart';
import 'clash/core.dart';
import 'common/common.dart';
import 'common/external_control.dart';
import 'models/models.dart';

Future<void> main(List<String> args) async {
  globalState.isService = false;
  WidgetsFlutterBinding.ensureInitialized();

  // 命令行模式：`Bettbox status`、`Bettbox mode global` 这类调用只把命令
  // 转发给正在运行的实例，把回执打到 stdout，然后退出，不启动界面。
  final cliCommand = _commandLineCommand(args);
  if (system.isDesktop && cliCommand != null) {
    final (ok, output) = await _sendControlCommand(cliCommand);
    if (output != null && output.isNotEmpty) {
      stdout.writeln(output);
    }
    exit(ok ? 0 : 1);
  }

  if (system.isMacOS || appPath.isPortable) {
    final acquire = await singleInstanceLock.acquire();
    if (!acquire) {
      commonPrint.warn('Another instance is running, exiting');
      if (!appPath.isPortable) {
        await _sendControlCommand('--show');
        await Future.delayed(const Duration(milliseconds: 100));
      }
      exit(0);
    }
  }

  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024;

  final version = await system.version;
  await Future.wait([
    globalState.initApp(version),
    clashCore.preload(),
    loadBundledRouteIcons(),
  ]);

  await _runApp();
}

/// 把命令行参数解析成控制命令。
///
/// 有参数就是 CLI 调用：原样拼成一行交给正在运行的实例
/// （`Bettbox profiles --select 魔戒` → `profiles --select 魔戒`），
/// 语法与校验都在 ExternalControl/ControlCli 一侧，这里不做解释。
/// 没有参数、或参数是桌面文件里的 `%U` 路径/URL 时返回 `null`，走正常 GUI 启动。
String? _commandLineCommand(List<String> args) {
  final tokens = args
      .where(
        (arg) =>
            arg.isNotEmpty &&
            !arg.startsWith('--gapplication') &&
            // macOS Finder/LaunchServices 启动时可能带 `-psn_0_12345`，不是命令。
            !arg.startsWith('-psn_'),
      )
      .toList();
  if (tokens.isEmpty) return null;
  // 桌面文件（%U/%F）会把路径或 URL 当参数传进来；**全部**参数都像路径/URL
  // 时按正常 GUI 启动，只要有一个不像就走 CLI（否则 `settings --set secret /x`
  // 这类合法值会被误判成 GUI，而 `Bettbox foo.yaml` 也不会被当成命令）。
  if (tokens.every(_looksLikePathOrUrl)) return null;
  return tokens.join(' ');
}

bool _looksLikePathOrUrl(String arg) =>
    arg.startsWith('/') ||
    arg.startsWith('./') ||
    arg.startsWith('../') ||
    arg.contains('://');

/// 失败判定：文本模式看 `error:` 前缀，`--json` 模式看 `"ok":false`。
bool _isFailure(String? response) {
  if (response == null) return false;
  if (response.startsWith('error:')) return true;
  if (!response.startsWith('{')) return false;
  try {
    final decoded = json.decode(response);
    return decoded is Map && decoded['ok'] == false;
  } catch (_) {
    return false;
  }
}

/// 把命令发给正在运行的实例。返回 (是否成功, 回执)。
Future<(bool, String?)> _sendControlCommand(String command) async {
  for (int i = 0; i < 5; i++) {
    try {
      final response = await ExternalControl.sendCommand(command);
      commonPrint.log('Sent $command command to running instance');
      return (!_isFailure(response), response);
    } on TimeoutException catch (e) {
      // 命令已经发出去了，重试会重复执行；直接报错。
      commonPrint.warn('Timed out waiting for $command response: $e');
      stderr.writeln('error: timed out waiting for response');
      return (false, null);
    } on ControlCommandInFlightError catch (e) {
      // 同上：命令已写出，重试 = 重复执行（`core --restart`、`profiles --update`）。
      commonPrint.warn('Control command already sent: $e');
      stderr.writeln('error: $e');
      return (false, null);
    } catch (e) {
      if (i == 4) {
        commonPrint.warn('Failed to send $command command: $e');
        stderr.writeln('error: $e');
        return (false, null);
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }
  return (false, null);
}

Future<void> _runApp() async {
  if (system.isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  await android?.init();

  await window?.init();
  if (system.isWindows) {
    clipboardExt.init();
  }
  HttpOverrides.global = BettboxHttpOverrides();
  runApp(ProviderScope(retry: (_, _) => null, child: const Application()));
}

@pragma('vm:entry-point')
Future<void> _coldStart() async {
  globalState.isService = true;
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await globalState.init();
    await ClashCore.initGeo();
    await clashCore.clashInterface.init(
      InitParams(
        homeDir: await appPath.homeDirPath,
        version: await system.version,
      ),
    );
    await globalState.syncColdStart(runScript: true);
  } catch (e) {
    commonPrint.error('Cold start build failed: $e', module: 'Service');
  } finally {
    await service?.coldStartReady();
  }
}
