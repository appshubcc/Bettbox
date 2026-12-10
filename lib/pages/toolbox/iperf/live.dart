part of '../iperf.dart';

class _LiveCard extends StatelessWidget {
  final IperfState? state;
  final String idleText;
  final List<(double, double)> upload;
  final List<(double, double)> download;

  const _LiveCard({
    required this.state,
    required this.idleText,
    required this.upload,
    required this.download,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final state = this.state;
    final hasError = state != null && state.error.isNotEmpty;
    final active = state != null && !state.isDone;
    final color = hasError ? colorScheme.error : colorScheme.primary;
    final title = state == null
        ? appLocalizations.iperfResult
        : hasError
        ? appLocalizations.iperfResult
        : switch (state.phase) {
            IperfPhase.connecting => appLocalizations.iperfConnecting,
            IperfPhase.running => appLocalizations.iperfRunning,
            IperfPhase.done => appLocalizations.iperfDone,
          };
    final subtitle = state == null
        ? idleText
        : [
            if (state.peer.isNotEmpty) state.peer,
            _summaryText(state),
          ].join(' · ');
    final showChart = upload.isNotEmpty || download.isNotEmpty;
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
                            ? Icons.swap_vert_rounded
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
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (state != null && state.elapsed > 0)
                Text(
                  state.duration > 0 && active
                      ? '${state.elapsed.toStringAsFixed(1)} / ${state.duration.toStringAsFixed(0)} s'
                      : '${state.elapsed.toStringAsFixed(1)} s',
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
              text: iperfErrorText(state.error),
              color: colorScheme.error,
            ),
          ],
          if (state != null &&
              (state.phase == IperfPhase.running || showChart)) ...[
            const SizedBox(height: 18),
            _SpeedRow(state: state),
            if (active) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  value: state.duration > 0
                      ? (state.elapsed / state.duration).clamp(0.0, 1.0)
                      : null,
                ),
              ),
            ],
            if (showChart) ...[
              const SizedBox(height: 14),
              ThroughputChart(
                download: download,
                upload: upload,
                downloadLabel: iperfFlowLabel(state.role, upload: false),
                uploadLabel: iperfFlowLabel(state.role, upload: true),
                showDownload: state.hasDownload,
                showUpload: state.hasUpload,
                downloadActive: active && state.hasDownload,
                uploadActive: active && state.hasUpload,
                laneHeight: state.hasDownload && state.hasUpload ? 62 : 96,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SpeedRow extends StatelessWidget {
  final IperfState state;

  const _SpeedRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final done = state.isDone;
    return Row(
      children: [
        if (state.hasUpload)
          Expanded(
            child: _SpeedValue(
              label: iperfFlowLabel(state.role, upload: true),
              icon: Icons.arrow_circle_up_outlined,
              color: colorScheme.tertiary,
              bps: done ? (state.uploadResult?.bitrate ?? 0) : state.upload,
            ),
          ),
        if (state.hasDownload)
          Expanded(
            child: _SpeedValue(
              label: iperfFlowLabel(state.role, upload: false),
              icon: Icons.arrow_circle_down_outlined,
              color: colorScheme.primary,
              bps: done ? (state.downloadResult?.bitrate ?? 0) : state.download,
            ),
          ),
      ],
    );
  }
}

class _SpeedValue extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final double bps;

  const _SpeedValue({
    required this.label,
    required this.icon,
    required this.color,
    required this.bps,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              formatSpeedValue(bps),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w300,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            Text(
              formatSpeedUnit(bps),
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResultRings extends StatelessWidget {
  final IperfState state;

  const _ResultRings({required this.state});

  ToolRing _speed(
    IperfFlow? flow, {
    required bool upload,
    required Color color,
  }) {
    final bps = flow?.bitrate ?? 0;
    return ToolRing(
      label: iperfFlowLabel(state.role, upload: upload),
      value: flow == null ? '—' : formatSpeedValue(bps),
      unit: flow == null ? '' : formatSpeedUnit(bps),
      ratio: speedGaugeFraction(bps),
      color: flow == null ? null : color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final upload = state.uploadResult;
    final download = state.downloadResult;
    final rings = <Widget>[
      if (state.hasUpload)
        _speed(upload, upload: true, color: colorScheme.tertiary),
      if (state.hasDownload)
        _speed(download, upload: false, color: colorScheme.primary),
    ];
    if (state.protocol == IperfProtocol.tcp) {
      final retransmits = _totalRetransmits(state);
      rings.add(
        ToolRing(
          label: appLocalizations.iperfRetransmits,
          value: retransmits == null ? '—' : '$retransmits',
          unit: '',
          ratio: retransmits == null
              ? 0
              : 1 - math.log(retransmits + 1) / math.ln10 / 3,
          color: retransmits == null
              ? null
              : toolGrade(retransmits.toDouble(), 10, 200),
        ),
      );
      final rtts = [
        upload,
        download,
      ].whereType<IperfFlow>().where((flow) => flow.hasRtt);
      if (rtts.isNotEmpty) {
        final rtt = rtts.map((flow) => flow.rttMean).reduce(math.max);
        rings.add(
          ToolRing(
            label: appLocalizations.iperfRtt,
            value: _msText(rtt),
            unit: 'ms',
            ratio: 1 - rtt / 300,
            color: toolGrade(rtt, 50, 150),
          ),
        );
      }
    } else {
      final flows = [upload, download].whereType<IperfFlow>();
      final jitter = flows.fold<double>(
        0,
        (value, flow) => math.max(value, flow.jitter),
      );
      final loss = flows.fold<double>(
        0,
        (value, flow) => math.max(value, flow.lossRate),
      );
      rings.addAll([
        ToolRing(
          label: appLocalizations.speedTestJitter,
          value: jitter.toStringAsFixed(jitter < 10 ? 2 : 1),
          unit: 'ms',
          ratio: 1 - jitter / 50,
          color: toolGrade(jitter, 5, 20),
        ),
        ToolRing(
          label: appLocalizations.speedTestPacketLoss,
          value: (loss * 100).toStringAsFixed(
            loss == 0
                ? 0
                : loss < 0.01
                ? 2
                : loss < 0.1
                ? 1
                : 0,
          ),
          unit: '%',
          ratio: 1 - loss,
          color: toolGrade(loss, 0.01, 0.05),
        ),
      ]);
    }
    return ToolRingCard(rings: rings);
  }
}

class _ResultGrid extends StatelessWidget {
  final IperfState state;

  const _ResultGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final udp = state.protocol == IperfProtocol.udp;
    final tiles = <Widget>[
      ToolInfoTile(
        icon: Icons.devices_rounded,
        label: appLocalizations.iperfPeer,
        value: state.peer,
      ),
      ToolInfoTile(
        icon: Icons.timer_outlined,
        label: appLocalizations.iperfDuration,
        value: appLocalizations.iperfSeconds(state.elapsed.toStringAsFixed(1)),
      ),
      for (final (upload, flow) in [
        (true, state.uploadResult),
        (false, state.downloadResult),
      ])
        if (flow != null) ...[
          ToolInfoTile(
            icon: upload
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            label:
                '${iperfFlowLabel(state.role, upload: upload)} · ${appLocalizations.iperfTransferred}',
            value: _bytesText(flow.bytes),
          ),
          if (!udp && flow.hasRtt)
            ToolInfoTile(
              icon: Icons.timelapse_rounded,
              label:
                  '${iperfFlowLabel(state.role, upload: upload)} · ${appLocalizations.iperfRtt}',
              value: _rttText(flow),
              valueWidget: Text.rich(
                TextSpan(
                  text: '${_msText(flow.rttMean)} ms',
                  children: [
                    TextSpan(
                      text: '  ${_msText(flow.rttMin)}–${_msText(flow.rttMax)}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium,
              ),
            ),
          if (udp)
            ToolInfoTile(
              icon: Icons.report_gmailerrorred_rounded,
              label:
                  '${iperfFlowLabel(state.role, upload: upload)} · ${appLocalizations.speedTestPacketLoss}',
              value: appLocalizations.iperfLostPackets(flow.lost, flow.packets),
            ),
        ],
    ];
    return ToolInfoGrid(children: tiles);
  }
}
