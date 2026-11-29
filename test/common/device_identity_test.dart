import 'dart:io';
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDeviceInfoPlugin extends Fake implements DeviceInfoPlugin {
  _FakeDeviceInfoPlugin({this.android, this.windows, this.macOs, this.linux});

  final Future<AndroidDeviceInfo> Function()? android;
  final Future<WindowsDeviceInfo> Function()? windows;
  final Future<MacOsDeviceInfo> Function()? macOs;
  final Future<LinuxDeviceInfo> Function()? linux;

  @override
  Future<AndroidDeviceInfo> get androidInfo => android!();

  @override
  Future<WindowsDeviceInfo> get windowsInfo => windows!();

  @override
  Future<MacOsDeviceInfo> get macOsInfo => macOs!();

  @override
  Future<LinuxDeviceInfo> get linuxInfo => linux!();
}

AndroidDeviceInfo _androidInfo({
  String id = 'build-id',
  String manufacturer = 'Google',
  String model = 'Pixel 8',
  String brand = 'google',
  String device = 'shiba',
  String hardware = 'shiba',
  String release = '15',
  List<String> systemFeatures = const ['android.hardware.touchscreen'],
}) {
  return AndroidDeviceInfo.setMockInitialValues(
    version: AndroidBuildVersion.setMockInitialValues(
      codename: 'REL',
      incremental: '123456',
      previewSdkInt: 0,
      release: release,
      sdkInt: 35,
    ),
    board: 'shiba',
    bootloader: 'slider',
    brand: brand,
    device: device,
    display: 'AP2A',
    fingerprint: 'fp',
    hardware: hardware,
    host: 'host',
    id: id,
    manufacturer: manufacturer,
    model: model,
    product: 'shiba',
    name: 'shiba',
    supported32BitAbis: const [],
    supported64BitAbis: const ['arm64-v8a'],
    supportedAbis: const ['arm64-v8a'],
    tags: 'release-keys',
    time: 0,
    isPhysicalDevice: true,
    freeDiskSize: 1024,
    totalDiskSize: 2048,
    systemFeatures: systemFeatures,
    type: 'user',
    isLowRamDevice: false,
    physicalRamSize: 8192,
    availableRamSize: 4096,
  );
}

WindowsDeviceInfo _windowsInfo({
  String computerName = 'WORKSTATION',
  String deviceId = 'DEV-123',
  String productId = 'PROD-456',
  String displayVersion = '24H2',
  String productName = 'Windows 11 Pro',
}) {
  return WindowsDeviceInfo(
    computerName: computerName,
    numberOfCores: 8,
    systemMemoryInMegabytes: 32768,
    userName: 'user',
    majorVersion: 10,
    minorVersion: 0,
    buildNumber: 26100,
    platformId: 2,
    csdVersion: '',
    servicePackMajor: 0,
    servicePackMinor: 0,
    suitMask: 256,
    productType: 1,
    reserved: 0,
    buildLab: '26100',
    buildLabEx: '26100',
    digitalProductId: Uint8List(0),
    displayVersion: displayVersion,
    editionId: 'Professional',
    installDate: DateTime(2024, 1, 1),
    productId: productId,
    productName: productName,
    registeredOwner: 'user',
    releaseId: '2009',
    deviceId: deviceId,
  );
}

MacOsDeviceInfo _macInfo({
  String? systemGUID = '0F1E2D3C-4B5A-6978-8796-A5B4C3D2E1F0',
  String model = 'Mac14,13',
  String computerName = 'Studio',
  String osRelease = '15.2',
}) {
  return MacOsDeviceInfo.fromMap({
    'computerName': computerName,
    'hostName': 'studio.local',
    'arch': 'arm64',
    'model': model,
    'modelName': 'Mac Studio',
    'kernelVersion': 'Darwin 24.0.0',
    'osRelease': osRelease,
    'majorVersion': 15,
    'minorVersion': 2,
    'patchVersion': 0,
    'activeCPUs': 12,
    'memorySize': 68719476736,
    'cpuFrequency': 0,
    'systemGUID': systemGUID,
  });
}

LinuxDeviceInfo _linuxInfo({
  String? machineId = 'linux-machine-id',
  String id = 'ubuntu',
  String name = 'Ubuntu',
  String? versionId = '24.04',
}) {
  return LinuxDeviceInfo(
    name: name,
    id: id,
    prettyName: '$name ${versionId ?? ''}',
    versionId: versionId,
    machineId: machineId,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('compactHwid returns 16 upper-case hex chars of SHA-256', () {
    expect(compactHwid('machine'), matches(RegExp(r'^[0-9A-F]{16}$')));
    expect(compactHwid('machine'), compactHwid('machine'));
    expect(compactHwid('machine'), isNot(compactHwid('other')));
  });

  test('Windows keeps exact FlClashX 0.4 MachineGuid hash compatibility', () {
    expect(
      compactHwid(windowsHwidSource('4C4C4544-0035-3010-8052-B4C04F4E3732')),
      'F9A4CB257CB6EA43',
    );
  });

  test('isTelevision identifies Android TV features', () {
    expect(isTelevision(['android.software.leanback']), isTrue);
    expect(isTelevision(['android.hardware.type.television']), isTrue);
    expect(isTelevision(['android.hardware.touchscreen']), isFalse);
    expect(isTelevision(const []), isFalse);
  });

  group('isRussianAppLocale', () {
    test('detects Russian language tags case-insensitively', () {
      expect(isRussianLanguageCode('ru'), isTrue);
      expect(isRussianLanguageCode('ru_RU'), isTrue);
      expect(isRussianLanguageCode('ru-RU'), isTrue);
      expect(isRussianLanguageCode('RU'), isTrue);
      expect(isRussianLanguageCode('en'), isFalse);
      expect(isRussianLanguageCode('zh_CN'), isFalse);
      expect(isRussianLanguageCode(''), isFalse);
      expect(isRussianLanguageCode(null), isFalse);
    });

    test('explicit setting overrides fallback system locale', () {
      expect(
        isRussianAppLocale('ru', fallbackLocale: const Locale('en')),
        isTrue,
      );
      expect(
        isRussianAppLocale('en', fallbackLocale: const Locale('ru')),
        isFalse,
      );
      expect(
        isRussianAppLocale('zh_CN', fallbackLocale: const Locale('ru', 'RU')),
        isFalse,
      );
      expect(
        isRussianAppLocale(null, fallbackLocale: const Locale('ru', 'RU')),
        isTrue,
      );
      expect(
        isRussianAppLocale('', fallbackLocale: const Locale('en', 'US')),
        isFalse,
      );
    });
  });

  group('DeviceIdentity.headers', () {
    test('Android sends raw ANDROID_ID, OS, version and model', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.android,
        plugin: _FakeDeviceInfoPlugin(android: () async => _androidInfo()),
        androidId: Future.value('raw-android-id-999'),
      );

      expect(await identity.headers(), {
        hwidHeader: 'raw-android-id-999',
        deviceOsHeader: 'Android',
        deviceOsVersionHeader: '15',
        deviceModelHeader: 'Google Pixel 8',
      });
    });

    test('Android TV reports AndroidTV OS', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.android,
        plugin: _FakeDeviceInfoPlugin(
          android: () async => _androidInfo(
            manufacturer: 'Sony',
            model: 'BRAVIA',
            release: '14',
            systemFeatures: const ['android.software.leanback'],
          ),
        ),
        androidId: Future.value('tv-id'),
      );

      expect(await identity.headers(), {
        hwidHeader: 'tv-id',
        deviceOsHeader: 'AndroidTV',
        deviceOsVersionHeader: '14',
        deviceModelHeader: 'Sony BRAVIA',
      });
    });

    test(
      'Android falls back to build fields when ANDROID_ID is empty',
      () async {
        final identity = DeviceIdentity(
          platform: DevicePlatform.android,
          plugin: _FakeDeviceInfoPlugin(
            android: () async => _androidInfo(
              brand: 'acme',
              device: 'dev',
              hardware: 'hw',
              id: 'bid',
            ),
          ),
          androidId: Future.value(''),
        );

        expect((await identity.headers())[hwidHeader], 'acme-dev-hw-bid');
      },
    );

    test('Windows hashes windowsHwidSource of MachineGuid', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.windows,
        plugin: _FakeDeviceInfoPlugin(windows: () async => _windowsInfo()),
        machineGuid: () => '4C4C4544-0035-3010-8052-B4C04F4E3732',
      );

      expect(await identity.headers(), {
        hwidHeader: 'F9A4CB257CB6EA43',
        deviceOsHeader: 'Windows',
        deviceOsVersionHeader: '24H2',
        deviceModelHeader: 'Windows 11 Pro',
      });
    });

    test(
      'Windows keeps MachineGuid HWID even if windowsInfo throws RangeError',
      () async {
        final identity = DeviceIdentity(
          platform: DevicePlatform.windows,
          plugin: _FakeDeviceInfoPlugin(
            windows: () => throw RangeError('date'),
          ),
          machineGuid: () => '4C4C4544-0035-3010-8052-B4C04F4E3732',
        );

        expect(await identity.headers(), {
          hwidHeader: 'F9A4CB257CB6EA43',
          deviceOsHeader: 'Windows',
        });
      },
    );

    test(
      'Windows falls back to device fields when MachineGuid is null',
      () async {
        final identity = DeviceIdentity(
          platform: DevicePlatform.windows,
          plugin: _FakeDeviceInfoPlugin(windows: () async => _windowsInfo()),
          machineGuid: () => null,
        );

        expect(
          (await identity.headers())[hwidHeader],
          compactHwid('WORKSTATION-DEV-123-PROD-456'),
        );
      },
    );

    test('macOS hashes systemGUID with OS, version and model', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.macos,
        plugin: _FakeDeviceInfoPlugin(macOs: () async => _macInfo()),
      );

      expect(await identity.headers(), {
        hwidHeader: compactHwid('0F1E2D3C-4B5A-6978-8796-A5B4C3D2E1F0'),
        deviceOsHeader: 'macOS',
        deviceOsVersionHeader: '15.2',
        deviceModelHeader: 'Mac14,13',
      });
    });

    test('Linux hashes machineId with OS, version and name', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.linux,
        plugin: _FakeDeviceInfoPlugin(linux: () async => _linuxInfo()),
      );

      expect(await identity.headers(), {
        hwidHeader: compactHwid('linux-machine-id'),
        deviceOsHeader: 'Linux',
        deviceOsVersionHeader: '24.04',
        deviceModelHeader: 'Ubuntu',
      });
    });

    test('unsupported platform returns empty headers', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.other,
        plugin: _FakeDeviceInfoPlugin(),
      );

      expect(await identity.headers(), isEmpty);
    });

    test('resolves once and caches result across calls', () async {
      var calls = 0;
      final identity = DeviceIdentity(
        platform: DevicePlatform.macos,
        plugin: _FakeDeviceInfoPlugin(
          macOs: () async {
            calls++;
            return _macInfo();
          },
        ),
      );

      final first = await identity.headers();
      final second = await identity.headers();

      expect(second, first);
      expect(calls, 1);
    });

    test(
      'returns empty headers cleanly when plugin throws MissingPluginException',
      () async {
        final identity = DeviceIdentity(
          platform: DevicePlatform.macos,
          plugin: _FakeDeviceInfoPlugin(
            macOs: () => throw MissingPluginException('missing'),
          ),
        );

        expect(await identity.headers(), isEmpty);
      },
    );

    test('Android keeps ANDROID_ID HWID when androidInfo throws', () async {
      final identity = DeviceIdentity(
        platform: DevicePlatform.android,
        plugin: _FakeDeviceInfoPlugin(
          android: () => throw MissingPluginException('missing'),
        ),
        androidId: Future.value('raw-android-id-999'),
      );

      expect(await identity.headers(), {
        hwidHeader: 'raw-android-id-999',
        deviceOsHeader: 'Android',
      });
    });

    test(
      'Windows keeps MachineGuid HWID when windowsInfo throws non-RangeError',
      () async {
        final identity = DeviceIdentity(
          platform: DevicePlatform.windows,
          plugin: _FakeDeviceInfoPlugin(
            windows: () => throw StateError('missing SQMClient'),
          ),
          machineGuid: () => '4C4C4544-0035-3010-8052-B4C04F4E3732',
        );

        expect(await identity.headers(), {
          hwidHeader: 'F9A4CB257CB6EA43',
          deviceOsHeader: 'Windows',
        });
      },
    );

    test('live Windows DeviceIdentity resolves real MachineGuid HWID even if device_info_plus channel is unbound', () async {
      final identity = DeviceIdentity(platform: DevicePlatform.windows);
      final headers = await identity.headers();

      expect(headers[deviceOsHeader], 'Windows');
      expect(headers[hwidHeader], matches(RegExp(r'^[0-9A-F]{16}$')));
    }, skip: !Platform.isWindows);
  });
}
