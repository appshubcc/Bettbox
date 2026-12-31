import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'local_ping.dart';
import 'traceroute.dart';

class PingTracePage extends ConsumerStatefulWidget with WallpaperToolsTarget {
  final bool? trace;

  const PingTracePage({super.key, this.trace});

  @override
  ConsumerState<PingTracePage> createState() => _PingTracePageState();
}

class _PingTracePageState extends ConsumerState<PingTracePage>
    with ToolHistoryMixin<PingTracePage> {
  static bool _lastTrace = false;

  @override
  ToolHistoryKey get historyKey => ToolHistoryKey.localPing;

  final _target = TextEditingController();
  final _panels = {
    for (final trace in const [false, true]) trace: GlobalKey<ToolProbeState>(),
  };
  late bool _trace = widget.trace ?? _lastTrace;
  late final _opened = {_trace};
  bool _running = false;

  ToolProbeState? get _panel => _panels[_trace]?.currentState;

  @override
  void initState() {
    super.initState();
    _lastTrace = _trace;
    loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      globalState.appController.updateLocalNetwork(silent: true);
    });
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _updateOptions(
    LocalPingOptions Function(LocalPingOptions options) builder,
  ) {
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) =>
              state.copyWith(localPingOptions: builder(state.localPingOptions)),
        );
  }

  void _select(LocalPingProtocol? protocol) {
    _lastTrace = protocol == null;
    setState(() {
      _trace = _lastTrace;
      _opened.add(_trace);
    });
    if (protocol != null) {
      _updateOptions((options) => options.copyWith(protocol: protocol));
    }
  }

  void _pick(String address, bool dns) {
    if (_running) return;
    _target.text = address;
    _updateOptions(
      (options) => switch (options.protocol) {
        LocalPingProtocol.icmp => options,
        LocalPingProtocol.tcp => options.copyWith(tcpPort: dns ? 53 : 80),
        LocalPingProtocol.udp => options.copyWith(udpPort: 53),
      },
    );
  }

  Future<void> _editPort(LocalPingOptions options) async {
    final value = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.port,
        value: '${options.port}',
        keyboardType: TextInputType.number,
        validator: (value) {
          final port = int.tryParse(value?.trim() ?? '');
          return port == null || port < 1 || port > 65535
              ? appLocalizations.iperfPortInvalid
              : null;
        },
      ),
    );
    final port = int.tryParse(value?.trim() ?? '');
    if (port == null || !mounted) return;
    _updateOptions(
      (options) => options.protocol == LocalPingProtocol.tcp
          ? options.copyWith(tcpPort: port)
          : options.copyWith(udpPort: port),
    );
  }

  Future<void> _start() async {
    final panel = _panel;
    if (_running || panel == null) return;
    final target = _target.text.trim();
    if (target.isEmpty || target.contains(' ')) {
      unawaited(context.showNotifier(appLocalizations.ipLookupInvalid));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _running = true);
    final reached = await panel.start(target);
    if (!mounted) return;
    setState(() => _running = false);
    if (reached) addHistory(target);
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    unawaited(context.showNotifier(appLocalizations.copySuccess));
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(
      appSettingProvider.select((state) => state.localPingOptions),
    );
    final network = ref.watch(localNetworkProvider);
    final panel = _panel;
    return CommonScaffold(
      title: appLocalizations.pingTrace,
      actions: [
        if (panel != null && !_running && panel.hasResult)
          IconButton(
            tooltip: appLocalizations.natCopyResult,
            onPressed: () => _copy(panel.buildReport()),
            icon: const AppIcon(Icons.copy_rounded),
          ),
      ],
      body: ToolPageBody(
        bottom: SizedBox(
          height: 52,
          child: _running
              ? FilledButton.tonal(
                  onPressed: () => panel?.stop(),
                  child: Text(appLocalizations.stop),
                )
              : FilledButton(
                  onPressed: _start,
                  child: Text(
                    panel?.finished ?? false
                        ? appLocalizations.iperfRetest
                        : _trace
                        ? appLocalizations.tracerouteStart
                        : appLocalizations.localPingStart,
                  ),
                ),
        ),
        children: [
          SegmentButtonGroup<LocalPingProtocol?>(
            options: [
              for (final value in LocalPingProtocol.values)
                SegmentOption(value: value, label: value.name.toUpperCase()),
              SegmentOption(
                value: null,
                label: appLocalizations.tracerouteShort,
              ),
            ],
            dense: true,
            selected: _trace ? null : options.protocol,
            enabled: !_running,
            onSelected: _select,
          ),
          const SizedBox(height: 12),
          LocalPingTargetField(
            controller: _target,
            enabled: !_running,
            port: _trace || options.protocol == LocalPingProtocol.icmp
                ? null
                : options.port,
            onEditPort: () => _editPort(options),
            onSubmitted: _start,
          ),
          if (!_trace)
            LocalPingQuickTargets(network: network, onSelected: _pick),
          ToolHistoryBar(
            items: history,
            onSelected: (value) {
              if (_running) return;
              _target.text = value;
            },
            onClear: clearHistory,
          ),
          const SizedBox(height: 12),
          for (final trace in const [false, true])
            if (_opened.contains(trace))
              Visibility(
                key: ValueKey(trace),
                visible: trace == _trace,
                maintainState: true,
                child: trace
                    ? TraceroutePanel(key: _panels[trace])
                    : LocalPingPanel(key: _panels[trace]),
              ),
        ],
      ),
    );
  }
}
