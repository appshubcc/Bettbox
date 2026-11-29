import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:bett_box/plugins/app.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding, visibleForTesting;
import 'package:win32_registry/win32_registry.dart';

import 'print.dart';
import 'utils.dart';

const hwidHeader = 'x-hwid';
const deviceOsHeader = 'x-device-os';
const deviceOsVersionHeader = 'x-ver-os';
const deviceModelHeader = 'x-device-model';

const _machineGuidKey = r'SOFTWARE\Microsoft\Cryptography';
const _compactHwidLength = 16;

@visibleForTesting
enum DevicePlatform { android, windows, macos, linux, other }

/// Request headers that tell a panel which device, OS and model this is.
class DeviceIdentity {
  DeviceIdentity({
    DeviceInfoPlugin? plugin,
    this.androidId,
    @visibleForTesting String? Function()? machineGuid,
    this.platform,
  }) : _plugin = plugin ?? DeviceInfoPlugin(),
       _machineGuidProvider = machineGuid;

  final DeviceInfoPlugin _plugin;
  @visibleForTesting
  final Future<String?>? androidId;
  final String? Function()? _machineGuidProvider;
  @visibleForTesting
  final DevicePlatform? platform;
  Map<String, String>? _cachedHeaders;
  Future<Map<String, String>>? _pendingHeaders;

  DevicePlatform get _currentPlatform {
    if (platform != null) return platform!;
    if (Platform.isAndroid) return DevicePlatform.android;
    if (Platform.isWindows) return DevicePlatform.windows;
    if (Platform.isMacOS) return DevicePlatform.macos;
    if (Platform.isLinux) return DevicePlatform.linux;
    return DevicePlatform.other;
  }

  /// Resolved once per run; nothing is persisted, since the same inputs give
  /// the same id again.
  Future<Map<String, String>> headers() {
    final cached = _cachedHeaders;
    if (cached != null) return Future.value(cached);
    return _pendingHeaders ??= _resolve().whenComplete(() {
      _pendingHeaders = null;
    });
  }

  Future<Map<String, String>> _resolve() async {
    try {
      final platform = _currentPlatform;
      final (id, os, version, model) = await _platformDetails(platform);
      final hwid = id == null || id.isEmpty
          ? null
          : platform == DevicePlatform.android
          ? id
          : compactHwid(id);
      return _cachedHeaders = Map.unmodifiable({
        if (hwid != null && hwid.isNotEmpty) hwidHeader: hwid,
        if (os != null && os.isNotEmpty) deviceOsHeader: os,
        if (version != null && version.isNotEmpty)
          deviceOsVersionHeader: version,
        if (model != null && model.isNotEmpty) deviceModelHeader: model,
      });
    } catch (error) {
      commonPrint.log('device identity unavailable: $error');
      return _cachedHeaders = const {};
    }
  }

  Future<(String?, String?, String?, String?)> _platformDetails(
    DevicePlatform platform,
  ) async {
    switch (platform) {
      case DevicePlatform.android:
        final id = await _readAndroidId();
        AndroidDeviceInfo? info;
        try {
          info = await _plugin.androidInfo;
        } catch (error) {
          if (id == null || id.isEmpty) rethrow;
          commonPrint.log('android device info unavailable: $error');
          info = null;
        }
        final model = info == null
            ? null
            : '${info.manufacturer} ${info.model}'.trim();
        return (
          id != null && id.isNotEmpty
              ? id
              : info == null
              ? null
              : '${info.brand}-${info.device}-${info.hardware}-${info.id}',
          info != null && isTelevision(info.systemFeatures)
              ? 'AndroidTV'
              : 'Android',
          info?.version.release,
          model,
        );
      case DevicePlatform.windows:
        final guid = (_machineGuidProvider ?? _machineGuid)();
        WindowsDeviceInfo? info;
        try {
          info = await _plugin.windowsInfo;
        } on RangeError {
          // An InstallDate past DateTime's range must not cost the HWID.
          info = null;
        } catch (error) {
          if (guid == null || guid.isEmpty) rethrow;
          // Device metadata read errors must not cost an existing MachineGuid HWID.
          commonPrint.log('windows device info unavailable: $error');
          info = null;
        }
        return (
          guid != null && guid.isNotEmpty
              ? windowsHwidSource(guid)
              : info == null
              ? null
              : '${info.computerName}-${info.deviceId}-${info.productId}',
          'Windows',
          info?.displayVersion,
          info?.productName,
        );
      case DevicePlatform.macos:
        final info = await _plugin.macOsInfo;
        return (
          info.systemGUID != null && info.systemGUID!.isNotEmpty
              ? info.systemGUID
              : '${info.model}-${info.computerName}',
          'macOS',
          info.osRelease,
          info.model,
        );
      case DevicePlatform.linux:
        final info = await _plugin.linuxInfo;
        return (
          info.machineId != null && info.machineId!.isNotEmpty
              ? info.machineId
              : '${info.id}-${info.name}',
          'Linux',
          info.versionId,
          info.name,
        );
      case DevicePlatform.other:
        return (null, null, null, null);
    }
  }

  Future<String?> _readAndroidId() async {
    if (androidId != null) {
      return await androidId;
    }
    try {
      return await app.getAndroidId();
    } catch (_) {
      return null;
    }
  }

  String? _machineGuid() {
    try {
      final key = LOCAL_MACHINE.open(
        _machineGuidKey,
        config: const RegistryOpenConfig(access: RegistryAccess.read),
      );
      try {
        return switch (key.getValue('MachineGuid')) {
          StringValue(:final value) when value.isNotEmpty => value,
          _ => null,
        };
      } finally {
        key.close();
      }
    } catch (_) {
      return null;
    }
  }
}

/// The first 16 hex digits of the SHA-256 of [id], upper-cased: the panel
/// sees a short opaque token, never the machine id itself.
@visibleForTesting
String compactHwid(String id) => sha256
    .convert(utf8.encode(id))
    .toString()
    .substring(0, _compactHwidLength)
    .toUpperCase();

/// FlClashX 0.4 hashed win32_registry 2's `toString()`; panels know devices by it.
@visibleForTesting
String windowsHwidSource(String machineGuid) =>
    'StringValue(MachineGuid, $machineGuid)';

bool isTelevision(Iterable<String> systemFeatures) {
  return systemFeatures.contains('android.hardware.type.television') ||
      systemFeatures.contains('android.software.leanback');
}

bool isRussianLanguageCode(String? localeTag) {
  if (localeTag == null) return false;
  final trimmed = localeTag.trim();
  if (trimmed.isEmpty) return false;
  return trimmed.split(RegExp(r'[-_]')).first.toLowerCase() == 'ru';
}

bool isRussianAppLocale(String? configuredLocale, {Locale? fallbackLocale}) {
  if (configuredLocale != null && configuredLocale.trim().isNotEmpty) {
    return isRussianLanguageCode(configuredLocale);
  }
  final resolved = fallbackLocale ?? _safeSystemLocale();
  return resolved.languageCode.toLowerCase() == 'ru';
}

Locale _safeSystemLocale() {
  try {
    WidgetsBinding.instance;
    return utils.getSystemLocale();
  } catch (_) {
    return PlatformDispatcher.instance.locale;
  }
}

DeviceIdentity deviceIdentity = DeviceIdentity();
