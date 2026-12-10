part of '../traffic_stats.dart';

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
