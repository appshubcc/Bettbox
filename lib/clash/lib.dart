import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';

import 'generated/clash_ffi.dart';
import 'interface.dart';

class ClashLib extends ClashHandlerInterface with AndroidClashInterface {
  static ClashLib? _instance;
  final ClashFFI _clashFFI;
  final _receiverPort = ReceivePort();

  ClashLib._internal()
    : _clashFFI = ClashFFI(DynamicLibrary.open('libmeta.so')) {
    _clashFFI.initNativeApiBridge(NativeApi.initializeApiDLData);
    _receiverPort.listen((message) {
      if (message is String) {
        handleResultMessage(message);
      }
    });
    if (!globalState.isService) {
      _clashFFI.attachMessagePort(_receiverPort.sendPort.nativePort);
    }
  }

  factory ClashLib() => _instance ??= ClashLib._internal();

  @override
  Future<bool> preload() async => true;

  @override
  bool destroy() => true;

  @override
  void reStart() {}

  @override
  Object? sendMessage(String message) {
    final messageChar = message.toNativeUtf8().cast<Char>();
    try {
      _clashFFI.invokeAction(messageChar, _receiverPort.sendPort.nativePort);
    } finally {
      malloc.free(messageChar);
    }
    return null;
  }

  // @override
  // Future<bool> stopTun() {
  //   return invoke<bool>(
  //     method: ActionMethod.stopTun,
  //   );
  // }

  @override
  Future<AndroidVpnOptions?> getAndroidVpnOptions() async {
    final res = await invoke<String>(method: ActionMethod.getAndroidVpnOptions);
    if (res.isEmpty) return null;
    return AndroidVpnOptions.fromJson(json.decode(res) as Map<String, Object?>);
  }

  @override
  Future<bool> updateDns(String value) {
    return invoke<bool>(method: ActionMethod.updateDns, data: value);
  }

  @override
  Future<DateTime?> getRunTime() async {
    final runTimeString = await invoke<String>(method: ActionMethod.getRunTime);
    if (runTimeString.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  @override
  Future<String> getCurrentProfileName() {
    return invoke<String>(method: ActionMethod.getCurrentProfileName);
  }
}

ClashLib? get clashLib => system.isAndroid ? ClashLib() : null;
