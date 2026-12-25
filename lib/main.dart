import 'dart:async';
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
  BettboxWidgetsFlutterBinding.ensureInitialized();

  if (system.isDesktop &&
      (args.contains('--exit') || args.contains('--restart'))) {
    final command = args.contains('--exit') ? 'exit' : 'restart';
    await _sendControlCommand(command);
    exit(0);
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

Future<void> _sendControlCommand(String command) async {
  for (int i = 0; i < 5; i++) {
    try {
      await ExternalControl.sendCommand(command);
      commonPrint.log('Sent $command to running instance');
      return;
    } catch (e) {
      if (i == 4) {
        commonPrint.warn('Send $command to running instance failed: $e');
        return;
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }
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
