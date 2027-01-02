import 'dart:async';

import 'package:bett_box/common/app_localizations.dart';
import 'package:bett_box/common/system.dart';
import 'package:bett_box/models/models.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class App {
  static App? _instance;
  late MethodChannel methodChannel;
  Function()? onExit;
  void Function()? onInstallFailed;
  void Function(String action)? onHomeWidgetAction;
  void Function(bool active)? onHomeWidgetsChanged;

  App._internal() {
    methodChannel = const MethodChannel('app');
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'exit':
          await onExit?.call();
        case 'installFailed':
          onInstallFailed?.call();
        case 'homeWidgetAction':
          onHomeWidgetAction?.call(call.arguments as String);
        case 'homeWidgetsChanged':
          onHomeWidgetsChanged?.call(call.arguments as bool);
        case 'getText':
          try {
            return Intl.message(call.arguments as String);
          } catch (_) {
            return '';
          }
        default:
          throw MissingPluginException();
      }
    });
  }

  factory App() {
    _instance ??= App._internal();
    return _instance!;
  }

  Future<bool?> moveTaskToBack() async {
    return await methodChannel.invokeMethod<bool>('moveTaskToBack');
  }

  Future<bool?> exitApp() async {
    return await methodChannel.invokeMethod<bool>('exitApp');
  }

  Future<void> releaseCodePages() async {
    await methodChannel.invokeMethod<bool>('releaseCodePages');
  }

  Future<void> notifyLowMemory() async {
    await methodChannel.invokeMethod<bool>('notifyLowMemory');
  }

  Future<List<Package>> getPackages({bool forceRefresh = false}) async {
    final packagesRaw =
        await methodChannel.invokeListMethod<Map<dynamic, dynamic>>(
          'getPackages',
          {'forceRefresh': forceRefresh},
        ) ??
        const [];
    return packagesRaw
        .map((e) => Package.fromJson(Map<String, Object?>.from(e)))
        .toList();
  }

  Future<bool> hasPackageListPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'hasPackageListPermission',
    );
    return result ?? true;
  }

  Future<bool> hasCameraPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'hasCameraPermission',
    );
    return result ?? true;
  }

  Future<void> requestPackageListPermission() async {
    await methodChannel.invokeMethod<void>('requestPackageListPermission');
  }

  Future<bool> requestLocalNetworkPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'requestLocalNetworkPermission',
    );
    return result ?? true;
  }

  Future<void> openAppSettings() async {
    await methodChannel.invokeMethod<void>('openAppSettings');
  }

  Future<bool> openAppDetails(String packageName) async {
    return await methodChannel.invokeMethod<bool>(
          'openAppDetails',
          packageName,
        ) ??
        false;
  }

  Future<bool> openFcmDiagnostics() async {
    if (!system.isAndroid) return false;
    return await methodChannel.invokeMethod<bool>('openFcmDiagnostics') ??
        false;
  }

  Future<List<String>> getChinaPackageNames() async {
    final packageNamesRaw =
        await methodChannel.invokeListMethod<String>('getChinaPackageNames') ??
        const [];
    return packageNamesRaw.map((e) => e.toString()).toList();
  }

  Future<Uint8List?> getPackageIcon(
    String packageName, {
    bool forceRefresh = false,
  }) async {
    return await methodChannel.invokeMethod<Uint8List>('getPackageIcon', {
      'packageName': packageName,
      'forceRefresh': forceRefresh,
    });
  }

  Future<String?> getPackageIconPath(
    String packageName, {
    bool forceRefresh = false,
  }) async {
    return await methodChannel.invokeMethod<String>('getPackageIconPath', {
      'packageName': packageName,
      'forceRefresh': forceRefresh,
    });
  }

  Future<bool?> tip(String? message) async {
    if (message == null || message.isEmpty) return false;
    return await methodChannel.invokeMethod<bool>('tip', {'message': message});
  }

  Future<bool?> initShortcuts() async {
    return await methodChannel.invokeMethod<bool>('initShortcuts', {
      'toggle': appLocalizations.toggle,
      'start': appLocalizations.start,
      'stop': appLocalizations.stop,
    });
  }

  Future<bool?> updateExcludeFromRecents(bool value) async {
    return await methodChannel.invokeMethod<bool>('updateExcludeFromRecents', {
      'value': value,
    });
  }

  Future<int> getSelfLastUpdateTime() async {
    final result = await methodChannel.invokeMethod<int>(
      'getSelfLastUpdateTime',
    );
    return result ?? 0;
  }

  bool? ignoringBatteryOptimizations;

  Future<bool> isIgnoringBatteryOptimizations() async {
    final result = await methodChannel.invokeMethod<bool>(
      'isIgnoringBatteryOptimizations',
    );
    return ignoringBatteryOptimizations = result ?? false;
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    await methodChannel.invokeMethod<void>('requestIgnoreBatteryOptimizations');
  }

  Future<void> updateHomeWidget(String data) async {
    await methodChannel.invokeMethod('updateHomeWidget', data);
  }

  Future<bool> hasHomeWidgets() async {
    return await methodChannel.invokeMethod<bool>('hasHomeWidgets') ?? false;
  }

  Future<String?> consumeHomeWidgetAction() async {
    return await methodChannel.invokeMethod<String>('consumeHomeWidgetAction');
  }

  Future<bool> installApk(String path) async {
    return await methodChannel.invokeMethod<bool>('installApk', path) ?? false;
  }

  Future<bool> isAndroidTV() async {
    final result = await methodChannel.invokeMethod<bool>('isAndroidTV');
    return result ?? false;
  }

  Future<String?> getAndroidId() async {
    return await methodChannel.invokeMethod<String>('getAndroidId');
  }
}

final app = App();
