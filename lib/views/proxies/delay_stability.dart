import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/proxies/common.dart'
    show delayTest, delayTestCoordinator;
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _minScoreSamples = 3;
const _quickScoreGap = Duration(seconds: 5);

const delayAddresslessTypes = {
  'Direct',
  'Reject',
  'RejectDrop',
  'Pass',
  'Dns',
  'Compatible',
};

int _spikeLimit(int median) => math.max(median * 2, median + 100);

bool _swingHigh(DelayStats stats) =>
    stats.swing >= 0 && stats.swing / math.max(stats.median, 150) > 0.3;

Future<void> showDelayStability(
  BuildContext context, {
  required Proxy proxy,
  required String groupName,
  String? testUrl,
}) {
  return showSheet<void>(
    context: context,
    props: const SheetProps(maxWidth: 480, initialFraction: 0.86),
    builder: (_, type) => _DelayStabilitySheet(
      type: type,
      proxy: proxy,
      groupName: groupName,
      testUrl: testUrl,
    ),
  );
}

class _DelayPoint {
  final DateTime time;
  final int delay;
  final int ok;
  final int total;

  const _DelayPoint(this.time, this.delay, this.ok, this.total);

  bool get alive => ok > 0 && delay > 0;

  static List<_DelayPoint> fromHistory(DelayHistory history) => [
    for (final item in history.points)
      if (item.length == 4)
        _DelayPoint(
          DateTime.fromMillisecondsSinceEpoch(item[0] * 1000),
          item[1],
          item[2],
          item[3],
        ),
  ];
}

enum _Grade { excellent, good, fair, poor, insufficient }

_Grade _gradeOf(int score) {
  if (score < 0) return _Grade.insufficient;
  if (score >= 85) return _Grade.excellent;
  if (score >= 70) return _Grade.good;
  if (score >= 50) return _Grade.fair;
  return _Grade.poor;
}

Color _gradeColor(_Grade grade, ColorScheme colorScheme) => switch (grade) {
  _Grade.excellent || _Grade.good => colorScheme.successColor,
  _Grade.fair => colorScheme.warningColor,
  _Grade.poor => colorScheme.error,
  _Grade.insufficient => colorScheme.onSurfaceVariant,
};

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _needsDate(DateTime first, DateTime last) =>
    !_sameDay(first, last) || !_sameDay(last, DateTime.now());

String _formatTime(DateTime time, {bool date = false, bool seconds = false}) {
  String two(int value) => value.toString().padLeft(2, '0');
  final clock = seconds
      ? '${two(time.hour)}:${two(time.minute)}:${two(time.second)}'
      : '${two(time.hour)}:${two(time.minute)}';
  return date ? '${two(time.month)}-${two(time.day)} $clock' : clock;
}

BoxDecoration _tileDecoration(ColorScheme colorScheme, [double radius = 16]) =>
    BoxDecoration(
      color: colorScheme.onSurface.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(radius),
    );

class _DelayStabilitySheet extends ConsumerStatefulWidget {
  final SheetType type;
  final Proxy proxy;
  final String groupName;
  final String? testUrl;

  const _DelayStabilitySheet({
    required this.type,
    required this.proxy,
    required this.groupName,
    this.testUrl,
  });

  @override
  ConsumerState<_DelayStabilitySheet> createState() =>
      _DelayStabilitySheetState();
}

class _DelayStabilitySheetState extends ConsumerState<_DelayStabilitySheet> {
  DelayHistory? _history;
  List<_DelayPoint> _points = const [];
  bool _loading = true;

  String get _url {
    final appController = globalState.appController;
    final state = appController.getProxyCardState(widget.proxy.name);
    return appController.getRealTestUrl(
      state.testUrl.getSafeValue(widget.testUrl ?? ''),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!ref.read(proxiesStyleSettingProvider).delayStability) {
      setState(() {
        _loading = false;
        _history = null;
        _points = const [];
      });
      return;
    }
    if (!_loading) setState(() => _loading = true);
    final state = globalState.appController.getProxyCardState(
      widget.proxy.name,
    );
    final name = state.proxyName;
    final url = _url;
    final members = ref.read(delayRankTargetsProvider(widget.groupName));
    final history = await globalState.appController.safeRun(
      () async => name.isEmpty
          ? null
          : await clashCore.getDelayHistory(
              name: name,
              url: url,
              member: widget.proxy.name,
              members: members,
            ),
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (history != null) {
        _history = history;
        _points = _DelayPoint.fromHistory(history);
      }
    });
  }

  Future<void> _openSettings() async {
    await showDelayHistorySettings(context);
    if (!mounted) return;
    await _load();
  }

  void _setMode(DelayChartMode mode) {
    ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((state) => state.copyWith(delayChartMode: mode));
  }

  String? _subtitle(List<_DelayPoint> points) {
    if (points.isEmpty) return null;
    final first = points.first.time;
    final last = points.last.time;
    final date = _needsDate(first, last);
    return appLocalizations.delayHistorySummary(
      _history?.stats.tests ?? points.length,
      _formatTime(first, date: date),
      _formatTime(last, date: date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final (mode, enabled) = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => (state.delayChartMode, state.delayStability),
      ),
    );
    final history = _history;
    final points = _points;
    final subtitle = enabled ? _subtitle(points) : null;
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: appLocalizations.delayStability,
      actions: [
        IconButton(
          tooltip: appLocalizations.settings,
          onPressed: _openSettings,
          icon: const AppIcon(Icons.settings_outlined),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: AppIcon(Icons.timeline, color: colorScheme.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EmojiText(
                        widget.proxy.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_loading && enabled)
            const LinearProgressIndicator(minHeight: 2)
          else
            const SizedBox(height: 2),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
              children: [
                if (!enabled)
                  _DelayHistoryOff(onEnabled: _load)
                else ...[
                  _Summary(
                    stats: history?.stats ?? const DelayStats(),
                    rank: history?.rank ?? 0,
                    rankTotal: history?.rankTotal ?? 0,
                    groupName: widget.groupName,
                  ),
                  const SizedBox(height: 10),
                  _ChartCard(
                    mode: mode,
                    points: points,
                    median: history?.stats.median ?? 0,
                    onModeChanged: _setMode,
                  ),
                  const SizedBox(height: 10),
                  _Metrics(stats: history?.stats ?? const DelayStats()),
                  const SizedBox(height: 12),
                  Text(
                    appLocalizations.delayStabilityHint,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final DelayStats stats;
  final int rank;
  final int rankTotal;
  final String groupName;

  const _Summary({
    required this.stats,
    required this.rank,
    required this.rankTotal,
    required this.groupName,
  });

  String _reason() {
    if (stats.score < 0) {
      return appLocalizations.stabilityPendingHint(
        math.max(1, _minScoreSamples - stats.tests),
      );
    }
    final availability = appLocalizations.stabilityAvailabilityNote(
      switch (stats.availability) {
        >= 0.98 => 'high',
        >= 0.9 => 'low',
        _ => 'other',
      },
    );
    if (stats.swing < 0) return availability;
    final variation = stats.spikeRate > 0.05
        ? 'other'
        : _swingHigh(stats)
        ? 'jittery'
        : 'steady';
    return '$availability · ${appLocalizations.stabilityVariationNote(variation)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final grade = _gradeOf(stats.score);
    final color = _gradeColor(grade, colorScheme);
    final scored = stats.score >= 0;
    final rankText = scored && rank > 0
        ? '${appLocalizations.stabilityRank(rank, rankTotal)} · $groupName'
        : appLocalizations.stabilityNoRankHint;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
      decoration: _tileDecoration(colorScheme),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scored ? '${stats.score}' : '—',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: scored ? null : colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  appLocalizations.stabilityScore,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        appLocalizations.stabilityGrade(grade.name),
                        style: textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _reason(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                EmojiText(
                  rankText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final DelayChartMode mode;
  final List<_DelayPoint> points;
  final int median;
  final ValueChanged<DelayChartMode> onModeChanged;

  const _ChartCard({
    required this.mode,
    required this.points,
    required this.median,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final legend = textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final hasAlive = points.any((point) => point.alive);
    final hasPartial = points.any(
      (point) => point.alive && point.ok < point.total,
    );
    final hasDead = points.any((point) => !point.alive);
    final hasSpike =
        median > 0 &&
        points.any(
          (point) =>
              point.alive &&
              point.ok == point.total &&
              point.delay > _spikeLimit(median),
        );
    final failMark = Text(
      '×',
      style: legend?.copyWith(
        color: colorScheme.error,
        fontWeight: FontWeight.bold,
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: _tileDecoration(colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              Text(appLocalizations.delayTrend, style: textTheme.labelLarge),
              const Spacer(),
              SegmentButtonGroup<DelayChartMode>(
                options: [
                  for (final item in DelayChartMode.values)
                    SegmentOption(
                      value: item,
                      label: appLocalizations.delayChartMode(item.name),
                    ),
                ],
                selected: mode,
                onSelected: onModeChanged,
                height: 28,
                expand: false,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: hasAlive
                ? CustomPaint(
                    painter: _DelayChartPainter(
                      mode: mode,
                      points: points,
                      median: median,
                      colorScheme: colorScheme,
                      label: legend ?? const TextStyle(fontSize: 11),
                      nowLabel: appLocalizations.delayChartNow,
                    ),
                  )
                : Center(
                    child: Text(
                      points.isEmpty
                          ? appLocalizations.delayHistoryEmpty
                          : appLocalizations.delayAllFailed,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
          ),
          if (hasAlive) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (mode == DelayChartMode.scatter) ...[
                  _LegendItem(
                    marker: Container(
                      width: 12,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    label: appLocalizations.normalRange,
                    style: legend,
                  ),
                  _LegendItem(
                    marker: CustomPaint(
                      size: const Size(14, 8),
                      painter: _DashPainter(colorScheme.onSurfaceVariant),
                    ),
                    label: appLocalizations.medianValue(median),
                    style: legend,
                  ),
                ],
                if (hasSpike)
                  _LegendItem(
                    marker: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colorScheme.warningColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: appLocalizations.fluctuation,
                    style: legend,
                  ),
                if (hasPartial || hasDead)
                  _LegendItem(
                    marker: mode == DelayChartMode.scatter
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (hasPartial)
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: colorScheme.error,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              if (hasPartial && hasDead)
                                const SizedBox(width: 4),
                              if (hasDead) failMark,
                            ],
                          )
                        : Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colorScheme.error.withValues(
                                alpha: colorScheme.brightness == Brightness.dark
                                    ? 0.7
                                    : 0.5,
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                    label: appLocalizations.testFailed,
                    style: legend,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Widget marker;
  final String label;
  final TextStyle? style;

  const _LegendItem({required this.marker, required this.label, this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 4),
        marker,
        const SizedBox(width: 4),
        Text(label, style: style),
      ],
    );
  }
}

class _Metrics extends StatelessWidget {
  final DelayStats stats;

  const _Metrics({required this.stats});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final hasData = stats.samples > 0;
    Widget tile(String label, String value, String unit, {bool warn = false}) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: _tileDecoration(colorScheme, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: value,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: warn ? colorScheme.warningColor : null,
                      ),
                    ),
                    if (unit.isNotEmpty)
                      TextSpan(
                        text: ' $unit',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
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

    final availability = stats.availability * 100;
    final swing = stats.swing;
    final spike = stats.spikeRate;
    return Column(
      children: [
        Row(
          children: [
            tile(
              appLocalizations.availability,
              hasData
                  ? availability.toStringAsFixed(availability >= 100 ? 0 : 1)
                  : '—',
              hasData ? '%' : '',
              warn: hasData && stats.availability < 0.95,
            ),
            const SizedBox(width: 8),
            tile(
              appLocalizations.medianDelay,
              stats.median > 0 ? '${stats.median}' : '—',
              stats.median > 0 ? 'ms' : '',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            tile(
              appLocalizations.delaySwing,
              swing >= 0 ? '$swing' : '—',
              swing >= 0 ? 'ms' : '',
              warn: _swingHigh(stats),
            ),
            const SizedBox(width: 8),
            tile(
              appLocalizations.spikeRate,
              spike >= 0 ? (spike * 100).toStringAsFixed(0) : '—',
              spike >= 0 ? '%' : '',
              warn: spike > 0.05,
            ),
          ],
        ),
      ],
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;

  const _DashPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 1.2;
    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(5, y), paint);
    canvas.drawLine(Offset(8, y), Offset(size.width, y), paint);
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}

class _DelayChartPainter extends CustomPainter {
  final DelayChartMode mode;
  final List<_DelayPoint> points;
  final int median;
  final ColorScheme colorScheme;
  final TextStyle label;
  final String nowLabel;

  _DelayChartPainter({
    required this.mode,
    required this.points,
    required this.median,
    required this.colorScheme,
    required this.label,
    required this.nowLabel,
  });

  static const _steps = [50, 100, 150, 200, 300, 400, 500, 600, 800, 1000];
  late final double _left = () {
    final painter = _painter('$_yMax');
    final width = painter.width;
    painter.dispose();
    return math.max(30.0, width + 8);
  }();
  static const _bottom = 18.0;
  static const _cross = [
    Offset(-3, -3),
    Offset(3, 3),
    Offset(-3, 3),
    Offset(3, -3),
  ];

  late final List<int> _sorted = [
    for (final point in points)
      if (point.alive) point.delay,
  ]..sort();

  int _percentile(double p) => _sorted[((_sorted.length - 1) * p).round()];

  late final int _yMax = () {
    final peak = _percentile(0.95) * 1.08;
    for (final step in _steps) {
      if (step >= peak) return step;
    }
    return ((peak / 500).ceil() * 500);
  }();

  late final Duration _span = points.last.time.difference(points.first.time);

  TextPainter _painter(String text) => TextPainter(
    text: TextSpan(
      text: text,
      style: label.copyWith(
        fontSize: 10,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _text(Canvas canvas, String text, Offset at, {double align = 0}) {
    final painter = _painter(text);
    painter.paint(
      canvas,
      at - Offset(painter.width * align, painter.height / 2),
    );
    painter.dispose();
  }

  double _step(Rect plot) => plot.width / points.length;

  double _x(Rect plot, int index) => plot.left + _step(plot) * (index + 0.5);

  double _y(Rect plot, int delay) =>
      plot.bottom - plot.height * math.min(delay, _yMax) / _yMax;

  bool _isSpike(int delay) => median > 0 && delay > _spikeLimit(median);

  Color _levelColor(_DelayPoint point, double alpha) {
    if (!point.alive) return colorScheme.error;
    if (point.ok < point.total) {
      return colorScheme.error.withValues(
        alpha: colorScheme.brightness == Brightness.dark ? 0.7 : 0.5,
      );
    }
    if (_isSpike(point.delay)) return colorScheme.warningColor;
    return colorScheme.primary.withValues(alpha: alpha);
  }

  void _grid(Canvas canvas, Rect plot) {
    final paint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 0.6;
    for (var i = 0; i <= 2; i++) {
      final y = plot.bottom - plot.height * i / 2;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), paint);
      _text(canvas, '${_yMax * i ~/ 2}', Offset(_left - 6, y), align: 1);
    }
  }

  void _medianLine(Canvas canvas, Rect plot) {
    if (median <= 0) return;
    final paint = Paint()
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    final y = _y(plot, median);
    canvas.drawPoints(PointMode.lines, [
      for (var x = plot.left; x < plot.right; x += 7) ...[
        Offset(x, y),
        Offset(math.min(x + 4, plot.right), y),
      ],
    ], paint);
  }

  void _failures(Canvas canvas, Rect plot) {
    final paint = Paint()
      ..color = colorScheme.error
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPoints(PointMode.lines, [
      for (final (index, point) in points.indexed)
        if (!point.alive)
          for (final offset in _cross)
            Offset(_x(plot, index), plot.bottom - 5) + offset,
    ], paint);
  }

  void _timeLabels(Canvas canvas, Size size, Rect plot) {
    final y = size.height - _bottom / 2 + 2;
    final first = points.first.time;
    final last = points.last.time;
    final date = _needsDate(first, last);
    final seconds = !date && _span < const Duration(minutes: 10);
    String format(DateTime time) =>
        _formatTime(time, date: date, seconds: seconds);
    final recent = DateTime.now().difference(last).inMinutes < 2;
    _text(canvas, format(first), Offset(plot.left, y));
    if (points.length > 2) {
      final middle = (points.length - 1) ~/ 2;
      _text(
        canvas,
        format(points[middle].time),
        Offset(_x(plot, middle), y),
        align: 0.5,
      );
    }
    _text(
      canvas,
      recent ? nowLabel : format(last),
      Offset(plot.right, y),
      align: 1,
    );
  }

  void _paintBars(Canvas canvas, Size size, Rect plot) {
    _grid(canvas, plot);
    final step = _step(plot);
    final width = step >= 2.5 ? step * 0.62 : step;
    final paint = Paint();
    for (final (index, point) in points.indexed) {
      final x = _x(plot, index);
      final top = point.alive ? _y(plot, point.delay) : plot.top;
      paint.color = point.alive
          ? _levelColor(point, 0.6)
          : colorScheme.error.withValues(
              alpha: colorScheme.brightness == Brightness.dark ? 0.44 : 0.28,
            );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - width / 2, top, x + width / 2, plot.bottom),
          const Radius.circular(1),
        ),
        paint,
      );
    }
    _timeLabels(canvas, size, plot);
  }

  void _paintScatter(Canvas canvas, Size size, Rect plot) {
    _grid(canvas, plot);
    if (_sorted.length >= 4) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            plot.left,
            _y(plot, _percentile(0.75)) - 3,
            plot.right,
            _y(plot, _percentile(0.25)) + 3,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = colorScheme.primary.withValues(alpha: 0.14),
      );
    }
    _medianLine(canvas, plot);
    final paint = Paint();
    for (final (index, point) in points.indexed) {
      if (!point.alive) continue;
      final failed = point.ok < point.total;
      final spike = _isSpike(point.delay);
      paint.color = failed
          ? colorScheme.error
          : spike
          ? colorScheme.warningColor
          : colorScheme.primary.withValues(alpha: 0.85);
      canvas.drawCircle(
        Offset(_x(plot, index), _y(plot, point.delay)),
        failed || spike ? 2.4 : 1.8,
        paint,
      );
    }
    _failures(canvas, plot);
    _timeLabels(canvas, size, plot);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (_sorted.isEmpty) return;
    final plot = Rect.fromLTRB(_left, 6, size.width, size.height - _bottom);
    switch (mode) {
      case DelayChartMode.bars:
        _paintBars(canvas, size, plot);
      case DelayChartMode.scatter:
        _paintScatter(canvas, size, plot);
    }
  }

  @override
  bool shouldRepaint(_DelayChartPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.points != points ||
      oldDelegate.median != median ||
      oldDelegate.colorScheme != colorScheme ||
      oldDelegate.label != label ||
      oldDelegate.nowLabel != nowLabel;
}

Future<void> showDelayHealth(BuildContext context, {String? groupName}) {
  return showExtend<void>(
    context,
    props: const ExtendProps(maxWidth: 480),
    builder: (_, type) => _DelayHealthPage(type: type, groupName: groupName),
  );
}

class _DelayHealthPage extends ConsumerStatefulWidget {
  final SheetType type;
  final String? groupName;

  const _DelayHealthPage({required this.type, this.groupName});

  @override
  ConsumerState<_DelayHealthPage> createState() => _DelayHealthPageState();
}

class _DelayHealthPageState extends ConsumerState<_DelayHealthPage>
    with TickerProviderStateMixin {
  TabController? _controller;
  final List<TabController> _retired = [];
  List<String> _names = const [];

  @override
  void dispose() {
    _controller?.dispose();
    for (final controller in _retired) {
      controller.dispose();
    }
    super.dispose();
  }

  TabController? _sync(List<String> names) {
    final controller = _controller;
    if (controller != null && stringListEquality.equals(names, _names)) {
      return controller;
    }
    final current = controller == null
        ? widget.groupName ?? globalState.appController.getCurrentGroupName()
        : _names.elementAtOrNull(controller.index);
    if (controller != null) {
      _retired.add(controller);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_retired.remove(controller)) controller.dispose();
      });
    }
    _names = names;
    if (names.isEmpty) return _controller = null;
    return _controller = TabController(
      length: names.length,
      initialIndex: math.max(0, names.indexOf(current ?? '')),
      vsync: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(
      visibleGroupsStateProvider.select((state) => state.value),
    );
    final controller = _sync([for (final group in groups) group.name]);
    final enabled = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.delayStability),
    );
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: appLocalizations.historyHealth,
      actions: [
        IconButton(
          tooltip: appLocalizations.settings,
          onPressed: () => showDelayHistorySettings(context),
          icon: const AppIcon(Icons.settings_outlined),
        ),
      ],
      body: controller == null
          ? NullStatus(
              label: appLocalizations.noData,
              icon: Icons.monitor_heart_outlined,
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                  child: GroupTabBar(
                    key: ObjectKey(controller),
                    controller: controller,
                    labels: _names,
                    expandable: true,
                  ),
                ),
                Expanded(
                  child: enabled
                      ? TabBarView(
                          key: ObjectKey(controller),
                          controller: controller,
                          children: [
                            for (final group in groups)
                              _DelayHealthList(
                                group: group,
                                onOpenGroup: (name) {
                                  final index = _names.indexOf(name);
                                  if (index >= 0) controller.animateTo(index);
                                },
                              ),
                          ],
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                          children: const [_DelayHistoryOff()],
                        ),
                ),
              ],
            ),
    );
  }
}

Future<void> _quickScore(Group group, List<DelayRankItem> pending) async {
  final need = {
    for (final item in pending)
      item.name: math.max(1, _minScoreSamples - item.stats.tests),
  };
  final rounds = need.values.fold<int>(0, math.max);
  await delayTestCoordinator.run(group.name, () async {
    final epoch = delayTestCoordinator.epoch;
    for (var round = 0; round < rounds; round++) {
      if (round > 0) {
        await Future<void>.delayed(_quickScoreGap);
        if (epoch != delayTestCoordinator.epoch) return;
      }
      await delayTest([
        for (final proxy in group.all)
          if ((need[proxy.name] ?? 0) > round) proxy,
      ], testUrl: group.testUrl);
    }
  });
}

class _DelayHealthList extends ConsumerWidget {
  final Group group;
  final ValueChanged<String> onOpenGroup;

  const _DelayHealthList({required this.group, required this.onOpenGroup});

  void _select(WidgetRef ref, String name) {
    final isComputedSelected = group.type.isComputedSelected;
    if (!isComputedSelected && group.type != GroupType.Selector) {
      globalState.showNotifier(appLocalizations.notSelectedTip);
      return;
    }
    final current = ref.read(getProxyNameProvider(group.name));
    final next = isComputedSelected && current == name ? '' : name;
    final appController = globalState.appController;
    appController.updateCurrentSelectedMap(group.name, next);
    appController.changeProxyDebounce(group.name, next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final ranking = ref.watch(delayRankingProvider(group.name));
    final selected = ref.watch(getSelectedProxyNameProvider(group.name));
    final items = ranking.value;
    if (items == null) {
      if (ranking.hasError) {
        return NullStatus(
          label: appLocalizations.noData,
          icon: Icons.monitor_heart_outlined,
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return NullStatus(
        label: appLocalizations.noData,
        icon: Icons.monitor_heart_outlined,
      );
    }
    final scored = [
      for (final item in items)
        if (item.stats.score >= 0) item,
    ];
    final pending = [
      for (final item in items)
        if (item.stats.score < 0) item,
    ];
    final labelStyle = textTheme.labelMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final proxies = {for (final proxy in group.all) proxy.name: proxy};
    VoidCallback? open(DelayRankItem item) {
      if (item.proxy.isNotEmpty && item.proxy != item.name) {
        return () => onOpenGroup(item.name);
      }
      final proxy = proxies[item.name];
      if (proxy == null || delayAddresslessTypes.contains(proxy.type)) {
        return null;
      }
      return () => showDelayStability(
        context,
        proxy: proxy,
        groupName: group.name,
        testUrl: group.testUrl,
      );
    }

    final header = Text(
      appLocalizations.scoredCount(scored.length, items.length),
      style: labelStyle,
    );
    final children = <Widget Function()>[
      () => pending.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 0, 8),
              child: header,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 0, 4),
              child: Row(
                children: [
                  Expanded(child: header),
                  AnimatedBuilder(
                    animation: delayTestCoordinator,
                    builder: (_, _) => TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: delayTestCoordinator.isTesting
                          ? null
                          : () => _quickScore(group, pending),
                      icon: delayTestCoordinator.isTestingGroup(group.name)
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const AppIcon(Icons.bolt, size: 18),
                      label: Text(appLocalizations.quickScore),
                    ),
                  ),
                ],
              ),
            ),
      for (final (index, item) in scored.indexed)
        () => _DelayHealthRow(
          rank: index + 1,
          item: item,
          selected: item.name == selected,
          onSelect: () => _select(ref, item.name),
          onOpen: open(item),
        ),
      if (pending.isNotEmpty)
        () => Padding(
          padding: EdgeInsets.fromLTRB(6, scored.isEmpty ? 0 : 10, 0, 8),
          child: Text(
            appLocalizations.stabilityGrade(_Grade.insufficient.name),
            style: labelStyle,
          ),
        ),
      for (final item in pending)
        () => _DelayHealthRow(
          item: item,
          selected: item.name == selected,
          onSelect: () => _select(ref, item.name),
          onOpen: open(item),
        ),
    ];
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: children.length,
      itemBuilder: (_, index) => children[index](),
    );
  }
}

class _DelayHealthRow extends StatelessWidget {
  final int? rank;
  final DelayRankItem item;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback? onOpen;

  const _DelayHealthRow({
    this.rank,
    required this.item,
    required this.selected,
    required this.onSelect,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final stats = item.stats;
    final rank = this.rank;
    final mutedStyle = textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final via = item.proxy.isNotEmpty && item.proxy != item.name
        ? '→ ${item.proxy}'
        : null;
    final name = Row(
      children: [
        if (via != null) ...[
          AppIcon(
            Icons.account_tree_outlined,
            size: 14,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: EmojiText(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: rank == null
                ? textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  )
                : textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
    final viaText = via == null
        ? null
        : EmojiText(
            via,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mutedStyle,
          );
    final front = SizedBox(
      width: 26,
      child: selected
          ? AppIcon(Icons.check_rounded, size: 18, color: colorScheme.primary)
          : rank == null
          ? null
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$rank',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: rank <= 3
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
    );
    final Widget content;
    if (rank == null) {
      content = Row(
        children: [
          Expanded(
            child: viaText == null
                ? name
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [name, const SizedBox(height: 2), viaText],
                  ),
          ),
          const SizedBox(width: 10),
          Text(
            appLocalizations.stabilityPendingHint(
              math.max(1, _minScoreSamples - stats.tests),
            ),
            style: mutedStyle,
          ),
        ],
      );
    } else {
      final grade = _gradeOf(stats.score);
      final color = _gradeColor(grade, colorScheme);
      final availability = stats.availability * 100;
      final metrics = [
        '${appLocalizations.availability} '
            '${availability.toStringAsFixed(availability >= 100 ? 0 : 1)}%',
        if (stats.median > 0)
          '${appLocalizations.medianDelay} ${stats.median}ms',
      ].join(' · ');
      content = Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                name,
                if (viaText != null) ...[const SizedBox(height: 2), viaText],
                const SizedBox(height: 2),
                EmojiText(
                  metrics,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mutedStyle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${stats.score}',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  appLocalizations.stabilityGrade(grade.name),
                  style: textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected
            ? colorScheme.primary.withValues(alpha: 0.10)
            : colorScheme.onSurface.withValues(
                alpha: rank == null ? 0.03 : 0.04,
              ),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 46),
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 14, 10),
                  child: content,
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 46,
              child: InkWell(
                onTap: onSelect,
                child: Semantics(
                  label: item.name,
                  checked: selected,
                  inMutuallyExclusiveGroup: true,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Align(alignment: Alignment.centerLeft, child: front),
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

void _setDelayHistory(WidgetRef ref, bool value) {
  ref
      .read(proxiesStyleSettingProvider.notifier)
      .updateState(
        (state) => state.copyWith(
          delayStability: value,
          sortType: !value && state.sortType == ProxiesSortType.stability
              ? ProxiesSortType.none
              : state.sortType,
        ),
      );
}

Future<void> showDelayHistorySettings(BuildContext context) {
  return showSheet<void>(
    context: context,
    props: const SheetProps(maxWidth: 480, expandable: false),
    builder: (sheetContext, type) => AdaptiveSheetScaffold(
      type: type,
      title: appLocalizations.delayHistorySettings,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 8,
          bottom: 16 + MediaQuery.paddingOf(sheetContext).bottom,
        ),
        child: const _DelayHistorySettings(),
      ),
    ),
  );
}

String _sensitivityLabel(SmartSensitivity value) => switch (value) {
  SmartSensitivity.lazy => appLocalizations.smartSensitivityLazy,
  SmartSensitivity.balanced => appLocalizations.smartSensitivityBalanced,
  SmartSensitivity.active => appLocalizations.smartSensitivityActive,
};

String _sensitivityDesc(SmartSensitivity value) => switch (value) {
  SmartSensitivity.lazy => appLocalizations.smartSensitivityLazyDesc,
  SmartSensitivity.balanced => appLocalizations.smartSensitivityBalancedDesc,
  SmartSensitivity.active => appLocalizations.smartSensitivityActiveDesc,
};

class _DelayHistorySettings extends ConsumerStatefulWidget {
  const _DelayHistorySettings();

  @override
  ConsumerState<_DelayHistorySettings> createState() =>
      _DelayHistorySettingsState();
}

class _DelayHistorySettingsState extends ConsumerState<_DelayHistorySettings> {
  DelayHistoryUsage? _usage;

  @override
  void initState() {
    super.initState();
    _loadUsage();
  }

  Future<void> _loadUsage() async {
    final usage = await globalState.appController.safeRun(
      clashCore.getDelayHistoryUsage,
    );
    if (!mounted) return;
    setState(() => _usage = usage);
  }

  Future<void> _toggle(bool value) async {
    if (!value) {
      final res = await globalState.showMessage(
        title: appLocalizations.disableDelayHistoryTitle,
        message: TextSpan(text: appLocalizations.clearDelayHistoryTip),
      );
      if (res != true || !mounted) return;
    }
    _setDelayHistory(ref, value);
    if (!value) setState(() => _usage = const DelayHistoryUsage());
  }

  void _setSmartTakeover(bool value) {
    ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((state) => state.copyWith(smartTakeover: value));
  }

  void _setSmartSensitivity(SmartSensitivity? value) {
    if (value == null) return;
    ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((state) => state.copyWith(smartSensitivity: value));
  }

  void _setSmartNetwork(bool value) {
    ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((state) => state.copyWith(smartNetwork: value));
  }

  Future<void> _clear() async {
    final res = await globalState.showMessage(
      title: appLocalizations.clearDelayHistory,
      message: TextSpan(text: appLocalizations.clearDelayHistoryTip),
    );
    if (res != true) return;
    await globalState.appController.safeRun(clashCore.clearDelayHistory);
    globalState.appController.addSortNum();
    await _loadUsage();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final (enabled, smartTakeover, smartNetwork, sensitivity) = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => (
          state.delayStability,
          state.smartTakeover,
          state.smartNetwork,
          state.smartSensitivity,
        ),
      ),
    );
    final sensitivityEnabled = enabled && smartTakeover;
    final usage = _usage;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem.switchItem(
          leading: const AppIcon(Icons.history_rounded),
          title: Text(appLocalizations.recordDelayHistory),
          subtitle: Text(appLocalizations.recordDelayHistoryDesc),
          delegate: SwitchDelegate(value: enabled, onChanged: _toggle),
        ),
        ListItem.switchItem(
          leading: AppIcon(
            Icons.auto_awesome_rounded,
            color: enabled ? null : colorScheme.onSurfaceVariant.opacity38,
          ),
          title: Text(appLocalizations.smartTakeover),
          subtitle: Text(appLocalizations.smartTakeoverDesc),
          delegate: SwitchDelegate(
            value: smartTakeover,
            onChanged: enabled ? _setSmartTakeover : null,
          ),
        ),
        ListItem.switchItem(
          leading: AppIcon(
            Icons.router_rounded,
            color: enabled ? null : colorScheme.onSurfaceVariant.opacity38,
          ),
          title: Text(appLocalizations.smartNetwork),
          subtitle: Text(appLocalizations.smartNetworkDesc),
          delegate: SwitchDelegate(
            value: smartNetwork,
            onChanged: enabled ? _setSmartNetwork : null,
          ),
        ),
        ListItem<SmartSensitivity>.options(
          leading: AppIcon(
            Icons.tune_rounded,
            color: sensitivityEnabled
                ? null
                : colorScheme.onSurfaceVariant.opacity38,
          ),
          title: Text(appLocalizations.smartSensitivity),
          subtitle: Text(
            '${_sensitivityLabel(sensitivity)} · ${_sensitivityDesc(sensitivity)}',
          ),
          trailing: AppIcon(
            Icons.chevron_right_rounded,
            size: 20,
            color: sensitivityEnabled
                ? colorScheme.onSurfaceVariant.opacity60
                : colorScheme.onSurfaceVariant.opacity38,
          ),
          delegate: OptionsDelegate(
            title: appLocalizations.smartSensitivity,
            options: SmartSensitivity.values,
            value: sensitivity,
            textBuilder: _sensitivityLabel,
            subtitleBuilder: _sensitivityDesc,
            enabled: sensitivityEnabled,
            onChanged: _setSmartSensitivity,
          ),
        ),
        if (enabled)
          ListItem(
            leading: AppIcon(
              Icons.delete_outline_rounded,
              color: colorScheme.error,
            ),
            title: Text(
              appLocalizations.clearDelayHistory,
              style: TextStyle(color: colorScheme.error),
            ),
            subtitle: usage == null
                ? null
                : Text(
                    appLocalizations.delayHistoryUsage(
                      TrafficValue(value: usage.size).show,
                      usage.points,
                    ),
                  ),
            onTap: _clear,
          ),
      ],
    );
  }
}

class _DelayHistoryOff extends ConsumerWidget {
  final VoidCallback? onEnabled;

  const _DelayHistoryOff({this.onEnabled});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: _tileDecoration(colorScheme),
      child: Column(
        children: [
          AppIcon(
            Icons.monitor_heart_outlined,
            size: 40,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(appLocalizations.delayHistoryOff, style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            appLocalizations.delayHistoryOffDesc,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: () {
              _setDelayHistory(ref, true);
              onEnabled?.call();
            },
            child: Text(appLocalizations.enable),
          ),
        ],
      ),
    );
  }
}
