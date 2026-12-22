import 'dart:math' as math;

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/toolbox/traffic_stats.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tile.dart';

class TrafficUsage extends ConsumerStatefulWidget {
  final DashboardTileSize? size;

  const TrafficUsage({super.key, this.size});

  @override
  ConsumerState<TrafficUsage> createState() => _TrafficUsageState();
}

class _TrafficUsageState extends ConsumerState<TrafficUsage> {
  final _donutKey = GlobalKey<DonutChartState>();

  @override
  void initState() {
    super.initState();
    dashboardRefreshManager.dashboardSettled.addListener(
      _handleDashboardSettled,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || dashboardRefreshManager.isDashboardTransitioning) {
        return;
      }
      _playDonutEntry(const Duration(milliseconds: 120));
    });
  }

  @override
  void dispose() {
    dashboardRefreshManager.dashboardSettled.removeListener(
      _handleDashboardSettled,
    );
    super.dispose();
  }

  void _handleDashboardSettled() {
    if (!mounted || ref.read(currentPageLabelProvider) != PageLabel.dashboard) {
      return;
    }
    final delay = dashboardRefreshManager.lastDashboardSlideAnimated
        ? const Duration(milliseconds: 60)
        : const Duration(milliseconds: 120);
    _playDonutEntry(delay);
  }

  void _playDonutEntry(Duration delay) {
    _donutKey.currentState?.replayEntryAnimation(delay: delay);
  }

  Widget _legend(
    BuildContext context,
    Color color,
    String label,
    String v, {
    bool compact = false,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          v,
          maxLines: 1,
          style: context.textTheme.bodyMedium?.copyWith(
            fontSize: compact ? 13 : null,
            fontWeight: compact ? FontWeight.w500 : FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildWide(BuildContext context, DashboardTileSize size) {
    final primaryColor = globalState.theme.darken3PrimaryContainer;
    final secondaryColor = globalState.theme.darken2SecondaryContainer;
    return SizedBox(
      height: getWidgetHeight(context, size.rows),
      child: CommonCard(
        onPressed: () => BaseNavigator.push(context, const TrafficStatsPage()),
        child: DashboardDecor(
          mark: DashboardDecor.icon(context, Icons.data_saver_off, 80),
          bottom: true,
          angle: 0.12,
          child: ValueListenableBuilder<int>(
            valueListenable: dashboardRefreshManager.tick1s,
            builder: (_, _, _) {
              final totalTraffic = ref.read(totalTrafficProvider);
              final up = totalTraffic.up;
              final down = totalTraffic.down;
              final total = TrafficValue(value: up.value + down.value);
              return DashboardMarkPadding(
                padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
                child: Row(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: DonutChart(
                        key: _donutKey,
                        autoPlayEntry: false,
                        trackColor: context.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.35),
                        data: [
                          DonutChartData(
                            value: up.value.toDouble(),
                            color: primaryColor,
                          ),
                          DonutChartData(
                            value: down.value.toDouble(),
                            color: secondaryColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 28),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _legend(
                            context,
                            primaryColor,
                            appLocalizations.upload,
                            up.show,
                          ),
                          _legend(
                            context,
                            secondaryColor,
                            appLocalizations.download,
                            down.show,
                          ),
                          _legend(
                            context,
                            context.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.4,
                            ),
                            appLocalizations.dashboardTotal,
                            total.show,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PageLabel>(currentPageLabelProvider, (prev, next) {
      if (next == PageLabel.dashboard && prev != PageLabel.dashboard) {
        _donutKey.currentState?.prepareEntryAnimation();
      } else if (next != PageLabel.dashboard && prev == PageLabel.dashboard) {
        _donutKey.currentState?.cancelEntryAnimation();
      }
    });

    if (widget.size case final size?) {
      return size == DashboardTileSize.large
          ? const _LargeTrafficUsage()
          : _buildWide(context, size);
    }
    final primaryColor = globalState.theme.darken3PrimaryContainer;
    final secondaryColor = globalState.theme.darken2SecondaryContainer;
    return SizedBox(
      height: getWidgetHeight(context, 2),
      child: CommonCard(
        info: Info(
          label: appLocalizations.trafficUsage,
          iconData: Icons.data_saver_off,
        ),
        onPressed: () => BaseNavigator.push(context, const TrafficStatsPage()),
        child: ValueListenableBuilder<int>(
          valueListenable: dashboardRefreshManager.tick1s,
          builder: (_, _, _) {
            final totalTraffic = ref.read(totalTrafficProvider);
            final upTotalTrafficValue = totalTraffic.up;
            final downTotalTrafficValue = totalTraffic.down;
            return Padding(
              padding: baseInfoEdgeInsets.copyWith(top: 0),
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: DonutChart(
                              key: _donutKey,
                              autoPlayEntry: false,
                              trackColor: context
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.35),
                              data: [
                                DonutChartData(
                                  value: upTotalTrafficValue.value.toDouble(),
                                  color: primaryColor,
                                ),
                                DonutChartData(
                                  value: downTotalTrafficValue.value.toDouble(),
                                  color: secondaryColor,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appLocalizations.dashboardTotal,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    TrafficValue(
                                      value:
                                          upTotalTrafficValue.value +
                                          downTotalTrafficValue.value,
                                    ).show,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          height: 1.2,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _legend(
                    context,
                    primaryColor,
                    appLocalizations.upload,
                    upTotalTrafficValue.show,
                    compact: true,
                  ),
                  const SizedBox(height: 4),
                  _legend(
                    context,
                    secondaryColor,
                    appLocalizations.download,
                    downTotalTrafficValue.show,
                    compact: true,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LargeTrafficUsage extends ConsumerStatefulWidget {
  const _LargeTrafficUsage();

  @override
  ConsumerState<_LargeTrafficUsage> createState() => _LargeTrafficUsageState();
}

class _LargeTrafficUsageState extends ConsumerState<_LargeTrafficUsage> {
  static const _refreshInterval = Duration(seconds: 30);
  static TrafficStatsResult? _today;
  static Map<String, TrafficStatsPoint> _days = const {};
  static String _daysKey = '';
  static DateTime? _updatedAt;

  bool _isUpdating = false;

  bool get _enabled => ref.read(trafficStatsSettingProvider).enable;

  @override
  void initState() {
    super.initState();
    dashboardRefreshManager.tick5s.addListener(_handleTick);
    ref.listenManual(
      trafficStatsSettingProvider.select((state) => state.enable),
      (_, enable) {
        if (enable) _update();
      },
    );
    if (_enabled) _update();
  }

  @override
  void dispose() {
    dashboardRefreshManager.tick5s.removeListener(_handleTick);
    super.dispose();
  }

  static String _dayKey(DateTime date) =>
      date.toIso8601String().substring(0, 10);

  static List<DateTime> _recentDays() {
    final now = DateTime.now();
    return [
      for (var offset = 6; offset >= 0; offset--)
        DateTime(now.year, now.month, now.day - offset),
    ];
  }

  void _handleTick() {
    if (!mounted || !_enabled) return;
    if (!TickerMode.getValuesNotifier(context).value.enabled) return;
    final now = DateTime.now();
    final updatedAt = _updatedAt;
    if (updatedAt != null &&
        updatedAt.day == now.day &&
        now.difference(updatedAt) < _refreshInterval) {
      return;
    }
    _update();
  }

  Future<void> _update() async {
    if (_isUpdating) return;
    _isUpdating = true;
    try {
      final days = _recentDays();
      final end = _dayKey(days.last);
      final today = await clashCore.getTrafficStats(
        start: end,
        end: end,
        top: 1,
      );
      final daysKey = '${today.since}~$end';
      if (daysKey != _daysKey) {
        final recent = await clashCore.getTrafficStats(
          start: _dayKey(days.first),
          end: end,
          top: 1,
        );
        _days = {for (final point in recent.series) point.label: point};
        _daysKey = daysKey;
      }
      _today = today;
      _updatedAt = today.since.isEmpty ? null : DateTime.now();
      if (mounted) setState(() {});
    } catch (e) {
      commonPrint.warn('Update traffic stats failed: $e');
    } finally {
      _isUpdating = false;
    }
  }

  Future<void> _openStats() async {
    await BaseNavigator.push(context, const TrafficStatsPage());
    if (mounted && _enabled) await _update();
  }

  TextStyle? get _mutedStyle => context.textTheme.labelSmall?.copyWith(
    color: context.colorScheme.onSurfaceVariant,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  Widget _buildTotal(String value, String label) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            value,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: _mutedStyle),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label, String value) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _mutedStyle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: context.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildToday(Color upColor, Color downColor) {
    final today = _today;
    String format(int? value) =>
        value == null ? '—' : TrafficValue(value: value).show;
    String formatShort(int? value) =>
        value == null ? '—' : TrafficValue(value: value).shortShow;
    final direct = today == null
        ? null
        : math.max(today.total - today.proxyTotal, 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTotal(format(today?.total), appLocalizations.today),
        const Spacer(),
        _buildLegend(upColor, appLocalizations.upload, format(today?.up)),
        const SizedBox(height: 5),
        _buildLegend(downColor, appLocalizations.download, format(today?.down)),
        const SizedBox(height: 9),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            '${appLocalizations.proxies} ${formatShort(today?.proxyTotal)}'
            ' · ${appLocalizations.direct} ${formatShort(direct)}',
            style: _mutedStyle,
          ),
        ),
      ],
    );
  }

  Widget _buildDays(Color upColor, Color downColor) {
    final colorScheme = context.colorScheme;
    final days = _recentDays();
    final points = [
      for (final day in days.take(days.length - 1))
        _days[_dayKey(day)] ?? const TrafficStatsPoint(),
      TrafficStatsPoint(up: _today?.up ?? 0, down: _today?.down ?? 0),
    ];
    final peak = points.fold(
      0,
      (value, point) => math.max(value, point.up + point.down),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, point) in points.indexed)
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => Align(
                      alignment: Alignment.bottomCenter,
                      child: _buildBar(
                        point,
                        upColor,
                        downColor,
                        height: peak == 0
                            ? 0
                            : box.maxHeight * (point.up + point.down) / peak,
                        isToday: index == points.length - 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${days[index].day}',
                  maxLines: 1,
                  style: index == points.length - 1
                      ? _mutedStyle?.copyWith(
                          height: 1,
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        )
                      : _mutedStyle?.copyWith(height: 1),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBar(
    TrafficStatsPoint point,
    Color upColor,
    Color downColor, {
    required double height,
    required bool isToday,
  }) {
    final total = point.up + point.down;
    final alpha = isToday ? 1.0 : 0.45;
    final up = upColor.withValues(alpha: alpha);
    final down = downColor.withValues(alpha: alpha);
    final split = total == 0 ? 0.0 : point.up / total;
    return Container(
      width: 10,
      height: math.max(height, 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: total == 0
            ? context.colorScheme.onSurface.withValues(alpha: 0.06)
            : null,
        gradient: total == 0
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [up, up, down, down],
                stops: [0, split, split, 1],
              ),
      ),
    );
  }

  Widget _buildDisabled() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<int>(
          valueListenable: dashboardRefreshManager.tick1s,
          builder: (_, _, _) {
            final traffic = ref.read(totalTrafficProvider);
            final total = TrafficValue(
              value: traffic.up.value + traffic.down.value,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTotal(total.show, appLocalizations.dashboardTotal),
                const SizedBox(height: 6),
                Text(
                  '↑ ${traffic.up.show}   ↓ ${traffic.down.show}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _mutedStyle,
                ),
              ],
            );
          },
        ),
        const Spacer(),
        Row(
          children: [
            DashboardChip(
              icon: Icons.data_saver_off,
              label: appLocalizations.enable,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                appLocalizations.trafficStatsDesc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _mutedStyle,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final enable = ref.watch(
      trafficStatsSettingProvider.select((state) => state.enable),
    );
    final upColor = globalState.theme.darken3PrimaryContainer;
    final downColor = globalState.theme.darken2SecondaryContainer;
    return DashboardTileCard(
      size: DashboardTileSize.large,
      info: Info(
        label: appLocalizations.trafficUsage,
        iconData: Icons.data_saver_off,
      ),
      mark: DashboardDecor.icon(context, Icons.data_saver_off, 80),
      markAngle: 0.12,
      onPressed: _openStats,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
        child: enable
            ? Row(
                children: [
                  Expanded(flex: 10, child: _buildToday(upColor, downColor)),
                  const SizedBox(width: 20),
                  Expanded(flex: 9, child: _buildDays(upColor, downColor)),
                ],
              )
            : _buildDisabled(),
      ),
    );
  }
}
