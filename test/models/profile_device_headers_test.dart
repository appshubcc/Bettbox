import 'dart:convert';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.rootPath);

  final String rootPath;

  @override
  Future<String?> getTemporaryPath() async => rootPath;

  @override
  Future<String?> getApplicationSupportPath() async => rootPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => rootPath;

  @override
  Future<String?> getApplicationCachePath() async => rootPath;

  @override
  Future<String?> getDownloadsPath() async => rootPath;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;
  late Config previousConfig;
  late PathProviderPlatform previousPathProvider;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('bettbox_profile_hwid_');
    previousPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePathProvider(home.path);
    globalState.packageInfo = PackageInfo(
      appName: 'Bettbox',
      packageName: 'com.appshub.bettbox.test',
      version: '1.0.0',
      buildNumber: '1',
    );
    previousConfig = globalState.config;
  });

  tearDownAll(() async {
    PathProviderPlatform.instance = previousPathProvider;
    globalState.config = previousConfig;
    await home.delete(recursive: true);
  });

  setUp(() {
    globalState.config = previousConfig.copyWith(
      appSetting: previousConfig.appSetting.copyWith(locale: 'en'),
    );
  });

  Profile profile({
    bool sendDeviceHeaders = true,
    String url = 'https://example.com/sub',
  }) {
    return Profile.normal(
      label: 'sub',
      url: url,
      sendDeviceHeaders: sendDeviceHeaders,
    ).copyWith(id: 'test-profile');
  }

  Future<void> copyImport(String source, List<String>? _) async {
    final target = File('${home.path}/profiles/test-profile.yaml');
    await target.parent.create(recursive: true);
    await File(source).copy(target.path);
  }

  test(
    'Profile JSON defaults sendDeviceHeaders to true and round-trips false',
    () {
      final legacy = Profile.fromJson({
        'id': 'legacy',
        'autoUpdateDuration': 60000000,
      });
      expect(legacy.sendDeviceHeaders, isTrue);

      final disabled = Profile.normal(
        url: 'https://example.com/sub',
        sendDeviceHeaders: false,
      );
      expect(disabled.sendDeviceHeaders, isFalse);
      final roundTripped = Profile.fromJson(
        json.decode(json.encode(disabled.toJson())) as Map<String, Object?>,
      );
      expect(roundTripped.sendDeviceHeaders, isFalse);
    },
  );

  group('Profile.update device headers gating', () {
    const device = {
      hwidHeader: 'ABCDEF0123456789',
      deviceOsHeader: 'Windows',
      deviceOsVersionHeader: '24H2',
      deviceModelHeader: 'Windows 11 Pro',
    };

    test(
      'sends device headers when Russian locale is active and toggle is on',
      () async {
        final recordedHeaders = <Map<String, String>>[];
        Future<({String path, Headers? headers, bool remote})> fetch(
          String url,
          String downloadPath, {
          bool skipCertVerify = false,
          String? userAgent,
          Map<String, String> headers = const {},
        }) async {
          recordedHeaders.add(headers);
          await File(downloadPath).writeAsString('proxies: []');
          return (path: downloadPath, headers: Headers(), remote: true);
        }

        await profile(sendDeviceHeaders: true).update(
          validate: false,
          fetch: fetch,
          deviceHeaders: () async => device,
          isRussian: true,
          importFile: copyImport,
        );

        expect(recordedHeaders, [device]);
      },
    );

    test('withholds device headers when sendDeviceHeaders is false even in Russian', () async {
      final recordedHeaders = <Map<String, String>>[];
      var askedDevice = false;

      Future<({String path, Headers? headers, bool remote})> fetch(
        String url,
        String downloadPath, {
        bool skipCertVerify = false,
        String? userAgent,
        Map<String, String> headers = const {},
      }) async {
        recordedHeaders.add(headers);
        await File(downloadPath).writeAsString('proxies: []');
        return (path: downloadPath, headers: Headers(), remote: true);
      }

      await profile(sendDeviceHeaders: false).update(
        validate: false,
        fetch: fetch,
        deviceHeaders: () async {
          askedDevice = true;
          return device;
        },
        isRussian: true,
        importFile: copyImport,
      );

      expect(recordedHeaders, [isEmpty]);
      expect(askedDevice, isFalse);
    });

    test('withholds device headers when non-Russian locale is active even if toggle defaults true', () async {
      final recordedHeaders = <Map<String, String>>[];
      var askedDevice = false;

      Future<({String path, Headers? headers, bool remote})> fetch(
        String url,
        String downloadPath, {
        bool skipCertVerify = false,
        String? userAgent,
        Map<String, String> headers = const {},
      }) async {
        recordedHeaders.add(headers);
        await File(downloadPath).writeAsString('proxies: []');
        return (path: downloadPath, headers: Headers(), remote: true);
      }

      await profile(sendDeviceHeaders: true).update(
        validate: false,
        fetch: fetch,
        deviceHeaders: () async {
          askedDevice = true;
          return device;
        },
        isRussian: false,
        importFile: copyImport,
      );

      expect(recordedHeaders, [isEmpty]);
      expect(askedDevice, isFalse);
    });

    test(
      'reads globalState appSetting locale when isRussian is omitted',
      () async {
        final recordedHeaders = <Map<String, String>>[];
        Future<({String path, Headers? headers, bool remote})> fetch(
          String url,
          String downloadPath, {
          bool skipCertVerify = false,
          String? userAgent,
          Map<String, String> headers = const {},
        }) async {
          recordedHeaders.add(headers);
          await File(downloadPath).writeAsString('proxies: []');
          return (path: downloadPath, headers: Headers(), remote: true);
        }

        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(locale: 'ru'),
        );
        await profile().update(
          validate: false,
          fetch: fetch,
          deviceHeaders: () async => device,
          importFile: copyImport,
        );

        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(locale: 'zh_CN'),
        );
        await profile().update(
          validate: false,
          fetch: fetch,
          deviceHeaders: () async => device,
          importFile: copyImport,
        );

        expect(recordedHeaders, [device, isEmpty]);
      },
    );

    test('file:// URL never requests device headers even in Russian', () async {
      final localSource = File('${home.path}/local.yaml')
        ..writeAsStringSync('proxies: []');
      var askedDevice = false;

      globalState.config = globalState.config.copyWith(
        appSetting: globalState.config.appSetting.copyWith(locale: 'ru'),
      );

      await profile(url: Uri.file(localSource.path).toString()).update(
        validate: false,
        deviceHeaders: () async {
          askedDevice = true;
          return device;
        },
        importFile: copyImport,
      );

      expect(askedDevice, isFalse);
    });

    test('real HTTP fetchProfileSource sends HWID headers over the wire only when gated on', () async {
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        final seenHeaders = <Map<String, String>>[];
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(server.close);
        server.listen((req) async {
          final captured = <String, String>{};
          req.headers.forEach((name, values) {
            if (values.isNotEmpty) captured[name.toLowerCase()] = values.first;
          });
          seenHeaders.add(captured);
          req.response.statusCode = HttpStatus.ok;
          req.response.write('proxies: []');
          await req.response.close();
        });

        final url = 'http://127.0.0.1:${server.port}/sub';

        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(locale: 'ru'),
        );
        await profile(url: url, sendDeviceHeaders: true).update(
          validate: false,
          deviceHeaders: () async => device,
          importFile: copyImport,
        );

        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(locale: 'en'),
        );
        await profile(url: url, sendDeviceHeaders: true).update(
          validate: false,
          deviceHeaders: () async => device,
          importFile: copyImport,
        );

        expect(seenHeaders, hasLength(2));
        expect(seenHeaders[0][hwidHeader], 'ABCDEF0123456789');
        expect(seenHeaders[0][deviceOsHeader], 'Windows');
        expect(seenHeaders[0][deviceOsVersionHeader], '24H2');
        expect(seenHeaders[0][deviceModelHeader], 'Windows 11 Pro');
        expect(seenHeaders[0]['user-agent'], isNotEmpty);

        expect(seenHeaders[1].containsKey(hwidHeader), isFalse);
        expect(seenHeaders[1].containsKey(deviceOsHeader), isFalse);
        expect(seenHeaders[1].containsKey(deviceOsVersionHeader), isFalse);
        expect(seenHeaders[1].containsKey(deviceModelHeader), isFalse);
      } finally {
        HttpOverrides.global = previousHttpOverrides;
      }
    });

    test('real HTTP fetchProfileSource preserves HWID across 302 redirects and keeps sendDeviceHeaders false', () async {
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        final seen = <({String path, Map<String, String> headers})>[];
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(server.close);
        server.listen((req) async {
          final captured = <String, String>{};
          req.headers.forEach((name, values) {
            if (values.isNotEmpty) captured[name.toLowerCase()] = values.first;
          });
          seen.add((path: req.uri.path, headers: captured));
          if (req.uri.path == '/start') {
            req.response.statusCode = HttpStatus.movedTemporarily;
            req.response.headers.set(HttpHeaders.locationHeader, '/final');
            await req.response.close();
            return;
          }
          req.response.statusCode = HttpStatus.ok;
          req.response.write('proxies: []');
          await req.response.close();
        });

        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(locale: 'ru'),
        );

        final url = 'http://127.0.0.1:${server.port}/start';
        final enabledResult = await profile(url: url, sendDeviceHeaders: true)
            .update(
              validate: false,
              deviceHeaders: () async => device,
              importFile: copyImport,
            );
        expect(enabledResult.sendDeviceHeaders, isTrue);
        expect(enabledResult.lastUpdateDate, isNotNull);

        final disabledResult = await profile(url: url, sendDeviceHeaders: false)
            .update(
              validate: false,
              deviceHeaders: () async => device,
              importFile: copyImport,
            );
        expect(disabledResult.sendDeviceHeaders, isFalse);

        expect(seen.map((e) => e.path).toList(), [
          '/start',
          '/final',
          '/start',
          '/final',
        ]);
        expect(seen[0].headers[hwidHeader], 'ABCDEF0123456789');
        expect(seen[1].headers[hwidHeader], 'ABCDEF0123456789');
        expect(seen[2].headers.containsKey(hwidHeader), isFalse);
        expect(seen[3].headers.containsKey(hwidHeader), isFalse);
      } finally {
        HttpOverrides.global = previousHttpOverrides;
      }
    });

    test('real HTTP fetchProfileSource preserves HWID across cross-origin 302 redirects', () async {
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        final seen = <({int port, Map<String, String> headers})>[];
        final targetServer = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        final startServer = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        addTearDown(targetServer.close);
        addTearDown(startServer.close);

        targetServer.listen((req) async {
          final captured = <String, String>{};
          req.headers.forEach((name, values) {
            if (values.isNotEmpty) {
              captured[name.toLowerCase()] = values.first;
            }
          });
          seen.add((port: targetServer.port, headers: captured));
          req.response.statusCode = HttpStatus.ok;
          req.response.write('proxies: []');
          await req.response.close();
        });

        startServer.listen((req) async {
          final captured = <String, String>{};
          req.headers.forEach((name, values) {
            if (values.isNotEmpty) {
              captured[name.toLowerCase()] = values.first;
            }
          });
          seen.add((port: startServer.port, headers: captured));
          req.response.statusCode = HttpStatus.movedTemporarily;
          req.response.headers.set(
            HttpHeaders.locationHeader,
            'http://127.0.0.1:${targetServer.port}/final',
          );
          await req.response.close();
        });

        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(locale: 'ru'),
        );

        final url = 'http://127.0.0.1:${startServer.port}/start';
        await profile(url: url, sendDeviceHeaders: true).update(
          validate: false,
          deviceHeaders: () async => device,
          importFile: copyImport,
        );

        expect(seen.map((e) => e.port).toList(), [
          startServer.port,
          targetServer.port,
        ]);
        expect(seen[0].headers[hwidHeader], 'ABCDEF0123456789');
        expect(seen[1].headers[hwidHeader], 'ABCDEF0123456789');
      } finally {
        HttpOverrides.global = previousHttpOverrides;
      }
    });
  });
}
