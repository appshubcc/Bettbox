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

part 'traffic_stats/overview.dart';
part 'traffic_stats/trend_chart.dart';
part 'traffic_stats/host_detail.dart';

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

@visibleForTesting
Widget buildTrafficPeriodOverviewForTesting({
  required TrafficStatsResult result,
  ValueChanged<String>? onOpenDay,
}) => _PeriodOverview(result: result, onOpenDay: onOpenDay);
