import 'dart:async';
import 'dart:math' as math;

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/scan.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../speed_test.dart';
import 'common.dart';

part 'iperf/cards.dart';
part 'iperf/live.dart';

const iperfDefaultPort = 5201;
const iperfMaxStreams = 128;
const iperfMaxDuration = 3600;
const iperfMaxBandwidth = 100000;

typedef IperfTarget = ({String name, List<String> hosts, int port});

String buildIperfLink({
  required List<String> hosts,
  required int port,
  required String name,
}) => Uri(
  scheme: 'bettbox',
  host: 'iperf',
  queryParameters: {
    'addr': hosts.join(','),
    'port': '$port',
    if (name.isNotEmpty) 'name': name,
  },
).toString();

IperfTarget? parseIperfLink(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null || uri.scheme != 'bettbox' || uri.host != 'iperf') {
    return null;
  }
  final hosts = (uri.queryParameters['addr'] ?? '')
      .split(',')
      .map((host) => host.trim())
      .where((host) => host.isNotEmpty)
      .toList();
  final port = int.tryParse(uri.queryParameters['port'] ?? '') ?? 0;
  if (hosts.isEmpty || port < 1 || port > 65535) return null;
  return (name: uri.queryParameters['name'] ?? '', hosts: hosts, port: port);
}

({String host, int port})? parseIperfAddress(String value) {
  final text = value.trim();
  if (text.isEmpty || text.contains(RegExp(r'[\s/]'))) return null;
  int? parsePort(String raw) {
    final port = int.tryParse(raw);
    return port != null && port > 0 && port <= 65535 ? port : null;
  }

  if (text.startsWith('[')) {
    final end = text.indexOf(']');
    if (end <= 1) return null;
    final host = text.substring(1, end);
    final rest = text.substring(end + 1);
    if (rest.isEmpty) return (host: host, port: iperfDefaultPort);
    if (!rest.startsWith(':')) return null;
    final port = parsePort(rest.substring(1));
    return port == null ? null : (host: host, port: port);
  }
  if (':'.allMatches(text).length == 1) {
    final index = text.indexOf(':');
    final port = parsePort(text.substring(index + 1));
    if (port == null || index == 0) return null;
    return (host: text.substring(0, index), port: port);
  }
  return (host: text, port: iperfDefaultPort);
}

String formatIperfAddress(String host, int port) {
  if (port == iperfDefaultPort) return host;
  return host.contains(':') ? '[$host]:$port' : '$host:$port';
}

String iperfErrorText(String error, {int port = iperfDefaultPort}) {
  if (error.startsWith('server:')) {
    return appLocalizations.iperfErrorServer(error.substring(7));
  }
  return switch (error) {
    'busy' => appLocalizations.iperfErrorBusy,
    'refused' => appLocalizations.iperfErrorRefused,
    'timeout' => appLocalizations.iperfErrorTimeout,
    'udp' => appLocalizations.iperfErrorUdp,
    'protocol' => appLocalizations.iperfErrorProtocol,
    'interrupted' || 'cancelled' => appLocalizations.iperfErrorInterrupted,
    'port-in-use' => appLocalizations.iperfErrorPortInUse(port),
    'listen' => appLocalizations.iperfErrorListen,
    _ => appLocalizations.iperfErrorUnreachable,
  };
}

String iperfDirectionLabel(IperfDirection direction) => switch (direction) {
  IperfDirection.upload => appLocalizations.upload,
  IperfDirection.download => appLocalizations.download,
  IperfDirection.bidir => appLocalizations.iperfBidir,
};

String iperfFlowLabel(IperfRole role, {required bool upload}) =>
    role == IperfRole.server
    ? (upload ? appLocalizations.iperfReceive : appLocalizations.iperfSend)
    : (upload ? appLocalizations.upload : appLocalizations.download);

String _speedText(double bps) =>
    '${formatSpeedValue(bps)} ${formatSpeedUnit(bps)}';

String _bytesText(double bytes) => TrafficValue(value: bytes.round()).show;

String _summaryText(IperfState state) => [
  state.protocol.name.toUpperCase(),
  iperfDirectionLabel(state.direction),
  appLocalizations.iperfStreams(state.parallel),
].join(' · ');

int? _totalRetransmits(IperfState state) {
  final values = [
    state.uploadResult?.retransmits,
    state.downloadResult?.retransmits,
  ].whereType<int>().where((value) => value >= 0);
  return values.isEmpty ? null : values.reduce((a, b) => a + b);
}

String _msText(double value) =>
    value.toStringAsFixed(value < 10 ? 2 : (value < 100 ? 1 : 0));

String _rttText(IperfFlow flow) =>
    '${_msText(flow.rttMean)} ms (${_msText(flow.rttMin)}–${_msText(flow.rttMax)})';

String iperfReport(IperfState state) {
  final lines = <String>[
    'iPerf3 · ${_summaryText(state)}',
    '${appLocalizations.iperfPeer}: ${state.peer}',
  ];
  for (final (upload, flow) in [
    (true, state.uploadResult),
    (false, state.downloadResult),
  ]) {
    if (flow == null) continue;
    lines.add(
      [
        '${iperfFlowLabel(state.role, upload: upload)}: ${_speedText(flow.bitrate)}',
        _bytesText(flow.bytes),
        if (state.protocol == IperfProtocol.tcp && flow.retransmits >= 0)
          '${appLocalizations.iperfRetransmits} ${flow.retransmits}',
        if (state.protocol == IperfProtocol.tcp && flow.hasRtt)
          '${appLocalizations.iperfRtt} ${_rttText(flow)}',
        if (state.protocol == IperfProtocol.udp) ...[
          '${appLocalizations.speedTestJitter} ${flow.jitter.toStringAsFixed(2)} ms',
          '${appLocalizations.speedTestPacketLoss} ${appLocalizations.iperfLostPackets(flow.lost, flow.packets)}',
        ],
      ].join(' · '),
    );
  }
  return lines.join('\n');
}

enum _IperfMode { server, client }

class IperfPage extends ConsumerStatefulWidget with WallpaperToolsTarget {
  const IperfPage({super.key});

  @override
  ConsumerState<IperfPage> createState() => _IperfPageState();
}

class _IperfPageState extends ConsumerState<IperfPage>
    with AppMessageListener, ToolHistoryMixin<IperfPage> {
  static _IperfMode? _lastMode;

  @override
  ToolHistoryKey get historyKey => ToolHistoryKey.iperf;

  late _IperfMode _mode =
      _lastMode ??
      (system.isAndroid && !globalState.isAndroidTV
          ? _IperfMode.client
          : _IperfMode.server);
  final _address = TextEditingController();

  IperfTarget? _scanned;
  String _scannedText = '';
  IperfState? _client;
  bool _testing = false;
  final _clientUpload = <(double, double)>[];
  final _clientDownload = <(double, double)>[];

  IperfServerInfo? _server;
  bool _serverBusy = false;
  String _serverError = '';
  List<String> _addresses = const [];
  String _deviceName = '';
  IperfState? _session;
  final _sessionUpload = <(double, double)>[];
  final _sessionDownload = <(double, double)>[];

  bool get _canScan => system.isAndroid && !globalState.isAndroidTV;

  @override
  void initState() {
    super.initState();
    clashMessage.addListener(this);
    loadHistory();
  }

  @override
  void dispose() {
    clashMessage.removeListener(this);
    _address.dispose();
    if (_testing) clashCore.cancelIperfClient();
    if (_server != null) {
      clashCore.stopIperfServer();
      globalState.appController.holdWakelock(false);
    }
    super.dispose();
  }

  void _append(
    IperfState state,
    List<(double, double)> upload,
    List<(double, double)> download,
  ) {
    if (state.phase != IperfPhase.running ||
        state.duration <= 0 ||
        state.elapsed <= 0) {
      return;
    }
    final x = (state.elapsed / state.duration).clamp(0.0, 1.0);
    if (state.hasUpload) upload.add((x, state.upload));
    if (state.hasDownload) download.add((x, state.download));
  }

  @override
  void onIperf(IperfState state) {
    if (!mounted) return;
    if (state.role == IperfRole.server) {
      final current = _session;
      if (_server == null ||
          (current != null && state.session < current.session)) {
        return;
      }
      setState(() {
        if (current == null || current.session != state.session) {
          _sessionUpload.clear();
          _sessionDownload.clear();
        }
        _session = state;
        _append(state, _sessionUpload, _sessionDownload);
      });
      return;
    }
    if (!_testing) return;
    setState(() {
      _client = state;
      _append(state, _clientUpload, _clientDownload);
    });
  }

  void _updateOptions(IperfOptions Function(IperfOptions options) builder) {
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(iperfOptions: builder(state.iperfOptions)),
        );
  }

  void _applyTarget(IperfTarget target) {
    _scanned = target;
    _scannedText = formatIperfAddress(target.hosts.first, target.port);
    _address.text = _scannedText;
  }

  Future<void> _scan() async {
    final value = await BaseNavigator.push<String>(
      context,
      ScanPage(accept: (_) => true),
    );
    if (!mounted || value == null) return;
    final target = parseIperfLink(value);
    if (target == null) {
      unawaited(context.showNotifier(appLocalizations.iperfScanInvalid));
      return;
    }
    setState(() => _applyTarget(target));
    await _start();
  }

  Future<void> _start() async {
    if (_testing) return;
    final link = parseIperfLink(_address.text);
    if (link != null) setState(() => _applyTarget(link));
    final text = _address.text.trim();
    final scanned = _scanned;
    final List<String> hosts;
    final int port;
    if (scanned != null && text == _scannedText) {
      hosts = scanned.hosts;
      port = scanned.port;
    } else {
      final address = parseIperfAddress(text);
      if (address == null) {
        unawaited(
          context.showNotifier(
            text.isEmpty
                ? appLocalizations.iperfAddressRequired
                : appLocalizations.ipLookupInvalid,
          ),
        );
        return;
      }
      hosts = [address.host];
      port = address.port;
    }
    FocusScope.of(context).unfocus();
    final options = ref.read(
      appSettingProvider.select((state) => state.iperfOptions),
    );
    setState(() {
      _testing = true;
      _clientUpload.clear();
      _clientDownload.clear();
      _client = IperfState(
        protocol: options.protocol,
        direction: options.direction,
        parallel: options.parallel,
        duration: options.duration.toDouble(),
      );
    });
    IperfState? result;
    try {
      result = await clashCore.startIperfClient(
        hosts: hosts,
        port: port,
        options: options,
      );
    } catch (_) {
      result = const IperfState(phase: IperfPhase.done, error: 'unreachable');
    }
    if (!mounted) return;
    if (result != null && result.error.isEmpty && result.peer.isNotEmpty) {
      addHistory(
        scanned != null && text == _scannedText
            ? _scannedText
            : formatIperfAddress(result.peer, port),
      );
    }
    setState(() {
      _testing = false;
      _client = result?.error == 'cancelled' ? null : result;
    });
  }

  Future<void> _stop() async {
    await clashCore.cancelIperfClient();
  }

  Future<void> _editPort(int port) async {
    final value = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.iperfPort,
        value: '$port',
        resetValue: '$iperfDefaultPort',
        keyboardType: TextInputType.number,
        validator: (value) {
          final port = int.tryParse(value?.trim() ?? '');
          return port == null || port < 1 || port > 65535
              ? appLocalizations.iperfPortInvalid
              : null;
        },
      ),
    );
    final next = int.tryParse(value?.trim() ?? '');
    if (next == null || !mounted) return;
    _updateOptions((options) => options.copyWith(serverPort: next));
  }

  Future<void> _startServer() async {
    if (_serverBusy) return;
    final port = ref.read(
      appSettingProvider.select((state) => state.iperfOptions.serverPort),
    );
    setState(() {
      _serverBusy = true;
      _serverError = '';
    });
    IperfServerInfo info;
    try {
      info = await clashCore.startIperfServer(port);
    } catch (_) {
      info = const IperfServerInfo(error: 'listen');
    }
    final addresses = await utils.getLanAddresses();
    final name = await system.deviceName;
    if (!mounted) {
      if (info.error.isEmpty) unawaited(clashCore.stopIperfServer());
      return;
    }
    if (info.error.isNotEmpty) {
      setState(() {
        _serverBusy = false;
        _serverError = iperfErrorText(info.error, port: port);
      });
      return;
    }
    unawaited(globalState.appController.holdWakelock(true));
    setState(() {
      _serverBusy = false;
      _server = info;
      _addresses = addresses;
      _deviceName = name;
      _session = null;
      _sessionUpload.clear();
      _sessionDownload.clear();
    });
  }

  Future<void> _stopServer() async {
    if (_serverBusy) return;
    setState(() => _serverBusy = true);
    try {
      await clashCore.stopIperfServer();
    } catch (_) {}
    unawaited(globalState.appController.holdWakelock(false));
    if (!mounted) return;
    setState(() {
      _serverBusy = false;
      _server = null;
    });
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    context.showNotifier(appLocalizations.copySuccess);
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(
      appSettingProvider.select((state) => state.iperfOptions),
    );
    final isServer = _mode == _IperfMode.server;
    final report = isServer ? _session : _client;
    return CommonScaffold(
      title: appLocalizations.iperfTest,
      actions: [
        if (report != null && report.hasResult)
          IconButton(
            tooltip: appLocalizations.natCopyResult,
            onPressed: () => _copy(iperfReport(report)),
            icon: const AppIcon(Icons.copy_rounded),
          ),
      ],
      body: ToolPageBody(
        bottom: SizedBox(
          height: 52,
          child: isServer ? _buildServerButton() : _buildClientButton(),
        ),
        children: [
          SegmentButtonGroup<_IperfMode>(
            options: [
              for (final mode in _IperfMode.values)
                SegmentOption(
                  value: mode,
                  label: switch (mode) {
                    _IperfMode.server => appLocalizations.iperfServer,
                    _IperfMode.client => appLocalizations.iperfClient,
                  },
                ),
            ],
            selected: _mode,
            enabled: !_testing,
            onSelected: (mode) => setState(() {
              _mode = mode;
              _lastMode = mode;
            }),
          ),
          const SizedBox(height: 12),
          ...isServer ? _buildServer(options) : _buildClient(options),
        ],
      ),
    );
  }

  Widget _buildClientButton() {
    if (_testing) {
      return FilledButton.tonal(
        onPressed: _stop,
        child: Text(appLocalizations.stop),
      );
    }
    return FilledButton(
      onPressed: _start,
      child: Text(
        (_client?.isDone ?? false)
            ? appLocalizations.iperfRetest
            : appLocalizations.iperfStart,
      ),
    );
  }

  Widget _buildServerButton() {
    final running = _server != null;
    final onPressed = _serverBusy
        ? null
        : running
        ? _stopServer
        : _startServer;
    final label = Text(
      running
          ? appLocalizations.iperfServerStop
          : appLocalizations.iperfServerStart,
    );
    return running
        ? FilledButton.tonal(onPressed: onPressed, child: label)
        : FilledButton(onPressed: onPressed, child: label);
  }

  List<Widget> _buildClient(IperfOptions options) {
    final client = _client;
    final scanned = _scanned;
    return [
      _AddressField(
        controller: _address,
        enabled: !_testing,
        onSubmitted: _start,
        onScan: _canScan && !_testing ? _scan : null,
      ),
      ValueListenableBuilder(
        valueListenable: _address,
        builder: (context, value, _) {
          final show =
              scanned != null &&
              scanned.name.isNotEmpty &&
              value.text.trim() == _scannedText;
          return AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: show
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _ScannedChip(
                        label: appLocalizations.iperfScanned(scanned.name),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          );
        },
      ),
      ToolHistoryBar(
        items: history,
        onSelected: (value) {
          if (_testing) return;
          _address.text = value;
        },
        onClear: clearHistory,
      ),
      const SizedBox(height: 12),
      _OptionsCard(
        options: options,
        enabled: !_testing,
        onChanged: _updateOptions,
      ),
      const SizedBox(height: 12),
      _LiveCard(
        state: client,
        idleText: appLocalizations.iperfReady,
        upload: _clientUpload,
        download: _clientDownload,
      ),
      if (client != null && client.hasResult) ..._buildResult(client),
    ];
  }

  List<Widget> _buildServer(IperfOptions options) {
    final server = _server;
    final session = _session;
    final colorScheme = context.colorScheme;
    return [
      _ServerCard(
        running: server != null,
        busy: _serverBusy,
        port: server?.port ?? options.serverPort,
        session: session,
        error: _serverError,
        onEditPort: server == null && !_serverBusy
            ? () => _editPort(options.serverPort)
            : null,
      ),
      if (session != null) ...[
        const SizedBox(height: 12),
        _LiveCard(
          state: session,
          idleText: appLocalizations.iperfWaiting,
          upload: _sessionUpload,
          download: _sessionDownload,
        ),
        if (session.hasResult) ..._buildResult(session),
      ],
      if (server != null) ...[
        const SizedBox(height: 12),
        _ConnectCard(
          addresses: _addresses,
          port: server.port,
          name: _deviceName,
          onCopy: _copy,
        ),
      ],
      const SizedBox(height: 12),
      ToolNote(
        icon: Icons.info_outline_rounded,
        text: appLocalizations.iperfServerTip,
      ),
      if (system.isDesktop) ...[
        const SizedBox(height: 8),
        ToolNote(
          icon: Icons.shield_outlined,
          text: appLocalizations.iperfFirewallTip,
        ),
      ],
      if (server != null && !server.udp) ...[
        const SizedBox(height: 8),
        ToolNote(
          icon: Icons.warning_amber_rounded,
          text: appLocalizations.iperfUdpUnavailable,
          color: colorScheme.tertiary,
        ),
      ],
    ];
  }

  List<Widget> _buildResult(IperfState state) => [
    const SizedBox(height: 12),
    _ResultRings(state: state),
    const SizedBox(height: 12),
    _ResultGrid(state: state),
  ];
}

@visibleForTesting
Widget buildIperfPreviewForTesting({
  required IperfState state,
  List<(double, double)> upload = const [],
  List<(double, double)> download = const [],
  IperfOptions options = const IperfOptions(),
  List<String> addresses = const [],
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    if (addresses.isNotEmpty) ...[
      _ServerCard(
        running: true,
        busy: false,
        port: iperfDefaultPort,
        session: state,
        error: '',
        onEditPort: null,
      ),
      const SizedBox(height: 12),
    ] else ...[
      _OptionsCard(options: options, enabled: true, onChanged: (_) {}),
      const SizedBox(height: 12),
    ],
    _LiveCard(state: state, idleText: '', upload: upload, download: download),
    if (state.hasResult) ...[
      const SizedBox(height: 12),
      _ResultRings(state: state),
      const SizedBox(height: 12),
      _ResultGrid(state: state),
    ],
    if (addresses.isNotEmpty) ...[
      const SizedBox(height: 12),
      _ConnectCard(
        addresses: addresses,
        port: iperfDefaultPort,
        name: 'MacBook',
        onCopy: (_) {},
      ),
    ],
  ],
);
