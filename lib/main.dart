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
        await _sendControlCommand('show');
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
/// `--exit` / `--restart` 保持原有语义；其余不以 `-` 开头的参数按顺序拼成
/// 一条命令（`Bettbox mode global` → `mode global`）。没有位置参数时返回
/// `null`，走正常 GUI 启动。
String? _commandLineCommand(List<String> args) {
  if (args.contains('--exit')) return 'exit';
  if (args.contains('--restart')) return 'restart';
  final positional = args.where((arg) => !arg.startsWith('-'));
  if (positional.isEmpty) return null;
  return positional.join(' ');
}

/// 把命令发给正在运行的实例。返回 (是否成功, 回执)。
Future<(bool, String?)> _sendControlCommand(String command) async {
  for (int i = 0; i < 5; i++) {
    try {
      final response = await ExternalControl.sendCommand(command);
      commonPrint.log('Sent $command command to running instance');
      final ok = response == null || !response.startsWith('error:');
      return (ok, response);
    } on TimeoutException catch (e) {
      // 命令已经发出去了，重试会重复执行；直接报错。
      commonPrint.warn('Timed out waiting for $command response: $e');
      stderr.writeln('error: timed out waiting for response');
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
