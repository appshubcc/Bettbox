part of '../profile_info.dart';

class _UsageBar extends StatelessWidget {
  final double value;
  final double height;

  const _UsageBar({required this.value, required this.height});

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final radius = BorderRadius.circular(height / 2);
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        alignment: Alignment.centerLeft,
        color: primary.withValues(alpha: 0.15),
        child: FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: primary, borderRadius: radius),
          ),
        ),
      ),
    );
  }
}

class _SegmentBar extends StatelessWidget {
  final List<double> segments;
  final double height;

  const _SegmentBar({required this.segments, required this.height});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (index, segment) in segments.indexed) ...[
          if (index > 0) const SizedBox(width: 3),
          Expanded(
            child: _UsageBar(value: segment, height: height),
          ),
        ],
      ],
    );
  }
}

class _UsageRing extends StatelessWidget {
  final List<double> segments;

  const _UsageRing({required this.segments});

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    return CustomPaint(
      painter: _UsageRingPainter(
        segments: segments,
        color: primary,
        trackColor: primary.withValues(alpha: 0.15),
      ),
    );
  }
}

class _UsageRingPainter extends CustomPainter {
  final List<double> segments;
  final Color color;
  final Color trackColor;

  const _UsageRingPainter({
    required this.segments,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 5.0;
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final isMulti = segments.length > 1;
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = isMulti ? StrokeCap.butt : StrokeCap.round;
    final track = stroke(trackColor);
    final fill = stroke(color);
    if (segments.isEmpty) {
      canvas.drawArc(rect, 0, math.pi * 2, false, track);
      return;
    }
    final gap = isMulti ? 0.14 : 0.0;
    final sweep = (math.pi * 2 - gap * segments.length) / segments.length;
    var start = -math.pi / 2 + gap / 2;
    for (final segment in segments) {
      canvas.drawArc(rect, start, sweep, false, track);
      if (segment > 0) {
        canvas.drawArc(rect, start, sweep * segment, false, fill);
      }
      start += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(_UsageRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      !listEquals(oldDelegate.segments, segments);
}
