import 'dart:async';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/controller.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/profiles/edit_profile.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

class _RecordingAppController extends Fake implements AppController {
  final updated = <Profile>[];
  final applied = <Profile>[];

  @override
  Future<void> updateProfile(
    Profile profile, {
    bool validate = true,
    bool applyUnchanged = true,
  }) async {
    updated.add(profile);
  }

  @override
  void setProfileAndAutoApply(Profile profile) {
    applied.add(profile);
  }
}

class _BlockingAppController extends Fake implements AppController {
  int updateCalls = 0;
  final Completer<void> started = Completer<void>();
  final Completer<void> gate = Completer<void>();

  @override
  Future<void> updateProfile(
    Profile profile, {
    bool validate = true,
    bool applyUnchanged = true,
  }) async {
    updateCalls++;
    if (!started.isCompleted) {
      started.complete();
    }
    await gate.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;
  late Config previousConfig;
  late PathProviderPlatform previousPathProvider;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('bettbox_edit_hwid_');
    previousPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePathProvider(home.path);
    await appPath.dataDir.future;
    globalState.packageInfo = PackageInfo(
      appName: 'Bettbox',
      packageName: 'com.appshub.bettbox.test',
      version: '1.0.0',
      buildNumber: '1',
    );
    globalState.appState = AppState(
      viewSize: const Size(1200, 1800),
      brightness: Brightness.light,
      requests: FixedList(1),
      version: 0,
      logs: FixedList(10),
      traffics: FixedList(1),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: SystemUiOverlayStyle.dark,
    );
    previousConfig = globalState.config;
  });

  tearDownAll(() async {
    PathProviderPlatform.instance = previousPathProvider;
    globalState.config = previousConfig;
    await home.delete(recursive: true);
  });

  Future<(_RecordingAppController, ProviderContainer)> pumpEditProfile(
    WidgetTester tester, {
    required Profile profile,
    String? appLocale = 'ru',
    Locale? materialLocale,
    bool isNew = false,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    globalState.config = previousConfig.copyWith(
      appSetting: previousConfig.appSetting.copyWith(locale: appLocale),
    );
    final controller = _RecordingAppController();
    globalState.appController = controller;

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            final settingLocale = ref.watch(
              appSettingProvider.select((state) => state.locale),
            );
            return MaterialApp(
              locale:
                  materialLocale ??
                  utils.getLocaleForString(settingLocale) ??
                  const Locale('en'),
              localizationsDelegates: [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              home: Builder(
                builder: (rootContext) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(rootContext).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                              body: EditProfileView(
                                context: rootContext,
                                profile: profile,
                                isNew: isNew,
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    return (controller, container);
  }

  Finder hwidRow() => find.widgetWithText(CommonCard, 'Отправлять HWID');

  Finder anyHwidText() => find.byWidgetPredicate((widget) {
    if (widget is Text) {
      return widget.data == 'Отправлять HWID' ||
          widget.data == 'Send HWID' ||
          widget.data == '发送 HWID';
    }
    return false;
  });

  bool hwidSwitchValue(WidgetTester tester) => tester
      .widget<Switch>(
        find.descendant(of: hwidRow(), matching: find.byType(Switch)),
      )
      .value;

  testWidgets(
    'Russian locale shows HWID switch reflecting profile.sendDeviceHeaders',
    (tester) async {
      final profile = Profile.normal(
        label: 'test',
        url: 'https://example.com/sub',
        sendDeviceHeaders: false,
      );

      await pumpEditProfile(tester, profile: profile, appLocale: 'ru');

      expect(hwidRow(), findsOneWidget);
      expect(hwidSwitchValue(tester), isFalse);
    },
  );

  testWidgets(
    'Russian locale shows HWID switch enabled by default for new URL profile',
    (tester) async {
      final profile = Profile.normal(url: 'https://example.com/sub');

      await pumpEditProfile(
        tester,
        profile: profile,
        appLocale: 'ru',
        isNew: true,
      );

      expect(hwidRow(), findsOneWidget);
      expect(hwidSwitchValue(tester), isTrue);
    },
  );

  testWidgets('English and Chinese locales hide the HWID switch completely', (
    tester,
  ) async {
    final profile = Profile.normal(
      label: 'test',
      url: 'https://example.com/sub',
    );

    await pumpEditProfile(tester, profile: profile, appLocale: 'en');
    expect(anyHwidText(), findsNothing);

    await pumpEditProfile(tester, profile: profile, appLocale: 'zh_CN');
    expect(anyHwidText(), findsNothing);
  });

  testWidgets(
    'System default locale shows HWID switch only when resolved locale is Russian',
    (tester) async {
      final profile = Profile.normal(
        label: 'test',
        url: 'https://example.com/sub',
      );

      await pumpEditProfile(
        tester,
        profile: profile,
        appLocale: null,
        materialLocale: const Locale('ru'),
      );
      expect(hwidRow(), findsOneWidget);

      await pumpEditProfile(
        tester,
        profile: profile,
        appLocale: null,
        materialLocale: const Locale('en'),
      );
      expect(anyHwidText(), findsNothing);
    },
  );

  testWidgets('Switching language dynamically shows and hides HWID toggle', (
    tester,
  ) async {
    final profile = Profile.normal(
      label: 'test',
      url: 'https://example.com/sub',
    );
    final (_, container) = await pumpEditProfile(
      tester,
      profile: profile,
      appLocale: 'en',
    );
    expect(anyHwidText(), findsNothing);

    container.read(appSettingProvider.notifier).value = container
        .read(appSettingProvider)
        .copyWith(locale: 'ru');
    await tester.pumpAndSettle();
    expect(hwidRow(), findsOneWidget);

    container.read(appSettingProvider.notifier).value = container
        .read(appSettingProvider)
        .copyWith(locale: 'en');
    await tester.pumpAndSettle();
    expect(anyHwidText(), findsNothing);
  });

  testWidgets(
    'Local file and bundle profiles never show HWID switch even in Russian',
    (tester) async {
      await pumpEditProfile(
        tester,
        profile: Profile.normal(label: 'local'),
        appLocale: 'ru',
      );
      expect(anyHwidText(), findsNothing);

      await pumpEditProfile(
        tester,
        profile: Profile(
          id: 'bundle-1',
          label: 'bundle',
          autoUpdateDuration: defaultUpdateDuration,
          bundle: const ProfileBundle(),
        ),
        appLocale: 'ru',
      );
      expect(anyHwidText(), findsNothing);
    },
  );

  testWidgets('Turning HWID off in Russian saves and re-fetches the profile', (
    tester,
  ) async {
    final profile = Profile.normal(
      label: 'test',
      url: 'https://example.com/sub',
    );
    final (controller, _) = await pumpEditProfile(
      tester,
      profile: profile,
      appLocale: 'ru',
    );

    expect(hwidSwitchValue(tester), isTrue);

    await tester.ensureVisible(hwidRow());
    await tester.tap(hwidRow());
    await tester.pumpAndSettle();
    expect(hwidSwitchValue(tester), isFalse);

    await tester.tap(find.byIcon(Icons.save));
    await tester.pump(commonDuration);
    await tester.pumpAndSettle();

    expect(controller.applied, isEmpty);
    expect(controller.updated, hasLength(1));
    expect(controller.updated.single.sendDeviceHeaders, isFalse);
  });

  testWidgets(
    'Editing label in English preserves existing sendDeviceHeaders flag',
    (tester) async {
      final profile = Profile.normal(
        label: 'old-label',
        url: 'https://example.com/sub',
        sendDeviceHeaders: false,
      );
      final (controller, _) = await pumpEditProfile(
        tester,
        profile: profile,
        appLocale: 'en',
      );

      await tester.enterText(find.byType(TextFormField).first, 'new-label');
      await tester.tap(find.byIcon(Icons.save));
      await tester.pumpAndSettle();

      expect(controller.updated, isEmpty);
      expect(controller.applied, hasLength(1));
      expect(controller.applied.single.label, 'new-label');
      expect(controller.applied.single.sendDeviceHeaders, isFalse);
    },
  );

  testWidgets(
    'Empty URL isNew entry (AddProfileView._toAdd path) gates HWID toggle by locale',
    (tester) async {
      await pumpEditProfile(
        tester,
        profile: Profile.normal(url: ''),
        isNew: true,
        appLocale: 'ru',
      );
      expect(find.text('Отправлять HWID'), findsOneWidget);
      expect(hwidSwitchValue(tester), isTrue);

      await pumpEditProfile(
        tester,
        profile: Profile.normal(url: ''),
        isNew: true,
        appLocale: 'en',
      );
      expect(anyHwidText(), findsNothing);
    },
  );

  testWidgets(
    'Real AppController.updateProfile persists sendDeviceHeaders false even if re-fetch fails',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        final seenHeaders = <Map<String, String>>[];
        var requestCount = 0;
        final requestDone = Completer<void>();
        final server = (await tester.runAsync(() async {
          final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          srv.listen((req) async {
            final captured = <String, String>{};
            req.headers.forEach((name, values) {
              if (values.isNotEmpty) {
                captured[name.toLowerCase()] = values.first;
              }
            });
            seenHeaders.add(captured);
            req.response.statusCode = HttpStatus.forbidden;
            await req.response.close();
            requestCount++;
            if (requestCount == 1 && !requestDone.isCompleted) {
              requestDone.complete();
            }
          });
          return srv;
        }))!;
        addTearDown(() async {
          throttler.cancel(FunctionTag.logs);
          await tester.runAsync(() => server.close(force: true));
        });

        final initialProfile = Profile.normal(
          label: 'sub',
          url: 'http://127.0.0.1:${server.port}/sub',
          sendDeviceHeaders: true,
        );
        globalState.config = previousConfig.copyWith(
          appSetting: previousConfig.appSetting.copyWith(locale: 'ru'),
          profiles: [initialProfile],
        );

        tester.view.physicalSize = const Size(1200, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        late ProviderContainer container;
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                container = ProviderScope.containerOf(context);
                globalState.appController = AppController(context, ref);
                return MaterialApp(
                  navigatorKey: globalState.navigatorKey,
                  locale: const Locale('ru'),
                  localizationsDelegates: [
                    AppLocalizations.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  supportedLocales: AppLocalizations.delegate.supportedLocales,
                  home: Builder(
                    builder: (rootContext) => Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(rootContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) => Scaffold(
                                  body: EditProfileView(
                                    context: rootContext,
                                    profile: initialProfile,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(hwidRow());
        await tester.tap(hwidRow());
        await tester.pumpAndSettle();
        expect(hwidSwitchValue(tester), isFalse);

        await tester.tap(find.byIcon(Icons.save));
        await tester.pump(commonDuration);
        for (var i = 0; i < 60 && !requestDone.isCompleted; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(seenHeaders, hasLength(1));
        expect(seenHeaders.single.containsKey(hwidHeader), isFalse);
        expect(seenHeaders.single.containsKey(deviceOsHeader), isFalse);

        // Even before dismissing the error dialog, sendDeviceHeaders is saved.
        expect(
          container
              .read(profilesProvider)
              .getProfile(initialProfile.id)
              ?.sendDeviceHeaders,
          isFalse,
        );

        await tester.tap(
          find
              .descendant(
                of: find.byType(CommonDialog),
                matching: find.byType(TextButton),
              )
              .last,
        );
        await tester.pumpAndSettle();

        expect(find.byType(EditProfileView), findsNothing);
        expect(
          container
              .read(profilesProvider)
              .getProfile(initialProfile.id)
              ?.sendDeviceHeaders,
          isFalse,
        );
        expect(
          globalState.config.profiles
              .firstWhere((p) => p.id == initialProfile.id)
              .sendDeviceHeaders,
          isFalse,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 16));
        throttler.cancel(FunctionTag.logs);
      } finally {
        HttpOverrides.global = previousHttpOverrides;
      }
    },
  );

  testWidgets(
    'isNew Save sends HWID headers only when toggle is ON in Russian',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        final seenHeaders = <Map<String, String>>[];
        final firstDone = Completer<void>();
        final secondDone = Completer<void>();
        final server = (await tester.runAsync(() async {
          final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          srv.listen((req) async {
            final captured = <String, String>{};
            req.headers.forEach((name, values) {
              if (values.isNotEmpty) {
                captured[name.toLowerCase()] = values.first;
              }
            });
            seenHeaders.add(captured);
            req.response.statusCode = HttpStatus.forbidden;
            await req.response.close();
            if (seenHeaders.length == 1 && !firstDone.isCompleted) {
              firstDone.complete();
            } else if (seenHeaders.length == 2 && !secondDone.isCompleted) {
              secondDone.complete();
            }
          });
          return srv;
        }))!;
        addTearDown(() async {
          throttler.cancel(FunctionTag.logs);
          await tester.runAsync(() => server.close(force: true));
        });

        globalState.config = previousConfig.copyWith(
          appSetting: previousConfig.appSetting.copyWith(locale: 'ru'),
        );

        tester.view.physicalSize = const Size(1200, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                globalState.appController = AppController(context, ref);
                return MaterialApp(
                  navigatorKey: globalState.navigatorKey,
                  locale: const Locale('ru'),
                  localizationsDelegates: [
                    AppLocalizations.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  supportedLocales: AppLocalizations.delegate.supportedLocales,
                  home: Builder(
                    builder: (rootContext) => Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(rootContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) => Scaffold(
                                  body: EditProfileView(
                                    context: rootContext,
                                    profile: Profile.normal(url: ''),
                                    isNew: true,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).at(1),
          'http://127.0.0.1:${server.port}/new',
        );
        await tester.ensureVisible(hwidRow());
        await tester.tap(hwidRow());
        await tester.pumpAndSettle();
        expect(hwidSwitchValue(tester), isFalse);

        await tester.tap(find.byIcon(Icons.save));
        await tester.pump();
        for (var i = 0; i < 60 && !firstDone.isCompleted; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(seenHeaders, hasLength(1));
        expect(seenHeaders[0].containsKey(hwidHeader), isFalse);

        // Dismiss error dialog and stay in EditProfileView (isNew retry).
        await tester.tap(
          find
              .descendant(
                of: find.byType(CommonDialog),
                matching: find.byType(TextButton),
              )
              .last,
        );
        await tester.pumpAndSettle();
        expect(find.byType(EditProfileView), findsOneWidget);

        // Re-enable HWID and retry Save.
        await tester.ensureVisible(hwidRow());
        await tester.tap(hwidRow());
        await tester.pumpAndSettle();
        expect(hwidSwitchValue(tester), isTrue);

        await tester.tap(find.byIcon(Icons.save));
        await tester.pump();
        for (var i = 0; i < 60 && !secondDone.isCompleted; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(seenHeaders, hasLength(2));
        if (Platform.isWindows) {
          expect(seenHeaders[1][deviceOsHeader], 'Windows');
          expect(
            seenHeaders[1][hwidHeader],
            matches(RegExp(r'^[0-9A-F]{16}$')),
          );
        }

        await tester.tap(
          find
              .descendant(
                of: find.byType(CommonDialog),
                matching: find.byType(TextButton),
              )
              .last,
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 16));
        throttler.cancel(FunctionTag.logs);
      } finally {
        HttpOverrides.global = previousHttpOverrides;
      }
    },
  );

  testWidgets(
    'AppController.updateProfile preserves in-flight isUpdating true when profile fields are unchanged',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      final requestArrived = Completer<void>();
      final releaseServer = Completer<void>();
      try {
        final server = (await tester.runAsync(() async {
          final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          srv.listen((req) async {
            if (!requestArrived.isCompleted) {
              requestArrived.complete();
            }
            await releaseServer.future;
            req.response.statusCode = HttpStatus.forbidden;
            await req.response.close();
          });
          return srv;
        }))!;
        addTearDown(() async {
          if (!releaseServer.isCompleted) {
            releaseServer.complete();
          }
          throttler.cancel(FunctionTag.logs);
          await tester.runAsync(() => server.close(force: true));
        });

        final baseProfile = Profile.normal(
          label: 'sub',
          url: 'http://127.0.0.1:${server.port}/sub',
        );
        globalState.config = previousConfig.copyWith(
          appSetting: previousConfig.appSetting.copyWith(locale: 'ru'),
          profiles: [baseProfile.copyWith(isUpdating: true)],
        );

        late ProviderContainer container;
        late AppController controller;
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                container = ProviderScope.containerOf(context);
                controller = AppController(context, ref);
                globalState.appController = controller;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        var finished = false;
        Object? updateErr;
        unawaited(
          controller
              .updateProfile(baseProfile)
              .then(
                (_) => finished = true,
                onError: (Object e) {
                  updateErr = e;
                  finished = true;
                },
              ),
        );

        for (
          var i = 0;
          i < 60 && !requestArrived.isCompleted && !finished;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          requestArrived.isCompleted,
          isTrue,
          reason: 'finished=$finished err=$updateErr',
        );
        expect(
          container
              .read(profilesProvider)
              .getProfile(baseProfile.id)
              ?.isUpdating,
          isTrue,
        );

        releaseServer.complete();
        for (var i = 0; i < 60 && !finished; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(finished, isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 16));
        throttler.cancel(FunctionTag.logs);
      } finally {
        if (!releaseServer.isCompleted) {
          releaseServer.complete();
        }
        HttpOverrides.global = previousHttpOverrides;
      }
    },
  );

  testWidgets(
    'AppController.updateProfile preserves sendDeviceHeaders false and re-fetches without HWID when an older update is in flight',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      final firstArrived = Completer<void>();
      final secondArrived = Completer<void>();
      final releaseFirst = Completer<void>();
      final seenHeaders = <Map<String, String>>[];
      try {
        final server = (await tester.runAsync(() async {
          final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          srv.listen((req) async {
            final captured = <String, String>{};
            req.headers.forEach((name, values) {
              if (values.isNotEmpty) {
                captured[name.toLowerCase()] = values.first;
              }
            });
            seenHeaders.add(captured);
            if (seenHeaders.length == 1) {
              if (!firstArrived.isCompleted) {
                firstArrived.complete();
              }
              await releaseFirst.future;
            } else if (seenHeaders.length == 2 && !secondArrived.isCompleted) {
              secondArrived.complete();
            }
            req.response.statusCode = HttpStatus.forbidden;
            await req.response.close();
          });
          return srv;
        }))!;
        addTearDown(() async {
          if (!releaseFirst.isCompleted) {
            releaseFirst.complete();
          }
          throttler.cancel(FunctionTag.logs);
          await tester.runAsync(() => server.close(force: true));
        });

        final initialProfile = Profile.normal(
          label: 'sub',
          url: 'http://127.0.0.1:${server.port}/sub',
          sendDeviceHeaders: true,
        );
        globalState.config = previousConfig.copyWith(
          appSetting: previousConfig.appSetting.copyWith(locale: 'ru'),
          profiles: [initialProfile],
        );

        late ProviderContainer container;
        late AppController controller;
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                container = ProviderScope.containerOf(context);
                controller = AppController(context, ref);
                globalState.appController = controller;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        var firstFinished = false;
        unawaited(
          controller
              .updateProfile(initialProfile)
              .then(
                (_) => firstFinished = true,
                onError: (Object _) => firstFinished = true,
              ),
        );

        for (var i = 0; i < 60 && !firstArrived.isCompleted; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(firstArrived.isCompleted, isTrue);

        var secondFinished = false;
        unawaited(
          controller
              .updateProfile(initialProfile.copyWith(sendDeviceHeaders: false))
              .then(
                (_) => secondFinished = true,
                onError: (Object _) => secondFinished = true,
              ),
        );
        await tester.pump();

        expect(
          container
              .read(profilesProvider)
              .getProfile(initialProfile.id)
              ?.sendDeviceHeaders,
          isFalse,
        );

        releaseFirst.complete();
        for (
          var i = 0;
          i < 60 &&
              (!firstFinished || !secondFinished || !secondArrived.isCompleted);
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(firstFinished, isTrue);
        expect(secondFinished, isTrue);
        expect(seenHeaders, hasLength(2));
        if (Platform.isWindows) {
          expect(seenHeaders[0][deviceOsHeader], 'Windows');
          expect(
            seenHeaders[0][hwidHeader],
            matches(RegExp(r'^[0-9A-F]{16}$')),
          );
        }
        expect(seenHeaders[1].containsKey(hwidHeader), isFalse);
        expect(seenHeaders[1].containsKey(deviceOsHeader), isFalse);
        expect(
          container
              .read(profilesProvider)
              .getProfile(initialProfile.id)
              ?.sendDeviceHeaders,
          isFalse,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 16));
        throttler.cancel(FunctionTag.logs);
      } finally {
        if (!releaseFirst.isCompleted) {
          releaseFirst.complete();
        }
        HttpOverrides.global = previousHttpOverrides;
      }
    },
  );

  testWidgets(
    'Double-tapping Save in EditProfileView does not fire duplicate updateProfile calls',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final profile = Profile.normal(
        label: 'test',
        url: 'https://example.com/sub',
      );
      globalState.config = previousConfig.copyWith(
        appSetting: previousConfig.appSetting.copyWith(locale: 'ru'),
        profiles: [profile],
      );
      final blocking = _BlockingAppController();
      globalState.appController = blocking;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('ru'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            home: Builder(
              builder: (rootContext) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(rootContext).push(
                        MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                            body: EditProfileView(
                              context: rootContext,
                              profile: profile,
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(hwidRow());
      await tester.tap(hwidRow());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.save));
      await tester.pump(commonDuration);
      await tester.pump();
      expect(blocking.started.isCompleted, isTrue);

      await tester.tap(find.byIcon(Icons.save));
      await tester.pump(commonDuration);
      await tester.pump();

      expect(blocking.updateCalls, 1);
      expect(find.byType(EditProfileView), findsOneWidget);

      blocking.gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileView), findsNothing);
    },
  );
}
