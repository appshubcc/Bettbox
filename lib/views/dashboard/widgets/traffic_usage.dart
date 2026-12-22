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

    if (widget.size case final size?) return _buildWide(context, size);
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
