import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/app.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/pages/speed_test.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NetworkSpeedSmall extends StatelessWidget {
  const NetworkSpeedSmall({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        onPressed: () => BaseNavigator.push(context, const SpeedTestPage()),
        child: const RepaintBoundary(child: _NetworkSpeedSmallContent()),
      ),
    );
  }
}

class _NetworkSpeedSmallContent extends ConsumerStatefulWidget {
  const _NetworkSpeedSmallContent();

  @override
  ConsumerState<_NetworkSpeedSmallContent> createState() =>
      _NetworkSpeedSmallContentState();
}

class _NetworkSpeedSmallContentState
    extends ConsumerState<_NetworkSpeedSmallContent> {
  static const _initPoints = [Point(0, 0), Point(1, 0)];

  late List<Point> _points;
  late Traffic _lastTraffic;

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

  static String _formatTrafficValue(TrafficValue tv) {
    final show = tv.trafficValueShow;
    final numStr = show.value >= 100
        ? show.value.fixed(decimals: 1)
        : show.value.fixed(decimals: 2);
    return '$numStr${show.unit.name}';
  }

  static String _getSpeedText(Traffic traffic, bool isMobile) {
    if (isMobile) {
      final total = TrafficValue(value: traffic.up.value + traffic.down.value);
      return '$total ↓↑';
    }
    return '${_formatTrafficValue(traffic.up)}↑ ${_formatTrafficValue(traffic.down)}↓';
  }

  @override
  void initState() {
    super.initState();
    final traffics = ref.read(trafficsProvider).list;
    _points = _getPoints(traffics);
    _lastTraffic = _getLastTraffic(traffics);
    dashboardRefreshManager.tick1s.addListener(_handleTick);
  }

  void _handleTick() {
    if (!mounted) return;
    final traffics = ref.read(trafficsProvider).list;
    final nextTraffic = _getLastTraffic(traffics);
    final nextPoints = _getPoints(traffics);
    if (nextTraffic.up.value == _lastTraffic.up.value &&
        nextTraffic.down.value == _lastTraffic.down.value &&
        listEquals(nextPoints, _points)) {
      return;
    }
    setState(() {
      _lastTraffic = nextTraffic;
      _points = nextPoints;
    });
  }

  @override
  void dispose() {
    dashboardRefreshManager.tick1s.removeListener(_handleTick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ref.watch(isMobileViewProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final speedStyle = isMobile
        ? context.textTheme.titleSmall?.copyWith(
            fontSize: 14,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
        : context.textTheme.titleSmall
              ?.adjustSize(-2)
              .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final speedText = _getSpeedText(_lastTraffic, isMobile);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InfoHeader(
          padding: baseInfoEdgeInsets.copyWith(bottom: 0),
          info: Info(
            label: speedText,
            iconData: Icons.speed_sharp,
            style: speedStyle,
          ),
        ),
        Flexible(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: LineChart(
              gradient: true,
              color: primaryColor,
              points: _points,
            ),
          ),
        ),
      ],
    );
  }
}
