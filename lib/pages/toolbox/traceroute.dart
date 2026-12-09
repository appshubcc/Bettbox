import 'dart:async';

import 'package:bett_box/clash/clash.dart';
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

String _lossText(double loss) =>
    (loss * 100).toStringAsFixed(loss == 0 || loss >= 0.1 ? 0 : 1);

String _subtitle(TracerouteState state) => [
  state.address.isEmpty || state.address == state.target
      ? state.target
      : '${state.target} (${state.address})',
  'ICMP',
].join(' · ');

String _geoText(IpInfo info) {
  final place = <String>[];
  for (final item in [info.country, info.province, info.city]) {
    if (item != null && item.isNotEmpty && !place.contains(item)) {
      place.add(item);
    }
  }
  final org = info.isp ?? info.asName ?? '';
  return [
    if (place.isNotEmpty) place.join(' '),
    if (info.asn case final asn? when asn.isNotEmpty) asn,
    if (org.isNotEmpty) org,
  ].join(' · ');
}

String _tracerouteReport(TracerouteState state) {
  final lines = <String>['Traceroute ${_subtitle(state)}'];
  for (final hop in state.hops) {
    final addrs = hop.addrs.isEmpty ? '*' : hop.addrs.join(', ');
    if (hop.received == 0) {
      lines.add(
        [
          '${hop.ttl}. $addrs',
          if (hop.unreachable) appLocalizations.localPingUnreachable,
          appLocalizations.tracerouteNoReply,
        ].join('  '),
      );
      continue;
    }
    lines.add(
      [
        '${hop.ttl}. $addrs',
        if (hop.unreachable) appLocalizations.localPingUnreachable,
        '${appLocalizations.speedTestPacketLoss} ${_lossText(hop.loss)}%',
        '${appLocalizations.localPingAverage} ${formatPingMillis(hop.avg)} ms',
        if (hop.received > 1)
          '${formatPingMillis(hop.best)} / ${formatPingMillis(hop.worst)} ms',
      ].join('  '),
    );
  }
  lines.add('');
  lines.add(
    state.reached > 0
        ? appLocalizations.tracerouteReached(state.reached)
        : appLocalizations.tracerouteNotReached,
  );
  return lines.join('\n');
}

class TraceroutePage extends ConsumerStatefulWidget with WallpaperToolsTarget {
  const TraceroutePage({super.key});

  @override
  ConsumerState<TraceroutePage> createState() => _TraceroutePageState();
}

class _TraceroutePageState extends ConsumerState<TraceroutePage>
    with AppMessageListener, ToolHistoryMixin<TraceroutePage> {
  @override
  ToolHistoryKey get historyKey => ToolHistoryKey.traceroute;

  final _target = TextEditingController();
  final _geo = <String, String>{};
  final _seen = <String>{};
  final _queue = <String>[];
  TracerouteState? _state;
  int _session = 0;
  bool _running = false;
  bool _lookingUp = false;

  @override
  void initState() {
    super.initState();
    clashMessage.addListener(this);
    loadHistory();
  }

  @override
  void dispose() {
    clashMessage.removeListener(this);
    _target.dispose();
    if (_running) {
      clashCore.cancelTraceroute();
      globalState.appController.holdWakelock(false);
    }
    super.dispose();
  }

  void _lookup(List<TracerouteHop> hops) {
    for (final hop in hops) {
      if (hop.addrs.isEmpty) continue;
      final ip = hop.addrs.first;
      if (!_seen.add(ip)) continue;
      if (utils.classifyIp(ip) != IpCategory.public) continue;
      _queue.add(ip);
    }
    unawaited(_drainLookups());
  }

  Future<void> _drainLookups() async {
    if (_lookingUp) return;
    _lookingUp = true;
    try {
      while (_queue.isNotEmpty && mounted) {
        final ip = _queue.removeAt(0);
        final result = await request.queryIpDetail(ip);
        if (!mounted) return;
        if (result.data case final info? when !result.isError) {
          final text = _geoText(info);
          if (text.isNotEmpty) setState(() => _geo[ip] = text);
        }
      }
    } finally {
      _lookingUp = false;
    }
  }

  @override
  void onTraceroute(TracerouteState state) {
    if (!mounted || !_running) return;
    if (_session == 0) _session = state.session;
    if (state.session != _session) return;
    setState(() => _state = state);
    _lookup(state.hops);
  }

  void _updateOptions(
    TracerouteOptions Function(TracerouteOptions options) builder,
  ) {
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            tracerouteOptions: builder(state.tracerouteOptions),
          ),
        );
  }

  Future<void> _start() async {
    if (_running) return;
    final target = _target.text.trim();
    if (target.isEmpty || target.contains(' ')) {
      unawaited(context.showNotifier(appLocalizations.ipLookupInvalid));
      return;
    }
    FocusScope.of(context).unfocus();
    final options = ref.read(
      appSettingProvider.select((state) => state.tracerouteOptions),
    );
    _queue.clear();
    _seen.removeWhere((ip) => !_geo.containsKey(ip));
    setState(() {
      _running = true;
      _session = 0;
      _state = TracerouteState(target: target, count: options.count);
    });
    unawaited(globalState.appController.holdWakelock(true));
    TracerouteState? result;
    try {
      result = await clashCore.startTraceroute(
        target: target,
        options: options,
      );
    } catch (_) {
      result = null;
    }
    if (!mounted) return;
    unawaited(globalState.appController.holdWakelock(false));
    if (result != null &&
        result.error != 'invalid' &&
        result.error != 'resolve') {
      addHistory(target);
    }
    final finished =
        result ??
        _state?.copyWith(phase: LocalPingPhase.done, error: 'network');
    setState(() {
      _running = false;
      _state = finished;
    });
    if (result != null) _lookup(result.hops);
  }

  Future<void> _stop() async {
    await clashCore.cancelTraceroute();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    unawaited(context.showNotifier(appLocalizations.copySuccess));
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(
      appSettingProvider.select((state) => state.tracerouteOptions),
    );
    final state = _state;
    final hops = state?.hops ?? const <TracerouteHop>[];
    return CommonScaffold(
      title: appLocalizations.traceroute,
      actions: [
        if (state != null && !_running && hops.isNotEmpty)
          IconButton(
            tooltip: appLocalizations.natCopyResult,
            onPressed: () => _copy(_tracerouteReport(state)),
            icon: const AppIcon(Icons.copy_rounded),
          ),
      ],
      body: ToolPageBody(
        bottom: SizedBox(
          height: 52,
          child: _running
              ? FilledButton.tonal(
                  onPressed: _stop,
                  child: Text(appLocalizations.stop),
                )
              : FilledButton(
                  onPressed: _start,
                  child: Text(
                    state?.isDone ?? false
                        ? appLocalizations.iperfRetest
                        : appLocalizations.tracerouteStart,
                  ),
                ),
        ),
        children: [
          LocalPingTargetField(
            controller: _target,
            enabled: !_running,
            port: null,
            onSubmitted: _start,
          ),
          ToolHistoryBar(
            items: history,
            onSelected: (value) {
              if (_running) return;
              _target.text = value;
            },
            onClear: clearHistory,
          ),
          const SizedBox(height: 12),
          _ModeSelector(
            count: options.count,
            enabled: !_running,
            onChanged: (value) =>
                _updateOptions((options) => options.copyWith(count: value)),
          ),
          const SizedBox(height: 12),
          _StatusCard(state: state),
          if (hops.isNotEmpty && state != null) ...[
            const SizedBox(height: 12),
            _SummaryGrid(state: state),
            const SizedBox(height: 12),
            _HopList(
              hops: hops,
              geo: _geo,
              reached: state.reached,
              done: state.isDone,
            ),
          ],
          const SizedBox(height: 12),
          ToolNote(
            icon: Icons.info_outline_rounded,
            text: appLocalizations.tracerouteTip,
          ),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  final int count;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const _ModeSelector({
    required this.count,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentButtonGroup<int>(
      options: [
        SegmentOption(value: 1, label: appLocalizations.tracerouteQuick),
        SegmentOption(value: 10, label: appLocalizations.tracerouteStandard),
        SegmentOption(value: 50, label: appLocalizations.tracerouteContinuous),
      ],
      selected: count,
      enabled: enabled,
      onSelected: onChanged,
    );
  }
}

class _StatusCard extends StatelessWidget {
  final TracerouteState? state;

  const _StatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final state = this.state;
    final hasError = state != null && state.hasError;
    final active = state != null && !state.isDone;
    final color = hasError ? colorScheme.error : colorScheme.primary;
    final title = state == null || hasError
        ? appLocalizations.tracerouteResult
        : switch (state.phase) {
            LocalPingPhase.resolving => appLocalizations.localPingResolving,
            LocalPingPhase.running => appLocalizations.tracerouteRunning,
            LocalPingPhase.done => appLocalizations.tracerouteDone,
          };
    return ToolSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.14),
                ),
                child: active
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: color,
                        ),
                      )
                    : AppIcon(
                        hasError
                            ? Icons.error_outline_rounded
                            : state == null
                            ? Icons.alt_route_rounded
                            : Icons.check_rounded,
                        color: color,
                        size: 24,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      state == null
                          ? appLocalizations.tracerouteReady
                          : _subtitle(state),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (state != null && state.round > 0 && !hasError)
                Text(
                  appLocalizations.tracerouteRound(state.round, state.count),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          if (hasError) ...[
            const SizedBox(height: 14),
            ToolNote(
              icon: Icons.error_outline_rounded,
              text: localPingErrorText(state.error),
              color: colorScheme.error,
            ),
          ],
          if (active && state.phase == LocalPingPhase.running) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 4,
                value: state.count > 0
                    ? (state.round / state.count).clamp(0.0, 1.0)
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  final TracerouteState state;

  const _SummaryGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final target = state.reached > 0 ? state.hops.lastOrNull : null;
    final avg = target != null && target.received > 0 ? target.avg : null;
    return ToolInfoGrid(
      children: [
        ToolInfoTile(
          icon: Icons.alt_route_rounded,
          label: appLocalizations.tracerouteHops,
          value: state.reached > 0 ? '${state.reached}' : '—',
        ),
        ToolInfoTile(
          icon: Icons.speed_rounded,
          label: appLocalizations.localPingAverage,
          value: avg == null ? '—' : '${formatPingMillis(avg)} ms',
          color: avg == null ? null : toolGrade(avg, 50, 150),
        ),
        ToolInfoTile(
          icon: Icons.signal_cellular_connected_no_internet_4_bar_rounded,
          label: appLocalizations.speedTestPacketLoss,
          value: target == null ? '—' : '${_lossText(target.loss)}%',
          color: target == null ? null : toolGrade(target.loss, 0.01, 0.05),
        ),
        ToolInfoTile(
          icon: Icons.repeat_rounded,
          label: appLocalizations.tracerouteRounds,
          value: '${state.round} / ${state.count}',
        ),
      ],
    );
  }
}

class _HopList extends StatelessWidget {
  final List<TracerouteHop> hops;
  final Map<String, String> geo;
  final int reached;
  final bool done;

  const _HopList({
    required this.hops,
    required this.geo,
    required this.reached,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final mono = const [FontFeature.tabularFigures()];
    return ToolSurface(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final hop in hops)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${hop.ttl}',
                      style: textTheme.labelLarge?.copyWith(
                        color: hop.ttl == reached
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                        fontFeatures: mono,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hop.addrs.isEmpty ? '*' : hop.addrs.first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            fontFeatures: mono,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _detail(hop),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (hop.received > 0)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${formatPingMillis(hop.avg)} ms',
                          style: textTheme.bodyMedium?.copyWith(
                            color: toolGrade(hop.avg, 50, 150),
                            fontFeatures: mono,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_lossText(hop.loss)}%',
                          style: textTheme.labelSmall?.copyWith(
                            color: hop.loss > 0
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                            fontFeatures: mono,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _detail(TracerouteHop hop) {
    if (hop.addrs.isEmpty) {
      return hop.sent == 0 && !done ? '…' : appLocalizations.tracerouteNoReply;
    }
    final first = hop.addrs.first;
    final parts = <String>[
      if (hop.unreachable) appLocalizations.localPingUnreachable,
      geo[first] ??
          (utils.classifyIp(first) == IpCategory.public
              ? ''
              : appLocalizations.traceroutePrivate),
      if (hop.addrs.length > 1) '+${hop.addrs.length - 1}',
      if (hop.received > 1)
        '${formatPingMillis(hop.best)} / ${formatPingMillis(hop.worst)} ms',
    ];
    return parts.where((item) => item.isNotEmpty).join(' · ');
  }
}
