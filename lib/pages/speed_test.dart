import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:material_ui/material_ui.dart';

import '../views/proxies/card.dart' show ProxyDelayText, proxyIconProvider;
import 'toolbox/common.dart';

part 'speed_test/hero.dart';
part 'speed_test/gauge.dart';
part 'speed_test/tiles.dart';
part 'speed_test/chart.dart';
part 'speed_test/settings.dart';
part 'speed_test/outbound_picker.dart';
part 'speed_test/history.dart';

const _gaugeMarks = [0.0, 5.0, 10.0, 50.0, 100.0, 250.0, 500.0, 750.0, 1000.0];
const _durations = [5, 10, 15, 20];

String formatSpeedValue(double bps) {
  final mbps = bps / 1e6;
  if (mbps >= 1000) return (mbps / 1000).toStringAsFixed(2);
  return mbps.toStringAsFixed(1);
}

String formatSpeedUnit(double bps) => bps / 1e6 >= 1000 ? 'Gbps' : 'Mbps';

String _formatMs(double value) => value.round().toString();

String _providerName(SpeedTestProvider provider) => switch (provider) {
  SpeedTestProvider.apple => 'Apple',
  SpeedTestProvider.cloudflare => 'Cloudflare',
  SpeedTestProvider.speedtest => 'Speedtest',
};

String _phaseLabel(SpeedTestPhase phase) => switch (phase) {
  SpeedTestPhase.connecting => appLocalizations.speedTestConnecting,
  SpeedTestPhase.latency => appLocalizations.delay,
  SpeedTestPhase.download => appLocalizations.download,
  SpeedTestPhase.upload => appLocalizations.upload,
  SpeedTestPhase.done => appLocalizations.download,
};

double _speedTestHeroScale({required double width, double? availableHeight}) {
  if (width < 480) return 1.0;
  final widthProgress = ((width - 480.0) / 360.0).clamp(0.0, 1.0);
  final heightProgress =
      availableHeight != null && availableHeight.isFinite && availableHeight > 0
      ? ((availableHeight - 436.0) / 200.0).clamp(0.0, 1.0)
      : widthProgress;
  final progress = min(widthProgress, heightProgress);
  return (1.0 + progress * 0.20).clamp(1.0, 1.20);
}

String _loadedLatencyText(SpeedTestState state) {
  final parts = [
    if (state.downloadLatency > 0) '↓${_formatMs(state.downloadLatency)}',
    if (state.uploadLatency > 0) '↑${_formatMs(state.uploadLatency)}',
  ];
  return '${parts.join(' ')} ms';
}

String _serverText(SpeedTestServer? server, [SpeedTestProvider? provider]) {
  if (server == null) return '';
  final providerName = provider != null ? _providerName(provider) : '';
  final country = server.country;
  return [
    if (RegExp(r'^[A-Z]{2}$').hasMatch(country) && country != 'XX')
      '${utils.countryCodeToEmoji(country)} $country'
    else if (country.length > 2)
      country,
    if (server.city.isNotEmpty) server.city,
    if (server.colo.isNotEmpty) server.colo,
    if (server.sponsor.isNotEmpty) server.sponsor,
    if (providerName.isNotEmpty) providerName,
  ].join(' · ');
}

double speedGaugeFraction(double bps) {
  final mbps = bps / 1e6;
  if (mbps <= 0) return 0;
  final segments = _gaugeMarks.length - 1;
  for (var i = 0; i < segments; i++) {
    final low = _gaugeMarks[i];
    final high = _gaugeMarks[i + 1];
    if (mbps <= high) return (i + (mbps - low) / (high - low)) / segments;
  }
  return 1;
}

({double peak, double avg}) _computeSeriesStats(List<(double, double)> points) {
  if (points.isEmpty) return (peak: 0.0, avg: 0.0);
  var peak = 0.0;
  var sum = 0.0;
  for (var i = 0; i < points.length; i++) {
    final v = points[i].$2;
    if (v > peak) peak = v;
    sum += v;
  }
  return (peak: peak, avg: sum / points.length);
}

List<(double, double)> smoothThroughputPoints(
  List<(double, double)> points, {
  int maxPoints = 40,
}) {
  final len = points.length;
  if (len < 2) return const [];

  final firstX = points.first.$1.clamp(0.0, 1.0);
  final lastX = points.last.$1.clamp(0.0, 1.0);
  final span = lastX - firstX;
  if (span <= 1e-6) return const [];

  final sampled = <(double, double)>[];
  if (len <= maxPoints) {
    final minStep = span * 0.012;
    sampled.add((firstX, max(0.0, points.first.$2)));
    for (var i = 1; i < len - 1; i++) {
      final x = points[i].$1.clamp(0.0, 1.0);
      final y = max(0.0, points[i].$2);
      if (x - sampled.last.$1 < minStep || x >= lastX - 1e-6) continue;
      sampled.add((x, y));
    }
    if (lastX > sampled.last.$1 + 1e-6) {
      sampled.add((lastX, max(0.0, points.last.$2)));
    } else {
      sampled[sampled.length - 1] = (lastX, max(0.0, points.last.$2));
    }
  } else {
    final bucketCount = max(2, maxPoints - 2);
    final sumX = List<double>.filled(bucketCount, 0.0);
    final sumY = List<double>.filled(bucketCount, 0.0);
    final counts = List<int>.filled(bucketCount, 0);

    for (var i = 1; i < len - 1; i++) {
      final x = points[i].$1.clamp(0.0, 1.0);
      final y = max(0.0, points[i].$2);
      final norm = ((x - firstX) / span).clamp(0.0, 0.999999);
      final bucket = (norm * bucketCount).floor();
      sumX[bucket] += x;
      sumY[bucket] += y;
      counts[bucket]++;
    }

    sampled.add((firstX, max(0.0, points.first.$2)));
    for (var i = 0; i < bucketCount; i++) {
      final count = counts[i];
      if (count == 0) continue;
      final bx = sumX[i] / count;
      if (bx <= sampled.last.$1 + 1e-6 || bx >= lastX - 1e-6) continue;
      sampled.add((bx, sumY[i] / count));
    }
    if (lastX > sampled.last.$1 + 1e-6) {
      sampled.add((lastX, max(0.0, points.last.$2)));
    } else {
      sampled[sampled.length - 1] = (lastX, max(0.0, points.last.$2));
    }
  }

  final n = sampled.length;
  if (n < 3) return sampled;

  final smoothed = List<(double, double)>.filled(n, (0.0, 0.0));
  smoothed[0] = sampled[0];
  smoothed[n - 1] = sampled[n - 1];
  for (var i = 1; i < n - 1; i++) {
    final y =
        sampled[i - 1].$2 * 0.2 + sampled[i].$2 * 0.6 + sampled[i + 1].$2 * 0.2;
    smoothed[i] = (sampled[i].$1, max(0.0, y));
  }
  return smoothed;
}

void showSpeedTest(BuildContext context, {String initialProxy = ''}) {
  if (globalState.appState.viewMode != ViewMode.mobile) {
    BaseNavigator.push(context, SpeedTestPage(initialProxy: initialProxy));
    return;
  }
  showSheet<void>(
    context: context,
    props: const SheetProps(initialFraction: 0.86),
    builder: (_, type) => SpeedTestPage(initialProxy: initialProxy, type: type),
  );
}

class SpeedTestPage extends ConsumerStatefulWidget with WallpaperToolsTarget {
  final String initialProxy;
  final SheetType type;

  const SpeedTestPage({
    super.key,
    this.initialProxy = '',
    this.type = SheetType.page,
  });

  @override
  ConsumerState<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends ConsumerState<SpeedTestPage>
    with AppMessageListener, TickerProviderStateMixin {
  late final AnimationController _intro;
  late final Animation<double> _introSweep;
  late final AnimationController _spinner;
  late final VoidCallback _cancelIntro;
  SpeedTestSettings _settings = const SpeedTestSettings();
  late String _proxy = widget.initialProxy;
  SpeedTestState? _state;
  SpeedTestState? _probe;
  bool _probing = false;
  int _probeSerial = 0;
  bool _testing = false;
  List<SpeedTestRecord> _records = [];
  List<(double, double)> _downloadPoints = const [];
  List<(double, double)> _uploadPoints = const [];

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _introSweep = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 38,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 12),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50,
      ),
    ]).animate(_intro);
    _spinner = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    clashMessage.addListener(this);
    _intro.addStatusListener((_) {
      if (mounted) setState(() {});
    });
    _cancelIntro = whenRouteEntered(context, () {
      if (!_testing) _intro.forward();
    });
    _load();
  }

  @override
  void dispose() {
    clashMessage.removeListener(this);
    if (_testing || _probing) {
      clashCore.cancelSpeedTest();
    }
    _cancelIntro();
    _intro.dispose();
    _spinner.dispose();
    super.dispose();
  }

  bool get _introRunning => _intro.isAnimating;

  Future<void> _load() async {
    final data = await speedTestStore.load();
    if (!mounted) return;
    setState(() {
      _settings = data.settings.normalized;
      _records = data.records;
    });
    unawaited(_runProbe());
  }

  List<Group> _groups() => ref.read(currentGroupsStateProvider).value;

  String _effectiveProxy(List<Group> groups) {
    if (_proxy.isEmpty || _proxy == 'DIRECT') return _proxy;
    final exists = groups.any(
      (group) =>
          group.name == _proxy ||
          group.all.any((proxy) => proxy.name == _proxy),
    );
    return exists ? _proxy : '';
  }

  String _requestProxy() {
    final isStart = ref.read(runTimeProvider) != null;
    return isStart ? _effectiveProxy(_groups()) : '';
  }

  Future<String?> _resolveSystemDnsFallback() async {
    try {
      final addresses = await InternetAddress.lookup('mensura.cdn-apple.com')
          .timeout(const Duration(seconds: 3));
      for (final addr in addresses) {
        if (utils.classifyIp(addr.address) == IpCategory.public) {
          return addr.address;
        }
      }
    } catch (_) {}
    try {
      final response = await request
          .getTextResponseForUrl(
            'https://223.5.5.5/resolve?name=mensura.cdn-apple.com&type=A',
          )
          .timeout(const Duration(seconds: 5));
      final body = response.data;
      final json = body is Map
          ? body as Map<String, dynamic>
          : (body is String ? jsonDecode(body) as Map<String, dynamic> : null);
      final answers = json?['Answer'];
      if (answers is List) {
        for (final item in answers) {
          final data = item is Map ? item['data']?.toString() ?? '' : '';
          if (utils.classifyIp(data) == IpCategory.public) {
            return data;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<SpeedTestState?> _refineAppleServer(SpeedTestState? state) async {
    if (state == null || state.provider != SpeedTestProvider.apple) {
      return state;
    }
    final server = state.server;
    if (server == null) return state;
    final proxy = _requestProxy();
    if (!_settings.useSystemDns && proxy.isNotEmpty && proxy != 'DIRECT') {
      return state;
    }

    var ip = server.ip;
    if ((ip.isEmpty || utils.classifyIp(ip) != IpCategory.public) &&
        _settings.useSystemDns) {
      final resolved = await _resolveSystemDnsFallback();
      if (resolved != null && resolved.isNotEmpty) {
        ip = resolved;
      }
    }
    if (ip.isEmpty || utils.classifyIp(ip) != IpCategory.public) {
      return state;
    }

    final res = await request.queryIpDetail(ip);
    final ipInfo = res.data;
    if (ipInfo == null) {
      return state;
    }

    final country = ipInfo.countryCode;
    final city = ipInfo.city?.isNotEmpty == true
        ? ipInfo.city!
        : (ipInfo.province ?? '');
    return state.copyWith(
      server: server.copyWith(
        ip: ip,
        country: country.isNotEmpty ? country : server.country,
        city: city.isNotEmpty ? city : server.city,
        colo: country == 'CN' ? '' : server.colo,
      ),
    );
  }

  Future<void> _runProbe() async {
    if (_testing) return;
    final serial = ++_probeSerial;
    setState(() {
      _probing = true;
      _probe = null;
    });
    SpeedTestState? refined;
    try {
      final result = await clashCore.probeSpeedTest(
        settings: _settings,
        proxy: _requestProxy(),
      );
      if (!mounted || serial != _probeSerial) return;
      refined = await _refineAppleServer(result);
    } catch (_) {
      refined = SpeedTestState(
        provider: _settings.provider,
        error: 'unavailable',
      );
    }
    if (!mounted || serial != _probeSerial) return;
    setState(() {
      _probing = false;
      _probe = refined;
    });
  }

  @override
  void onSpeedTest(SpeedTestState state) {
    if (!_testing || !mounted) return;
    setState(() {
      _state = state.copyWith(
        exitInfo: _probe?.exitInfo,
        server: _probe?.server ?? state.server,
      );
      final point = (state.progress, state.speed);
      if (state.phase == SpeedTestPhase.download) {
        if (_downloadPoints.isEmpty || _downloadPoints.last != point) {
          _downloadPoints = [..._downloadPoints, point];
        }
      } else if (state.phase == SpeedTestPhase.upload) {
        if (_uploadPoints.isEmpty || _uploadPoints.last != point) {
          _uploadPoints = [..._uploadPoints, point];
        }
      }
    });
    _syncSpinner(state);
  }

  void _syncSpinner(SpeedTestState? state) {
    final spinning =
        state != null &&
        state.isRunning &&
        state.phase != SpeedTestPhase.download &&
        state.phase != SpeedTestPhase.upload;
    if (spinning && !_spinner.isAnimating) {
      _spinner.repeat(reverse: true);
    } else if (!spinning && _spinner.isAnimating) {
      _spinner.stop();
    }
  }

  void _updateSettings(SpeedTestSettings settings) {
    final reprobe =
        settings.provider != _settings.provider ||
        settings.useSystemDns != _settings.useSystemDns ||
        settings.server != _settings.server;
    setState(() {
      _settings = settings;
      _state = null;
    });
    speedTestStore.saveSettings(settings);
    if (reprobe) _runProbe();
  }

  Future<void> _start() async {
    if (_testing || _introRunning) return;
    if (await utils.isCellularNetwork()) {
      final res = await globalState.showMessage(
        message: TextSpan(text: appLocalizations.speedTestMobileDataTip),
        confirmText: appLocalizations.speedTestStart,
      );
      if (res != true || !mounted) return;
    }
    final isStart = ref.read(runTimeProvider) != null;
    final proxy = _requestProxy();
    final settings = _settings;
    final exitInfo = _probe?.exitInfo;
    final initial = SpeedTestState(
      provider: settings.provider,
      direct: !isStart,
      outbound: _probe?.outbound,
      server: _probe?.server,
      exitInfo: exitInfo,
    );
    _probeSerial++;
    setState(() {
      _testing = true;
      _probing = false;
      _state = initial;
      _downloadPoints = const [];
      _uploadPoints = const [];
    });
    _syncSpinner(initial);
    final result = await clashCore.startSpeedTest(
      settings: settings,
      proxy: proxy,
    );
    if (!mounted) return;
    final finalState = (result ?? (_state ?? initial)).copyWith(
      error: result == null ? 'unavailable' : result.error,
      exitInfo: exitInfo,
      server: _probe?.server ?? result?.server,
    );
    final refined = await _refineAppleServer(finalState) ?? finalState;
    if (!mounted) return;
    setState(() {
      _testing = false;
      _state = refined;
      _probe = refined;
    });
    _syncSpinner(refined);
    if (refined.phase != SpeedTestPhase.done || refined.error.isNotEmpty) {
      return;
    }
    final data = await speedTestStore.addRecord(
      SpeedTestRecord(
        time: DateTime.now().millisecondsSinceEpoch,
        proxy: proxy,
        result: refined,
      ),
    );
    if (!mounted) return;
    setState(() => _records = data.records);
  }

  Future<void> _selectOutbound() async {
    if (_testing) return;
    final groups = _groups();
    final result = await globalState.showAdaptiveSheet<String>(
      child: _OutboundPicker(selected: _effectiveProxy(groups), groups: groups),
    );
    if (result == null || !mounted || result == _proxy) return;
    setState(() {
      _proxy = result;
      _state = null;
    });
    unawaited(_runProbe());
  }

  Future<void> _openSettings() async {
    if (_testing) return;
    final result = await globalState.showCommonDialog<SpeedTestSettings>(
      child: _SettingsDialog(settings: _settings, proxy: _requestProxy()),
    );
    if (result == null || !mounted || result == _settings) return;
    _updateSettings(result);
  }

  Future<bool> _clearHistory() async {
    final res = await globalState.showMessage(
      message: TextSpan(text: appLocalizations.speedTestClearHistoryTip),
      confirmText: appLocalizations.clear,
    );
    if (res != true) return false;
    final data = await speedTestStore.clearRecords();
    if (mounted) setState(() => _records = data.records);
    return true;
  }

  Future<void> _openHistory() async {
    await showSheet<void>(
      context: context,
      props: const SheetProps(maxWidth: 420),
      builder: (_, type) =>
          _HistorySheet(type: type, records: _records, onClear: _clearHistory),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isStart = ref.watch(runTimeProvider.select((state) => state != null));
    final groups = ref.watch(
      currentGroupsStateProvider.select((state) => state.value),
    );
    ref.listen(runTimeProvider.select((state) => state != null), (_, _) {
      if (!_testing) _runProbe();
    });
    final proxy = _effectiveProxy(groups);
    final state = _state;
    final error = (state ?? _probe)?.error ?? '';
    final showError = error.isNotEmpty && error != 'cancelled';
    final current = state?.error == 'cancelled' ? null : state;

    final outbound = _OutboundCard(
      isStart: isStart,
      proxy: proxy,
      state: current ?? _probe,
      provider: _settings.provider,
      probing: _probing,
      enabled: !_testing && isStart,
      isError: showError,
      onTap: _selectOutbound,
      onShowExitInfo: _exitInfoAction(current ?? _probe),
    );
    final chart = _downloadPoints.isEmpty && _uploadPoints.isEmpty
        ? null
        : _ChartCard(
            download: _downloadPoints,
            upload: _uploadPoints,
            state: current,
          );
    final credit = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ToolNote(
        icon: Icons.info_outline_rounded,
        text: appLocalizations.speedTestCredit,
        color: context.colorScheme.tertiary,
      ),
    );

    final actions = <Widget>[
      _ProviderSelector(
        value: _settings.provider,
        enabled: !_testing,
        onChanged: (provider) {
          if (_testing) return;
          _updateSettings(_settings.copyWith(provider: provider));
        },
      ),
      if (widget.type == SheetType.page) ...[
        IconButton(
          tooltip: appLocalizations.speedTestHistory,
          onPressed: _openHistory,
          icon: const AppIcon(Icons.history_rounded),
        ),
        IconButton(
          tooltip: appLocalizations.speedTestSettings,
          onPressed: _testing ? null : _openSettings,
          icon: const AppIcon(Icons.settings_outlined),
        ),
      ] else
        CommonPopupBox(
          targetBuilder: (open) => IconButton(
            tooltip: appLocalizations.more,
            onPressed: () => open(offset: const Offset(0, 20)),
            icon: const AppIcon(Icons.more_vert),
          ),
          popup: CommonPopupMenu(
            items: [
              PopupMenuItemData(
                icon: Icons.history_rounded,
                label: appLocalizations.speedTestHistory,
                onPressed: _openHistory,
              ),
              PopupMenuItemData(
                icon: Icons.settings_outlined,
                label: appLocalizations.speedTestSettings,
                onPressed: _testing ? null : _openSettings,
              ),
            ],
          ),
        ),
    ];
    final body = LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        final availableHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : null;
        final heroWidth = wide
            ? (min(constraints.maxWidth - 48, 1160.0) - 20) * 11 / 20 - 40
            : constraints.maxWidth - 72;
        final scale = _speedTestHeroScale(
          width: heroWidth,
          availableHeight: availableHeight,
        );
        final hero = _HeroPanel(
          settings: _settings,
          state: current,
          introSweep: _introSweep,
          spinner: _spinner,
          introRunning: _introRunning,
          probing: _probing,
          testing: _testing,
          scale: scale,
          onStart: _start,
          onStop: clashCore.cancelSpeedTest,
          onMultiThreadChanged: _testing || _introRunning
              ? null
              : (value) {
                  _updateSettings(_settings.copyWith(multiThread: value));
                  globalState.showNotifier(
                    '${appLocalizations.speedTestConnections}: ${value ? appLocalizations.speedTestMultiThread : appLocalizations.speedTestSingleThread}',
                  );
                },
        );
        final heroSurface = ToolSurface(
          padding: EdgeInsets.symmetric(
            horizontal: (20 * scale).roundToDouble(),
            vertical: (18 * scale).roundToDouble(),
          ),
          child: hero,
        );
        if (wide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 11,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [heroSurface],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 9,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          outbound,
                          if (chart != null) ...[
                            const SizedBox(height: 12),
                            chart,
                          ],
                          const SizedBox(height: 16),
                          credit,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            outbound,
            const SizedBox(height: 12),
            heroSurface,
            if (chart != null) ...[const SizedBox(height: 12), chart],
            const SizedBox(height: 16),
            credit,
          ],
        );
      },
    );
    if (widget.type != SheetType.page) {
      return AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.speedTest,
        actions: actions,
        body: body,
      );
    }
    return CommonScaffold(
      title: appLocalizations.speedTest,
      actions: actions,
      body: body,
    );
  }

  bool _preferDomesticIp(SpeedTestState? state) {
    if (state == null) return false;
    if (!Intl.getCurrentLocale().toLowerCase().startsWith('zh')) return false;
    final direct =
        state.direct ||
        ref.read(runTimeProvider) == null ||
        state.outbound?.chains.lastOrNull == 'DIRECT';
    return direct || state.server?.country.toUpperCase() == 'CN';
  }

  Future<void> _showDomesticIp(IpInfo? fallback) async {
    final res = await globalState.appController.safeRun(
      () => request.checkIpDomestic(timeout: const Duration(seconds: 6)),
      needLoading: true,
    );
    if (!mounted) return;
    final info = res?.data ?? fallback;
    if (info == null || info.ip.isEmpty) return;
    unawaited(showIpDetailDialog(context, info.ip, preloaded: info));
  }

  VoidCallback? _exitInfoAction(SpeedTestState? state) {
    final data = state?.exitInfo;
    final info = data == null ? null : IpInfo.fromJson(data);
    if (_preferDomesticIp(state)) return () => _showDomesticIp(info);
    if (info == null || info.ip.isEmpty) return null;
    return () => showIpDetailDialog(context, info.ip, preloaded: info);
  }
}
