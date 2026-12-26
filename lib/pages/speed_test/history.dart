part of '../speed_test.dart';

class _HistorySheet extends StatefulWidget {
  final SheetType type;
  final List<SpeedTestRecord> records;
  final Future<bool> Function() onClear;

  const _HistorySheet({
    required this.type,
    required this.records,
    required this.onClear,
  });

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  late List<SpeedTestRecord> _records = widget.records;
  int? _expanded;

  Future<void> _clear() async {
    final cleared = await widget.onClear();
    if (!cleared || !mounted) return;
    setState(() => _records = const []);
  }

  @override
  Widget build(BuildContext context) {
    final records = _records;
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: appLocalizations.speedTestHistory,
      actions: [
        if (records.isNotEmpty)
          IconButton(
            tooltip: appLocalizations.clear,
            onPressed: _clear,
            icon: const AppIcon(Icons.delete_sweep_outlined),
          ),
      ],
      body: records.isEmpty
          ? Padding(
              padding: EdgeInsets.only(
                top: 48,
                bottom: 48 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    context.resolveIcon(Icons.history_toggle_off_rounded),
                    size: 36,
                    color: context.colorScheme.outlineVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appLocalizations.speedTestHistoryEmpty,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant.opacity80,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: records.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      appLocalizations.speedTestHistoryRetention,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant.opacity80,
                      ),
                    ),
                  );
                }
                final record = records[index - 1];
                return _HistoryItem(
                  key: ValueKey(record.time),
                  record: record,
                  expanded: _expanded == record.time,
                  onTap: () => setState(() {
                    _expanded = _expanded == record.time ? null : record.time;
                  }),
                );
              },
            ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final SpeedTestRecord record;
  final bool expanded;
  final VoidCallback onTap;

  const _HistoryItem({
    super.key,
    required this.record,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final result = record.result;
    final chains = result.outbound?.chains ?? const <String>[];
    final outbound = result.direct
        ? appLocalizations.direct
        : chains.isNotEmpty
        ? chains.last
        : record.proxy.isEmpty
        ? appLocalizations.speedTestFollowRules
        : record.proxy;
    final time = DateTime.fromMillisecondsSinceEpoch(record.time).showFull
        .substring(5, 16);
    final valueStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.bold,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          focusColor: toolFocusColor(context),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$time · ${_providerName(result.provider)} · ${result.protocolLabel}',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant.opacity80,
                              ),
                            ),
                            const SizedBox(height: 2),
                            EmojiText(
                              outbound,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '↓ ${formatSpeedValue(result.download)} ${formatSpeedUnit(result.download)}',
                            style: valueStyle?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                          Text(
                            result.upload >= 0
                                ? '↑ ${formatSpeedValue(result.upload)} ${formatSpeedUnit(result.upload)}'
                                : '↑ —',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colorScheme.tertiary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const SizedBox(height: 8),
                    Divider(height: 1, color: colorScheme.outlineVariant),
                    const SizedBox(height: 8),
                    _HistoryDetails(record: record),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryDetails extends StatelessWidget {
  final SpeedTestRecord record;

  const _HistoryDetails({required this.record});

  @override
  Widget build(BuildContext context) {
    final result = record.result;
    final chains = result.outbound?.chains ?? const <String>[];
    final server = _serverText(result.server, result.provider);
    final rows = <(String, String)>[
      (appLocalizations.delay, '${_formatMs(result.latency)} ms'),
      (
        appLocalizations.speedTestJitter,
        '${result.jitter.toStringAsFixed(1)} ms',
      ),
      if (result.downloadLatency > 0 || result.uploadLatency > 0)
        (appLocalizations.speedTestLoadedLatency, _loadedLatencyText(result)),
      if (result.rpm > 0)
        (appLocalizations.speedTestResponsiveness, '${result.rpm} RPM'),
      if (chains.length > 1)
        (appLocalizations.speedTestOutbound, chains.join(' › ')),
      if (server.isNotEmpty) (appLocalizations.speedTestServer, server),
      (
        appLocalizations.speedTestConnections,
        appLocalizations.speedTestStreams(result.streams),
      ),
      (
        appLocalizations.speedTestDataUsed,
        TrafficValue(value: result.bytes).shortShow,
      ),
    ];
    final labelStyle = context.textTheme.labelSmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final valueStyle = context.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                const SizedBox(width: 12),
                Expanded(
                  child: EmojiText(
                    value,
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
