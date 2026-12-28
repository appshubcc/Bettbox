import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/app.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/pages/speed_test.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tile.dart';

class NetworkSpeed extends ConsumerWidget {
  final DashboardTileSize? size;

  const NetworkSpeed({super.key, this.size});

  // Cache as const
  static const _initPoints = [Point(0, 0), Point(1, 0)];

  static List<Point> _getPoints(List<Traffic> traffics) {
    if (traffics.isEmpty) return _initPoints;
    final count = traffics.length;
    return List<Point>.generate(count + 2, (index) {
      if (index == 0) return _initPoints[0];
      if (index == 1) return _initPoints[1];
      return Point(index.toDouble(), traffics[index - 2].speed.toDouble());
    }, growable: false);
  }

  static Traffic _getLastTraffic(List<Traffic> traffics) {
    if (traffics.isEmpty) return Traffic();
    return traffics.last;
  }

  Widget _speedValue(
    BuildContext context,
    IconData icon,
    TrafficValue value, {
    required bool primary,
  }) {
    final colorScheme = context.colorScheme;
    final isDesktop = system.isDesktop;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isDesktop
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.end,
      children: [
        AppIcon(
          icon,
          size: primary ? 16 : 14,
          color: primary ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        if (isDesktop) const SizedBox(width: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: isDesktop
              ? CrossAxisAlignment.baseline
              : CrossAxisAlignment.end,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value.showValue,
              style: primary
                  ? context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                  : context.textTheme.titleSmall?.copyWith(
                      fontWeight: isDesktop ? FontWeight.w600 : null,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
            ),
            const SizedBox(width: 3),
            Text(
              '${value.showUnit}/s',
              style: context.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTile(
    BuildContext context,
    WidgetRef ref,
    DashboardTileSize size,
  ) {
    final isTall = size == DashboardTileSize.tall;
    final primaryColor = context.colorScheme.primary;
    return DashboardTileCard(
      size: size,
      info: Info(
        label: appLocalizations.networkSpeed,
        iconData: Icons.speed_sharp,
      ),
      mark: DashboardDecor.icon(context, Icons.speed_sharp, 80),
      markAngle: -0.2,
      onPressed: () => showSpeedTest(context),
      child: RepaintBoundary(
        child: ValueListenableBuilder<int>(
          valueListenable: dashboardRefreshManager.tick1s,
          builder: (_, _, _) {
            final traffics = ref.read(trafficsProvider).list;
            final points = _getPoints(traffics);
            final traffic = _getLastTraffic(traffics);
            final down = _speedValue(
              context,
              Icons.arrow_downward_rounded,
              traffic.down,
              primary: true,
            );
            final up = _speedValue(
              context,
              Icons.arrow_upward_rounded,
              traffic.up,
              primary: false,
            );
            final chart = LineChart(
              gradient: true,
              color: primaryColor,
              points: points,
            );
            if (isTall) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [down, const SizedBox(height: 6), up],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: chart),
                ],
              );
            }
            return LayoutBuilder(
              builder: (_, box) => Stack(
                children: [
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    width: box.maxWidth * 0.42,
                    height: box.maxHeight * 0.85,
                    child: chart,
                  ),
                  PositionedDirectional(
                    start: 16,
                    bottom: 14,
                    width: box.maxWidth * 0.58 - 24,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [down, const SizedBox(width: 14), up],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = this.size;
    if (size != null) return _buildTile(context, ref, size);
    final color = context.colorScheme.onSurfaceVariant.opacity80;
    final primaryColor = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: getWidgetHeight(context, 2),
      child: CommonCard(
        onPressed: () => showSpeedTest(context),
        child: Column(
          children: [
            InfoHeader(
              padding: baseInfoEdgeInsets.copyWith(bottom: 0),
              info: Info(
                label: appLocalizations.networkSpeed,
                iconData: Icons.speed_sharp,
              ),
              actions: [
                if (!system.isDesktop)
                  RepaintBoundary(
                    child: ValueListenableBuilder<int>(
                      valueListenable: dashboardRefreshManager.tick1s,
                      builder: (_, _, _) => Text(
                        _getLastTraffic(ref.read(trafficsProvider).list)
                            .toSpeedText(),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (system.isDesktop)
              Container(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: RepaintBoundary(
                  child: ValueListenableBuilder<int>(
                    valueListenable: dashboardRefreshManager.tick1s,
                    builder: (context, _, _) {
                      final traffic = _getLastTraffic(
                        ref.read(trafficsProvider).list,
                      );
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            _speedValue(
                              context,
                              Icons.arrow_downward_rounded,
                              traffic.down,
                              primary: true,
                            ),
                            const SizedBox(width: 20),
                            _speedValue(
                              context,
                              Icons.arrow_upward_rounded,
                              traffic.up,
                              primary: false,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            Expanded(
              child: RepaintBoundary(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: ValueListenableBuilder<int>(
                    valueListenable: dashboardRefreshManager.tick1s,
                    builder: (_, _, _) => LineChart(
                      gradient: true,
                      color: primaryColor,
                      points: _getPoints(ref.read(trafficsProvider).list),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
