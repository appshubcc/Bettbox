part of '../traffic_stats.dart';

class _Overview extends StatelessWidget {
  final TrafficStatsResult result;

  const _Overview({required this.result});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final upColor = globalState.theme.darken3PrimaryContainer;
    final downColor = globalState.theme.darken2SecondaryContainer;
    final total = TrafficValue(value: result.total);
    final muted = context.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        RingChart(
          size: 112,
          strokeWidth: 10,
          total: math.max(result.total, 1).toDouble(),
          trackColor: colorScheme.onSurface.withValues(alpha: 0.06),
          segments: [
            if (result.up > 0)
              RingSegment(value: result.up.toDouble(), color: upColor),
            if (result.down > 0)
              RingSegment(value: result.down.toDouble(), color: downColor),
          ],
          centerChild: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total.showValue,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              Text(total.showUnit, style: muted),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Legend(
                color: upColor,
                label: appLocalizations.upload,
                value: _bytes(result.up),
              ),
              const SizedBox(height: 10),
              _Legend(
                color: downColor,
                label: appLocalizations.download,
                value: _bytes(result.down),
              ),
              const SizedBox(height: 14),
              Text(
                '${appLocalizations.proxies} ${_bytes(result.proxyTotal)}  ·  '
                '${appLocalizations.direct} ${_bytes(math.max(result.total - result.proxyTotal, 0))}',
                maxLines: 2,
                style: muted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _Legend({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _PeriodOverview extends StatelessWidget {
  final TrafficStatsResult result;
  final ValueChanged<String>? onOpenDay;

  const _PeriodOverview({super.key, required this.result, this.onOpenDay});

  TableRow _buildStatRow(
    BuildContext context, {
    required Color color,
    required String label,
    required String value,
    required double topPadding,
  }) {
    final colorScheme = context.colorScheme;
    return TableRow(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(end: 10, top: topPadding),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.end,
              style: context.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final upColor = globalState.theme.darken3PrimaryContainer;
    final downColor = globalState.theme.darken2SecondaryContainer;
    final muted = context.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bytes(result.total),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${appLocalizations.proxies} ${_bytes(result.proxyTotal)}  ·  '
                    '${appLocalizations.direct} ${_bytes(math.max(result.total - result.proxyTotal, 0))}',
                    maxLines: 2,
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                _buildStatRow(
                  context,
                  color: upColor,
                  label: appLocalizations.upload,
                  value: _bytes(result.up),
                  topPadding: 0,
                ),
                _buildStatRow(
                  context,
                  color: downColor,
                  label: appLocalizations.download,
                  value: _bytes(result.down),
                  topPadding: 4,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ProportionBar(
          up: result.up,
          down: result.down,
          upColor: upColor,
          downColor: downColor,
          trackColor: colorScheme.onSurface.withValues(alpha: 0.06),
        ),
        if (result.series.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(
                  alpha: isDark ? 0.24 : 0.36,
                ),
              ),
            ),
            child: _TrendChart(
              series: result.series,
              hourly: false,
              showSummary: true,
              onOpenDay: onOpenDay,
            ),
          ),
        ],
      ],
    );
  }
}

class _ProportionBar extends StatelessWidget {
  final int up;
  final int down;
  final Color upColor;
  final Color downColor;
  final Color trackColor;

  const _ProportionBar({
    required this.up,
    required this.down,
    required this.upColor,
    required this.downColor,
    required this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final total = up + down;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: total <= 0
            ? ColoredBox(color: trackColor)
            : LayoutBuilder(
                builder: (_, constraints) {
                  final width = constraints.maxWidth;
                  final both = up > 0 && down > 0;
                  final gap = both ? 2.0 : 0.0;
                  final usable = math.max(width - gap, 0.0);
                  final rawUp = usable * up / total;
                  final upWidth = up == 0
                      ? 0.0
                      : (both
                            ? rawUp
                                  .clamp(4.0, math.max(usable - 4.0, 4.0))
                                  .toDouble()
                            : usable);
                  final downWidth = down == 0
                      ? 0.0
                      : math.max(usable - upWidth, 0.0);
                  return Row(
                    children: [
                      if (upWidth > 0)
                        Container(
                          width: upWidth,
                          decoration: BoxDecoration(
                            color: upColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      if (gap > 0) SizedBox(width: gap),
                      if (downWidth > 0)
                        Container(
                          width: downWidth,
                          decoration: BoxDecoration(
                            color: downColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          appLocalizations.noData,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _RuleHits extends StatelessWidget {
  final List<TrafficStatsItem> rules;
  final int total;

  const _RuleHits({super.key, required this.rules, required this.total});

  @override
  Widget build(BuildContext context) {
    if (rules.isEmpty) {
      return const ToolSurface(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: _NoData(),
      );
    }
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: rules.length,
        itemExtentBuilder: (index, _) =>
            index == rules.length - 1 ? 136.0 : 146.0,
        itemBuilder: (_, index) => Padding(
          key: ValueKey(rules[index].name),
          padding: EdgeInsetsDirectional.only(
            end: index == rules.length - 1 ? 0 : 10,
          ),
          child: _RuleCard(rule: rules[index], total: total),
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final TrafficStatsItem rule;
  final int total;

  const _RuleCard({required this.rule, required this.total});

  String _percent(double ratio) {
    final value = ratio * 100;
    if (value > 0 && value < 1) return '<1%';
    return '${value >= 10 ? value.round() : value.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final primary = colorScheme.primary;
    final separator = rule.name.indexOf(',');
    final type = separator < 0 ? rule.name : rule.name.substring(0, separator);
    final payload = separator < 0 ? '' : rule.name.substring(separator + 1);
    final ratio = rule.hits / math.max(total, 1);
    final muted = context.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return SizedBox(
      width: 136,
      child: ToolSurface(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        child: Column(
          children: [
            RingChart(
              size: 56,
              strokeWidth: 5,
              total: 1,
              trackColor: primary.withValues(alpha: 0.12),
              segments: [
                if (rule.hits > 0)
                  RingSegment(value: ratio.clamp(0.0, 1.0), color: primary),
              ],
              centerChild: Text(
                _percent(ratio),
                style: context.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 8),
            EmojiText(
              payload.isEmpty ? type : payload,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(payload.isEmpty ? ' ' : type, maxLines: 1, style: muted),
            const SizedBox(height: 4),
            Text(
              '${appLocalizations.hitCount(rule.hits)} · ${_bytes(rule.total)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
