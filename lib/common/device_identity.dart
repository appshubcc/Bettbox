import 'dart:convert';
import 'dart:io';

import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/state.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:win32_registry/win32_registry.dart';

import 'print.dart';

typedef _DeviceDetails = ({
  String? id,
  String os,
  String? version,
  String? model,
});

class DeviceIdentity {
  final _plugin = DeviceInfoPlugin();
  Future<Map<String, String>>? _headers;

  Future<Map<String, String>> get headers => _headers ??= _resolve();

  Future<Map<String, String>> _resolve() async {
    try {
      final details = await _details();
      return {
        if (details.id case final id? when id.isNotEmpty) 'x-hwid': _hash(id),
        if (details.os.isNotEmpty) 'x-device-os': details.os,
        if (details.version case final version? when version.isNotEmpty)
          'x-ver-os': version,
        if (details.model case final model? when model.isNotEmpty)
          'x-device-model': model,
      };
    } catch (e) {
      commonPrint.log('Device identity unavailable: $e');
      return const {};
    }
  }

  Future<_DeviceDetails> _details() async {
    if (Platform.isAndroid) {
      final info = await _plugin.androidInfo;
      return (
        id: await app.getAndroidId(),
        os: globalState.isAndroidTV ? 'AndroidTV' : 'Android',
        version: info.version.release,
        model: '${info.manufacturer} ${info.model}'.trim(),
      );
    }
    if (Platform.isWindows) {
      final guid = _machineGuid();
      final info = await _plugin.windowsInfo
          .then<WindowsDeviceInfo?>((info) => info)
          .catchError((_) => null);
      return (
        id: guid == null ? null : 'StringValue(MachineGuid, $guid)',
        os: 'Windows',
        version: info?.displayVersion,
        model: info?.productName,
      );
    }
    if (Platform.isMacOS) {
      final info = await _plugin.macOsInfo;
      return (
        id: info.systemGUID,
        os: 'macOS',
        version: info.osRelease,
        model: info.model,
      );
    }
    if (Platform.isLinux) {
      final info = await _plugin.linuxInfo;
      return (
        id: info.machineId,
        os: 'Linux',
        version: info.versionId,
        model: info.name,
      );
    }
    return (id: null, os: '', version: null, model: null);
  }

  String? _machineGuid() {
    RegistryKey? key;
    try {
      key = LOCAL_MACHINE.open(
        r'SOFTWARE\Microsoft\Cryptography',
        config: const RegistryOpenConfig(access: RegistryAccess.read),
      );
      return switch (key.getValue('MachineGuid')) {
        StringValue(:final value) when value.isNotEmpty => value,
        _ => null,
      };
    } catch (_) {
      return null;
    } finally {
      key?.close();
    }
  }

  String _hash(String id) =>
      sha256.convert(utf8.encode(id)).toString().substring(0, 16).toUpperCase();
}

final deviceIdentity = DeviceIdentity();
