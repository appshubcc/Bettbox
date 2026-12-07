import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/connection/item.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'dns_query.dart';
import 'ip_lookup.dart';
import 'mrs_lookup.dart';
import 'route_trace.dart';

enum _Period { day, week, month }

enum _Rank { hosts, processes, nodes, profiles }

typedef _Range = ({DateTime start, DateTime end});

const _rankLimit = 20;

String _two(int value) => value.toString().padLeft(2, '0');

String _dayKey(DateTime date) =>
    '${date.year}-${_two(date.month)}-${_two(date.day)}';

DateTime? _parseDayKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

String _shortDayLabel(String label) =>
    label.length >= 10 ? label.substring(5) : label;

_Range _rangeOf(_Period period, int offset) {
  final now = DateTime.now();
  switch (period) {
    case _Period.day:
      final day = DateTime(now.year, now.month, now.day - offset);
      return (start: day, end: day);
    case _Period.week:
      final start = DateTime(
        now.year,
        now.month,
        now.day - (now.weekday - 1) - offset * 7,
      );
      return (
        start: start,
        end: DateTime(start.year, start.month, start.day + 6),
      );
    case _Period.month:
      final start = DateTime(now.year, now.month - offset, 1);
      return (start: start, end: DateTime(start.year, start.month + 1, 0));
  }
}

String _rangeLabel(_Period period, _Range range) => switch (period) {
  _Period.day => _dayKey(range.start),
  _Period.week =>
    '${_dayKey(range.start).substring(5)} ~ ${_dayKey(range.end).substring(5)}',
  _Period.month => _dayKey(range.start).substring(0, 7),
};

String _bytes(int value) => TrafficValue(value: value).show;

String _retentionLabel(int days) => '$days ${appLocalizations.days(days)}';

bool _isAddress(String value) => InternetAddress.tryParse(value) != null;

class TrafficStatsPage extends ConsumerStatefulWidget
    with WallpaperToolsTarget {
  const TrafficStatsPage({super.key});

  @override
  ConsumerState<TrafficStatsPage> createState() => _TrafficStatsPageState();
}

class _TrafficStatsPageState extends ConsumerState<TrafficStatsPage> {
  _Period _period = _Period.day;
  int _offset = 0;
  _Rank _rank = _Rank.hosts;
  bool _ruleHitsExpanded = false;
  TrafficStatsResult? _result;
  Timer? _timer;
  int _serial = 0;

  _Range get _range => _rangeOf(_period, _offset);

  bool get _isLive => _period == _Period.day && _offset == 0;

  @override
  void initState() {
    super.initState();
    globalState.backgroundMode.addListener(_handleBackgroundMode);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
    _syncTimer();
  }

  @override
  void dispose() {
    globalState.backgroundMode.removeListener(_handleBackgroundMode);
    _timer?.cancel();
    super.dispose();
  }

  void _handleBackgroundMode() {
    if (!globalState.backgroundMode.value && _isLive) _load();
    _syncTimer();
  }

  void _syncTimer() {
    if (!_isLive || globalState.backgroundMode.value) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  Future<void> _load() async {
    final serial = ++_serial;
    final range = _range;
    TrafficStatsResult result;
    try {
      result = await clashCore.getTrafficStats(
        start: _dayKey(range.start),
        end: _dayKey(range.end),
      );
    } catch (_) {
      result = const TrafficStatsResult();
    }
    if (!mounted || serial != _serial) return;
    setState(() => _result = result);
  }

  void _select(_Period period, int offset) {
    setState(() {
      _period = period;
      _offset = offset;
      _result = null;
    });
    _load();
    _syncTimer();
  }

  void _openDay(String dayKey) {
    final target = _parseDayKey(dayKey);
    if (target == null) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final offset = today.difference(target).inDays;
    if (offset < 0) return;
    _select(_Period.day, offset);
  }

  void _openSettings() {
    globalState.showAdaptiveSheet(
      child: _TrafficStatsSettingsDialog(onCleared: _load),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (enable, siteIcon) = ref.watch(
      trafficStatsSettingProvider.select(
        (state) => (state.enable, state.siteIcon),
      ),
    );
    final result = _result;
    final range = _range;
    final since = result?.since ?? '';
    final canBack =
        since.isNotEmpty && _dayKey(range.start).compareTo(since) > 0;
    return CommonScaffold(
      title: appLocalizations.trafficUsage,
      actions: [
        IconButton(
          tooltip: appLocalizations.settings,
          onPressed: _openSettings,
          icon: const AppIcon(Icons.settings_outlined),
        ),
      ],
      body: ToolPageBody(
        children: [
          if (!enable) ...[
            ToolSurface(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListItem.switchItem(
                title: Text(appLocalizations.trafficStatsEnable),
                subtitle: Text(appLocalizations.trafficStatsDisabledTip),
                delegate: SwitchDelegate(
                  value: false,
                  onChanged: (value) => ref
                      .read(trafficStatsSettingProvider.notifier)
                      .updateState((state) => state.copyWith(enable: value)),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          SegmentButtonGroup<_Period>(
            options: [
              for (final period in _Period.values)
                SegmentOption(
                  value: period,
                  label: switch (period) {
                    _Period.day => appLocalizations.today,
                    _Period.week => appLocalizations.thisWeek,
                    _Period.month => appLocalizations.thisMonth,
                  },
                ),
            ],
            selected: _period,
            onSelected: (period) => _select(period, 0),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              IconButton(
                onPressed: canBack ? () => _select(_period, _offset + 1) : null,
                icon: const AppIcon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  _rangeLabel(_period, range),
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              IconButton(
                onPressed: _offset > 0
                    ? () => _select(_period, _offset - 1)
                    : null,
                icon: const AppIcon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ToolLoadingSwitcher(
            loading: result == null,
            child: result == null
                ? const SizedBox.shrink()
                : _buildContent(context, result, range, siteIcon),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    TrafficStatsResult result,
    _Range range,
    bool siteIcon,
  ) {
    final ranks = [
      _Rank.hosts,
      if (result.processes.isNotEmpty) _Rank.processes,
      _Rank.nodes,
      if (result.profiles.isNotEmpty) _Rank.profiles,
    ];
    final rank = ranks.contains(_rank) ? _rank : _Rank.hosts;
    final items = switch (rank) {
      _Rank.hosts => result.hosts,
      _Rank.processes => result.processes,
      _Rank.nodes => result.nodes,
      _Rank.profiles => result.profiles,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSurface(
          child: _period == _Period.day
              ? _Overview(result: result)
              : _PeriodOverview(
                  key: ValueKey('${_period.name}:$_offset'),
                  result: result,
                  onOpenDay: _openDay,
                ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _ruleHitsExpanded = !_ruleHitsExpanded),
          child: ToolSectionHeader(
            appLocalizations.ruleHits,
            trailing: AppIcon(
              _ruleHitsExpanded ? Icons.expand_less : Icons.expand_more,
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (_ruleHitsExpanded)
          _RuleHits(
            key: ValueKey('${_period.name}:$_offset'),
            rules: result.rules.take(_rankLimit).toList(),
            total: result.ruleHits,
          ),
        ToolSectionHeader(appLocalizations.trafficRanking),
        if (ranks.length > 1) ...[
          SegmentButtonGroup<_Rank>(
            options: [
              for (final item in ranks)
                SegmentOption(
                  value: item,
                  label: switch (item) {
                    _Rank.hosts => appLocalizations.domain,
                    _Rank.processes => appLocalizations.process,
                    _Rank.nodes => appLocalizations.node,
                    _Rank.profiles => appLocalizations.profile,
                  },
                ),
            ],
            selected: rank,
            onSelected: (rank) => setState(() => _rank = rank),
          ),
          const SizedBox(height: 10),
        ],
        ToolSurface(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: items.isEmpty
              ? const _NoData()
              : Column(
                  children: [
                    for (final item in items.take(_rankLimit))
                      _RankRow(
                        key: ValueKey('${rank.name}:${item.name}'),
                        leading: _buildLeading(rank, item, siteIcon),
                        name: item.name,
                        total: item.total,
                        ratio: item.total / math.max(items.first.total, 1),
                        onTap: switch (rank) {
                          _Rank.hosts => () => _showHostDetail(
                            context,
                            host: item.name,
                            range: range,
                            hourly: _period == _Period.day,
                            siteIcon: siteIcon,
                          ),
                          _Rank.processes
                              when system.isAndroid || item.path.isNotEmpty =>
                            () => _openProcess(item),
                          _ => null,
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildLeading(_Rank rank, TrafficStatsItem item, bool siteIcon) {
    return switch (rank) {
      _Rank.hosts => SiteIcon(domain: item.name, size: 32, enabled: siteIcon),
      _Rank.processes => ConnectionProcessIcon(
        process: item.name,
        path: item.path,
        port: '',
      ),
      _Rank.nodes => const _TonalIcon(Icons.hub_outlined),
      _Rank.profiles => const _TonalIcon(Icons.description_outlined),
    };
  }
}

Future<void> _openProcess(TrafficStatsItem item) async {
  if (system.isAndroid) {
    if (await app.openAppDetails(item.name)) return;
    globalState.showNotifier(appLocalizations.appNotInstalled);
    return;
  }
  if (await system.revealFile(item.path)) return;
  globalState.showNotifier(appLocalizations.fileNotFound);
}

void _showHostDetail(
  BuildContext context, {
  required String host,
  required _Range range,
  required bool hourly,
  required bool siteIcon,
}) {
  showSheet(
    context: context,
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      title: host,
      body: _HostDetail(
        host: host,
        range: range,
        hourly: hourly,
        siteIcon: siteIcon,
      ),
    ),
  );
}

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

class _TrendChart extends StatefulWidget {
  final List<TrafficStatsPoint> series;
  final bool hourly;
  final bool showSummary;
  final ValueChanged<String>? onOpenDay;

  const _TrendChart({
    required this.series,
    required this.hourly,
    this.showSummary = false,
    this.onOpenDay,
  });

  @override
  State<_TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<_TrendChart> {
  int? _selected;

  @override
  void didUpdateWidget(_TrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.series.length != widget.series.length) _selected = null;
  }

  String _axisLabel(TrafficStatsPoint point) {
    if (widget.hourly) return point.label;
    if (widget.series.length <= 7) return _shortDayLabel(point.label);
    return int.tryParse(point.label.split('-').last)?.toString() ?? point.label;
  }

  String _title(TrafficStatsPoint point) => widget.hourly
      ? '${_two(int.tryParse(point.label) ?? 0)}:00'
      : _shortDayLabel(point.label);

  bool _showLabel(int index) {
    final length = widget.series.length;
    if (length <= 7) return true;
    if (widget.hourly) return index % 6 == 0 || index == length - 1;
    return index == 0 || (index + 1) % 5 == 0 || index == length - 1;
  }

  void _pick(Offset position, double width, {required bool toggle}) {
    final length = widget.series.length;
    if (length == 0 || width <= 0) return;
    final index = (position.dx / width * length).floor().clamp(0, length - 1);
    setState(() {
      _selected = toggle && _selected == index ? null : index;
    });
  }

  Widget _buildHeader(
    BuildContext context, {
    required TrafficStatsPoint? point,
    required String todayKey,
    required int peak,
    required TrafficStatsPoint? peakPoint,
    required int avg,
  }) {
    final colorScheme = context.colorScheme;
    final muted = context.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final strong = muted?.copyWith(
      color: colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );

    if (point != null) {
      final isFuture = !widget.hourly && point.label.compareTo(todayKey) > 0;
      final canOpen = widget.onOpenDay != null && !widget.hourly && !isFuture;
      return Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                style: muted,
                children: [
                  TextSpan(text: _title(point), style: strong),
                  TextSpan(
                    text: '   ↑ ${_bytes(point.up)}   ↓ ${_bytes(point.down)}',
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (canOpen) ...[
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => widget.onOpenDay?.call(point.label),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${appLocalizations.trafficViewDay} ›',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    if (!widget.showSummary) return const SizedBox.shrink();
    if (peak <= 0) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(appLocalizations.noData, style: muted),
      );
    }

    return Row(
      children: [
        Text.rich(
          TextSpan(
            style: muted,
            children: [
              TextSpan(text: '${appLocalizations.trafficDailyAvg} '),
              TextSpan(text: _bytes(avg), style: strong),
            ],
          ),
          maxLines: 1,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text.rich(
                TextSpan(
                  style: muted,
                  children: [
                    TextSpan(text: '${appLocalizations.speedTestPeak} '),
                    TextSpan(text: _bytes(peak), style: strong),
                    if (peakPoint != null)
                      TextSpan(text: ' (${_shortDayLabel(peakPoint.label)})'),
                  ],
                ),
                maxLines: 1,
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
    final series = widget.series;
    final selected = _selected;
    final point = selected != null && selected < series.length
        ? series[selected]
        : null;
    final todayKey = _dayKey(DateTime.now());

    var peak = 0;
    TrafficStatsPoint? peakPoint;
    var sum = 0;
    var activeDays = 0;
    for (final item in series) {
      final total = item.up + item.down;
      if (total > peak) {
        peak = total;
        peakPoint = item;
      }
      final isFuture = !widget.hourly && item.label.compareTo(todayKey) > 0;
      if (!isFuture && total > 0) {
        sum += total;
        activeDays++;
      }
    }
    final avg = activeDays > 0 ? (sum / activeDays).round() : 0;
    final muted = context.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 22,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _buildHeader(
              context,
              point: point,
              todayKey: todayKey,
              peak: peak,
              peakPoint: peakPoint,
              avg: avg,
            ),
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (_, constraints) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => _pick(
              details.localPosition,
              constraints.maxWidth,
              toggle: true,
            ),
            onHorizontalDragUpdate: (details) => _pick(
              details.localPosition,
              constraints.maxWidth,
              toggle: false,
            ),
            child: SizedBox(
              height: 126,
              width: constraints.maxWidth,
              child: CustomPaint(
                painter: _TrendPainter(
                  series: series,
                  selected: selected,
                  hourly: widget.hourly,
                  todayKey: todayKey,
                  avg: avg,
                  upColor: globalState.theme.darken3PrimaryContainer,
                  downColor: globalState.theme.darken2SecondaryContainer,
                  primaryColor: colorScheme.primary,
                  gridColor: colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.22 : 0.34,
                  ),
                  trackColor: colorScheme.onSurface.withValues(alpha: 0.055),
                  futureTrackColor: colorScheme.onSurface.withValues(
                    alpha: 0.025,
                  ),
                  labelStyle: muted ?? const TextStyle(fontSize: 11),
                  labels: [
                    for (final (index, item) in series.indexed)
                      _showLabel(index) ? _axisLabel(item) : '',
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<TrafficStatsPoint> series;
  final int? selected;
  final bool hourly;
  final String todayKey;
  final int avg;
  final Color upColor;
  final Color downColor;
  final Color primaryColor;
  final Color gridColor;
  final Color trackColor;
  final Color futureTrackColor;
  final TextStyle labelStyle;
  final List<String> labels;

  const _TrendPainter({
    required this.series,
    required this.selected,
    required this.hourly,
    required this.todayKey,
    required this.avg,
    required this.upColor,
    required this.downColor,
    required this.primaryColor,
    required this.gridColor,
    required this.trackColor,
    required this.futureTrackColor,
    required this.labelStyle,
    required this.labels,
  });

  static void _drawDashedHorizontal(
    Canvas canvas,
    double width,
    double y,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    var x = 0.0;
    while (x < width) {
      final next = math.min(x + dash, width);
      canvas.drawLine(Offset(x, y), Offset(next, y), paint);
      x = next + gap;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    const topPad = 6.0;
    const labelHeight = 18.0;
    final chartHeight = size.height - labelHeight - topPad;
    if (chartHeight <= 0) return;

    final slot = size.width / series.length;
    final barWidth = series.length <= 7
        ? math.min(math.max(slot * 0.44, 10.0), 22.0)
        : math.min(math.max(slot * 0.60, 2.5), 10.0);
    final peak = series.fold<int>(
      0,
      (value, point) => math.max(value, point.up + point.down),
    );
    final maxValue = peak > 0 ? peak * 1.08 : 0.0;
    final radius = Radius.circular(math.min(barWidth / 2, 4.5));

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    _drawDashedHorizontal(
      canvas,
      size.width,
      topPad,
      gridPaint,
      dash: 2,
      gap: 3,
    );
    _drawDashedHorizontal(
      canvas,
      size.width,
      topPad + chartHeight * 0.5,
      gridPaint,
      dash: 2,
      gap: 3,
    );

    if (avg > 0 && maxValue > 0) {
      final avgY = (topPad + chartHeight * (1 - avg / maxValue)).clamp(
        topPad,
        topPad + chartHeight,
      );
      final avgPaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.45)
        ..strokeWidth = 1;
      _drawDashedHorizontal(
        canvas,
        size.width,
        avgY,
        avgPaint,
        dash: 4,
        gap: 3,
      );
    }

    final chartBottom = topPad + chartHeight;
    for (final (index, point) in series.indexed) {
      final left = slot * index + (slot - barWidth) / 2;
      final dim = selected != null && selected != index;
      final isFuture = !hourly && point.label.compareTo(todayKey) > 0;
      canvas.drawRRect(
        RRect.fromLTRBR(left, topPad, left + barWidth, chartBottom, radius),
        Paint()..color = isFuture ? futureTrackColor : trackColor,
      );
      final total = point.up + point.down;
      if (maxValue > 0 && total > 0) {
        final height = math.max(chartHeight * total / maxValue, 3.0);
        final downHeight = height * point.down / total;
        final top = chartBottom - height;
        final rect = RRect.fromLTRBR(
          left,
          top,
          left + barWidth,
          chartBottom,
          radius,
        );
        canvas.save();
        canvas.clipRRect(rect);
        canvas.drawRect(
          Rect.fromLTRB(left, top, left + barWidth, chartBottom - downHeight),
          Paint()..color = upColor.withValues(alpha: dim ? 0.32 : 1),
        );
        canvas.drawRect(
          Rect.fromLTRB(
            left,
            chartBottom - downHeight,
            left + barWidth,
            chartBottom,
          ),
          Paint()..color = downColor.withValues(alpha: dim ? 0.32 : 1),
        );
        canvas.restore();
      }
      final label = index < labels.length ? labels[index] : '';
      if (label.isEmpty) continue;
      final highlight =
          selected == index ||
          (selected == null && !hourly && point.label == todayKey);
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: highlight
              ? labelStyle.copyWith(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                )
              : labelStyle,
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final x = (slot * index + slot / 2 - painter.width / 2)
          .clamp(0.0, math.max(size.width - painter.width, 0.0))
          .toDouble();
      painter.paint(canvas, Offset(x, chartBottom + 4));
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) =>
      oldDelegate.series != series ||
      oldDelegate.selected != selected ||
      oldDelegate.hourly != hourly ||
      oldDelegate.todayKey != todayKey ||
      oldDelegate.avg != avg ||
      oldDelegate.upColor != upColor ||
      oldDelegate.downColor != downColor ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.futureTrackColor != futureTrackColor;
}

class _TonalIcon extends StatelessWidget {
  final IconData icon;

  const _TonalIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(9),
      ),
      child: AppIcon(icon, size: 18, color: primary),
    );
  }
}

class _RankRow extends StatelessWidget {
  final Widget leading;
  final String name;
  final int total;
  final double ratio;
  final VoidCallback? onTap;

  const _RankRow({
    super.key,
    required this.leading,
    required this.name,
    required this.total,
    required this.ratio,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final primary = colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            SizedBox.square(dimension: 38, child: Center(child: leading)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: EmojiText(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _bytes(total),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Container(
                      height: 4,
                      alignment: Alignment.centerLeft,
                      color: primary.withValues(alpha: 0.12),
                      child: FractionallySizedBox(
                        widthFactor: ratio.clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HostDetail extends StatefulWidget {
  final String host;
  final _Range range;
  final bool hourly;
  final bool siteIcon;

  const _HostDetail({
    required this.host,
    required this.range,
    required this.hourly,
    required this.siteIcon,
  });

  @override
  State<_HostDetail> createState() => _HostDetailState();
}

class _HostDetailState extends State<_HostDetail> {
  TrafficStatsResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    TrafficStatsResult result;
    try {
      result = await clashCore.getTrafficStats(
        start: _dayKey(widget.range.start),
        end: _dayKey(widget.range.end),
        host: widget.host,
      );
    } catch (_) {
      result = const TrafficStatsResult();
    }
    if (!mounted) return;
    setState(() => _result = result);
  }

  Widget _buildTools(BuildContext context) {
    final host = widget.host;
    final isAddress = _isAddress(host);
    void open(Widget page) => BaseNavigator.push(context, page);
    Widget chip(IconData icon, String label, Widget Function() page) =>
        CommonChip(
          avatar: AppIcon(icon, size: 16, color: context.colorScheme.primary),
          label: label,
          onPressed: () => open(page()),
        );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip(
          Icons.route_rounded,
          appLocalizations.routeTrace,
          () => RouteTracePage(initialTarget: host),
        ),
        if (!isAddress)
          chip(
            Icons.dns_rounded,
            appLocalizations.dnsQuery,
            () => DnsQueryPage(initialDomain: host),
          ),
        chip(
          Icons.manage_search_rounded,
          appLocalizations.mrsLookup,
          () => MrsLookupPage(initialQuery: host),
        ),
        if (isAddress)
          chip(
            Icons.travel_explore_rounded,
            appLocalizations.ipLookup,
            () => IpLookupPage(initialQuery: host),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final colorScheme = context.colorScheme;
    final subs = result?.hosts.firstOrNull?.subs ?? const <TrafficStatsItem>[];
    final maxSub = subs.isEmpty ? 1 : math.max(subs.first.total, 1);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            SiteIcon(domain: widget.host, size: 40, enabled: widget.siteIcon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bytes(result?.total ?? 0),
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '↑ ${_bytes(result?.up ?? 0)}   ↓ ${_bytes(result?.down ?? 0)}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ToolSectionHeader(appLocalizations.toolbox),
        _buildTools(context),
        if (!widget.hourly && (result?.series.isNotEmpty ?? false)) ...[
          ToolSectionHeader(appLocalizations.trafficTrend),
          ToolSurface(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: _TrendChart(
              series: result?.series ?? const [],
              hourly: false,
            ),
          ),
        ],
        if (subs.isNotEmpty) ...[
          ToolSectionHeader(appLocalizations.subdomains),
          ToolSurface(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              children: [
                for (final sub in subs)
                  _RankRow(
                    key: ValueKey(sub.name),
                    leading: SiteIcon(
                      domain: widget.host,
                      size: 24,
                      enabled: widget.siteIcon,
                    ),
                    name: sub.name,
                    total: sub.total,
                    ratio: sub.total / maxSub,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TrafficStatsSettingsDialog extends ConsumerWidget {
  final VoidCallback onCleared;

  const _TrafficStatsSettingsDialog({required this.onCleared});

  Future<void> _clear() async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.trafficStatsClearTip),
    );
    if (res != true) return;
    await globalState.appController.safeRun(() async {
      await clashCore.clearTrafficStats();
      await siteIconCache.clear();
    });
    onCleared();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final props = ref.watch(trafficStatsSettingProvider);
    void update(TrafficStatsProps Function(TrafficStatsProps state) builder) =>
        ref.read(trafficStatsSettingProvider.notifier).updateState(builder);
    return CommonDialog(
      title: appLocalizations.settings,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListItem.switchItem(
            title: Text(appLocalizations.trafficStatsEnable),
            delegate: SwitchDelegate(
              value: props.enable,
              onChanged: (value) =>
                  update((state) => state.copyWith(enable: value)),
            ),
          ),
          ListItem.switchItem(
            title: Text(appLocalizations.trafficStatsDetail),
            subtitle: Text(appLocalizations.trafficStatsDetailDesc),
            delegate: SwitchDelegate(
              value: props.detail,
              onChanged: (value) =>
                  update((state) => state.copyWith(detail: value)),
            ),
          ),
          ListItem.switchItem(
            title: Text(appLocalizations.trafficStatsSiteIcon),
            subtitle: Text(appLocalizations.trafficStatsSiteIconDesc),
            delegate: SwitchDelegate(
              value: props.siteIcon,
              onChanged: (value) =>
                  update((state) => state.copyWith(siteIcon: value)),
            ),
          ),
          ListItem<int>.options(
            title: Text(appLocalizations.trafficStatsRetention),
            subtitle: Text(_retentionLabel(props.retentionDays)),
            delegate: OptionsDelegate<int>(
              title: appLocalizations.trafficStatsRetention,
              options: trafficStatsRetentionOptions,
              value: props.retentionDays,
              textBuilder: _retentionLabel,
              onChanged: (days) {
                if (days == null) return;
                update((state) => state.copyWith(retentionDays: days));
              },
            ),
          ),
          ListItem(
            title: Text(
              appLocalizations.clearData,
              style: TextStyle(color: context.colorScheme.error),
            ),
            onTap: _clear,
          ),
        ],
      ),
    );
  }
}

@visibleForTesting
Widget buildTrafficPeriodOverviewForTesting({
  required TrafficStatsResult result,
  ValueChanged<String>? onOpenDay,
}) => _PeriodOverview(result: result, onOpenDay: onOpenDay);
