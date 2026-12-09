part of '../speed_test.dart';

class _ChartCard extends StatelessWidget {
  final List<(double, double)> download;
  final List<(double, double)> upload;
  final SpeedTestState? state;

  const _ChartCard({
    required this.download,
    required this.upload,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final phase = state?.phase;
    return ToolSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(appLocalizations.speedTestRealtime),
          ThroughputChart(
            download: download,
            upload: upload,
            downloadLabel: appLocalizations.download,
            uploadLabel: appLocalizations.upload,
            downloadActive: phase == SpeedTestPhase.download,
            uploadActive: phase == SpeedTestPhase.upload,
          ),
        ],
      ),
    );
  }
}

class ThroughputChart extends StatelessWidget {
  final List<(double, double)> download;
  final List<(double, double)> upload;
  final String? downloadLabel;
  final String? uploadLabel;
  final bool showDownload;
  final bool showUpload;
  final bool downloadActive;
  final bool uploadActive;
  final double laneHeight;

  const ThroughputChart({
    super.key,
    required this.download,
    required this.upload,
    this.downloadLabel,
    this.uploadLabel,
    this.showDownload = true,
    this.showUpload = true,
    this.downloadActive = false,
    this.uploadActive = false,
    this.laneHeight = 64,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final lanes = <Widget>[
      if (showDownload)
        _ThroughputLane(
          label: downloadLabel ?? appLocalizations.download,
          color: colorScheme.primary,
          points: download,
          height: laneHeight,
          active: downloadActive,
        ),
      if (showUpload)
        _ThroughputLane(
          label: uploadLabel ?? appLocalizations.upload,
          color: colorScheme.tertiary,
          points: upload,
          height: laneHeight,
          active: uploadActive,
        ),
    ];
    if (lanes.isEmpty) return const SizedBox.shrink();
    if (lanes.length == 1) return lanes.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [lanes[0], const SizedBox(height: 8), lanes[1]],
    );
  }
}

class _ThroughputLane extends StatelessWidget {
  final String label;
  final Color color;
  final List<(double, double)> points;
  final double height;
  final bool active;

  const _ThroughputLane({
    required this.label,
    required this.color,
    required this.points,
    required this.height,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final stats = _computeSeriesStats(points);
    final peak = stats.peak;
    final avg = stats.avg;
    final labelStyle = context.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget metrics;
    if (peak > 0) {
      final peakVal = formatSpeedValue(peak);
      final peakUnit = formatSpeedUnit(peak);
      final showAvg = points.length >= 3 && avg > 0;
      final avgVal = showAvg ? formatSpeedValue(avg) : '';
      final avgUnit = showAvg ? formatSpeedUnit(avg) : '';
      metrics = FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: Text.rich(
          TextSpan(
            style: labelStyle,
            children: [
              if (showAvg) ...[
                TextSpan(text: '${appLocalizations.speedTestAverage} '),
                TextSpan(
                  text: avgUnit == peakUnit ? avgVal : '$avgVal $avgUnit',
                  style: labelStyle?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.78),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const TextSpan(text: '  ·  '),
              ],
              TextSpan(text: '${appLocalizations.speedTestPeak} '),
              TextSpan(
                text: peakVal,
                style: labelStyle?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: ' $peakUnit'),
            ],
          ),
          maxLines: 1,
        ),
      );
    } else {
      metrics = Text('—', style: labelStyle);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? color.withValues(alpha: 0.42)
              : colorScheme.outlineVariant.withValues(
                  alpha: isDark ? 0.24 : 0.36,
                ),
          width: active ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: metrics,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: height,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ThroughputLanePainter(
                  points: points,
                  peak: peak,
                  avg: avg,
                  color: color,
                  gridColor: colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.22 : 0.35,
                  ),
                  isDark: isDark,
                  active: active,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThroughputLanePainter extends CustomPainter {
  static final Path _strokePath = Path();
  static final Path _fillPath = Path();

  static final Paint _gridPaint = Paint()..strokeWidth = 1;
  static final Paint _avgPaint = Paint()..strokeWidth = 1;
  static final Paint _fillPaint = Paint();
  static final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final Paint _dotPaint = Paint()..style = PaintingStyle.fill;

  final List<(double, double)> points;
  final double peak;
  final double avg;
  final Color color;
  final Color gridColor;
  final bool isDark;
  final bool active;

  _ThroughputLanePainter({
    required this.points,
    required this.peak,
    required this.avg,
    required this.color,
    required this.gridColor,
    required this.isDark,
    required this.active,
  });

  static void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final length = sqrt(dx * dx + dy * dy);
    if (length <= 0) return;
    final ux = dx / length;
    final uy = dy / length;
    var dist = 0.0;
    while (dist < length) {
      final next = min(dist + dash, length);
      canvas.drawLine(
        Offset(start.dx + ux * dist, start.dy + uy * dist),
        Offset(start.dx + ux * next, start.dy + uy * next),
        paint,
      );
      dist = next + gap;
    }
  }

  static void _buildMonotoneSpline(
    Path path,
    List<double> px,
    List<double> py,
    double minY,
    double maxY,
  ) {
    final n = px.length;
    if (n < 2) return;

    final dx = List<double>.filled(n - 1, 0.0);
    final d = List<double>.filled(n - 1, 0.0);
    for (var i = 0; i < n - 1; i++) {
      final stepX = px[i + 1] - px[i];
      dx[i] = stepX;
      d[i] = stepX > 1e-6 ? (py[i + 1] - py[i]) / stepX : 0.0;
    }

    final m = List<double>.filled(n, 0.0);
    m[0] = d[0];
    m[n - 1] = d[n - 2];
    for (var i = 1; i < n - 1; i++) {
      if (d[i - 1] * d[i] <= 0) {
        m[i] = 0.0;
      } else {
        final w1 = 2 * dx[i] + dx[i - 1];
        final w2 = dx[i] + 2 * dx[i - 1];
        m[i] = (w1 + w2) / (w1 / d[i - 1] + w2 / d[i]);
      }
    }

    for (var i = 0; i < n - 1; i++) {
      final slope = d[i];
      if (slope.abs() <= 1e-9) {
        m[i] = 0.0;
        m[i + 1] = 0.0;
      } else {
        final a = m[i] / slope;
        final b = m[i + 1] / slope;
        final h = sqrt(a * a + b * b);
        if (h > 3.0) {
          final t = 3.0 / h;
          m[i] = t * a * slope;
          m[i + 1] = t * b * slope;
        }
      }
    }

    path.moveTo(px[0], py[0]);
    for (var i = 0; i < n - 1; i++) {
      final seg = dx[i] / 3.0;
      final cp1y = (py[i] + m[i] * seg).clamp(minY, maxY);
      final cp2y = (py[i + 1] - m[i + 1] * seg).clamp(minY, maxY);
      path.cubicTo(
        px[i] + seg,
        cp1y,
        px[i + 1] - seg,
        cp2y,
        px[i + 1],
        py[i + 1],
      );
    }
  }

  static bool _seriesChanged(
    List<(double, double)> a,
    List<(double, double)> b,
  ) {
    if (identical(a, b)) return false;
    final len = a.length;
    if (len != b.length) return true;
    if (len == 0) return false;
    return a.last != b.last || a.first != b.first || a[len >> 1] != b[len >> 1];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    if (width <= 0 || height <= 0) return;

    _gridPaint.color = gridColor;
    for (var r = 1; r <= 2; r++) {
      final y = (height / 3.0) * r;
      _drawDashedLine(
        canvas,
        Offset(0, y),
        Offset(width, y),
        _gridPaint,
        dash: 2,
        gap: 3,
      );
    }
    for (var c = 1; c <= 5; c++) {
      final x = (width / 6.0) * c;
      _drawDashedLine(
        canvas,
        Offset(x, 0),
        Offset(x, height),
        _gridPaint,
        dash: 2,
        gap: 3,
      );
    }

    if (points.length < 2 || peak <= 0) return;

    final prepared = smoothThroughputPoints(points);
    if (prepared.length < 2) return;

    var maxVal = peak;
    for (var i = 0; i < prepared.length; i++) {
      if (prepared[i].$2 > maxVal) maxVal = prepared[i].$2;
    }
    maxVal *= 1.16;

    const padLeft = 3.0;
    const padRight = 5.0;
    const padTop = 6.0;
    const padBottom = 2.0;
    final drawW = max(1.0, width - padLeft - padRight);
    final drawH = max(1.0, height - padTop - padBottom);

    if (points.length >= 3 && avg > 0) {
      final avgY = (height - padBottom - (avg / maxVal) * drawH).clamp(
        padTop,
        height - padBottom,
      );
      _avgPaint.color = color.withValues(alpha: isDark ? 0.45 : 0.38);
      _drawDashedLine(
        canvas,
        Offset(0, avgY),
        Offset(width, avgY),
        _avgPaint,
        dash: 3,
        gap: 3,
      );
    }

    final n = prepared.length;
    final px = List<double>.filled(n, 0.0);
    final py = List<double>.filled(n, 0.0);
    var minY = height;
    for (var i = 0; i < n; i++) {
      final pt = prepared[i];
      px[i] = padLeft + pt.$1 * drawW;
      final y = (height - padBottom - (pt.$2 / maxVal) * drawH).clamp(
        padTop * 0.5,
        height - padBottom,
      );
      py[i] = y;
      if (y < minY) minY = y;
    }

    _strokePath.reset();
    _fillPath.reset();
    _buildMonotoneSpline(_strokePath, px, py, padTop * 0.5, height - padBottom);

    _fillPath
      ..addPath(_strokePath, Offset.zero)
      ..lineTo(px[n - 1], height)
      ..lineTo(px[0], height)
      ..close();

    _fillPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color.withValues(alpha: isDark ? 0.30 : 0.22),
        color.withValues(alpha: 0.01),
      ],
    ).createShader(Rect.fromLTRB(0, minY, width, height));
    canvas.drawPath(_fillPath, _fillPaint);

    _strokePaint.color = color;
    canvas.drawPath(_strokePath, _strokePaint);

    final lastOffset = Offset(px[n - 1], py[n - 1]);
    _dotPaint.color = color.withValues(alpha: active ? 0.28 : 0.18);
    canvas.drawCircle(lastOffset, 4.5, _dotPaint);
    _dotPaint.color = color;
    canvas.drawCircle(lastOffset, 2.2, _dotPaint);
  }

  @override
  bool shouldRepaint(_ThroughputLanePainter oldDelegate) {
    return _seriesChanged(oldDelegate.points, points) ||
        oldDelegate.peak != peak ||
        oldDelegate.avg != avg ||
        oldDelegate.color != color ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.active != active;
  }
}
