import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/connection/connections.dart';
import 'package:bett_box/views/connection/item.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TrackerInfo _tracker(
  String id, {
  String host = 'example.com',
  String network = 'tcp',
}) {
  return TrackerInfo(
    id: id,
    upload: 128,
    download: 256,
    uploadSpeed: 10,
    downloadSpeed: 20,
    start: DateTime.fromMillisecondsSinceEpoch(1760000000000),
    metadata: Metadata(host: host, network: network, destinationPort: '443'),
    chains: const ['DIRECT'],
    rule: 'MATCH',
    rulePayload: '',
  );
}

class _FakeConnectionsFeed {
  List<TrackerInfo>? nextConnections = const [];
  List<TrackerInfo> nextRequests = const [];
  bool visible = true;
  bool minimized = false;

  ConnectionsDataSource toDataSource() {
    return ConnectionsDataSource(
      getConnectionsSnapshot: () async => nextConnections,
      getRequests: () async => nextRequests,
      startTrackRequests: () {},
      stopTrackRequests: () {},
      closeConnection: (_) {},
      closeConnections: () async {},
      clearRequests: () {},
      isWindowVisible: () async => visible,
      isWindowMinimized: () async => minimized,
    );
  }
}

Future<ProviderContainer> _pumpConnectionsView(
  WidgetTester tester, {
  required _FakeConnectionsFeed feed,
  ProviderContainer? existingContainer,
  bool respectCurrentPage = false,
}) async {
  tester.view.physicalSize = const Size(1024, 768);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container =
      existingContainer ??
      ProviderContainer(
        overrides: [isMobileViewProvider.overrideWith((ref) => false)],
      );
  if (existingContainer == null) {
    addTearDown(container.dispose);
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Builder(
          builder: (context) {
            globalState.measure = Measure.of(context, 1);
            return ConnectionsView(
              respectCurrentPage: respectCurrentPage,
              dataSource: feed.toDataSource(),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return container;
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  setUp(() {
    globalState.isInit = false;
    globalState.backgroundMode.value = false;
    globalState.config = Config(
      themeProps: defaultThemeProps,
      patchClashConfig: const ClashConfig(findProcessMode: FindProcessMode.off),
    );
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: const Size(1024, 768),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    globalState.backgroundMode.value = false;
  });

  testWidgets('resets stale search query across view rebuild', (tester) async {
    final feed = _FakeConnectionsFeed()
      ..nextConnections = [_tracker('c1', host: 'github.com')];
    final container = ProviderContainer(
      overrides: [isMobileViewProvider.overrideWith((ref) => false)],
    );
    addTearDown(container.dispose);
    container.read(connectionsSearchProvider.notifier).value = 'ghost-filter';

    await _pumpConnectionsView(
      tester,
      feed: feed,
      existingContainer: container,
    );

    expect(container.read(connectionsSearchProvider), isEmpty);
    expect(find.byType(TrackerInfoItem), findsOneWidget);
    expect(find.byType(NullStatus), findsNothing);
    await _unmount(tester);
  });

  testWidgets('preserves previous connections when snapshot returns null', (
    tester,
  ) async {
    final feed = _FakeConnectionsFeed()
      ..nextConnections = [_tracker('c1', host: 'keep.example')];
    await _pumpConnectionsView(tester, feed: feed);

    expect(find.byType(TrackerInfoItem), findsOneWidget);

    feed.nextConnections = null;
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.byType(TrackerInfoItem), findsOneWidget);
    expect(find.byType(NullStatus), findsNothing);

    feed.nextConnections = const [];
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.byType(TrackerInfoItem), findsNothing);
    expect(find.byType(NullStatus), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('recovers polling when window becomes visible on resume', (
    tester,
  ) async {
    final feed = _FakeConnectionsFeed()
      ..visible = false
      ..nextConnections = [_tracker('c1', host: 'resumed.example')];
    globalState.backgroundMode.value = true;

    await _pumpConnectionsView(tester, feed: feed);
    expect(find.byType(NullStatus), findsOneWidget);

    feed.visible = true;
    globalState.backgroundMode.value = false;
    await tester.pump();
    await tester.pump();

    expect(find.byType(TrackerInfoItem), findsOneWidget);
    expect(find.byType(NullStatus), findsNothing);
    await _unmount(tester);
  });

  testWidgets('keeps refreshing while desktop lifecycle is inactive', (
    tester,
  ) async {
    final feed = _FakeConnectionsFeed()
      ..nextConnections = [_tracker('c1', host: 'first.example')];
    await _pumpConnectionsView(tester, feed: feed);
    expect(find.byType(TrackerInfoItem), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    feed.nextConnections = [
      _tracker('c1', host: 'first.example'),
      _tracker('c2', host: 'second.example'),
    ];
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.byType(TrackerInfoItem), findsNWidgets(2));
    await _unmount(tester);
  }, skip: !system.isDesktop);

  testWidgets('unblocks scrolling lock after list empties to NullStatus', (
    tester,
  ) async {
    final feed = _FakeConnectionsFeed()
      ..nextConnections = [
        for (var i = 0; i < 15; i++) _tracker('c$i', host: 'host-$i.example'),
      ];
    final container = await _pumpConnectionsView(tester, feed: feed);
    expect(find.byType(CustomScrollView), findsOneWidget);

    final scrollViewElement = tester.element(find.byType(CustomScrollView));
    ScrollStartNotification(
      metrics: FixedScrollMetrics(
        minScrollExtent: 0,
        maxScrollExtent: 500,
        pixels: 0,
        viewportDimension: 300,
        axisDirection: AxisDirection.down,
        devicePixelRatio: 1,
      ),
      context: scrollViewElement,
    ).dispatch(scrollViewElement);

    container.read(connectionsUdpOnlyProvider.notifier).toggle();
    await tester.pump();
    expect(find.byType(NullStatus), findsOneWidget);

    container.read(connectionsUdpOnlyProvider.notifier).toggle();
    feed.nextConnections = [_tracker('recovered', host: 'recovered.example')];
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.byType(TrackerInfoItem), findsOneWidget);
    expect(find.byType(NullStatus), findsNothing);
    await _unmount(tester);
  });
}
