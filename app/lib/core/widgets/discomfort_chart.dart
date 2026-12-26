import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class TrendPoint {
  const TrendPoint({required this.label, required this.value});
  final String label;
  final double value;
}

/// Smoothly animated custom-painted Discomfort Trend area line chart.
/// Wrapped in RepaintBoundary for 60/120fps rendering performance.
class DiscomfortTrendChart extends StatefulWidget {
  const DiscomfortTrendChart({super.key, required this.points});

  final List<TrendPoint> points;

  @override
  State<DiscomfortTrendChart> createState() => _DiscomfortTrendChartState();
}

class _DiscomfortTrendChartState extends State<DiscomfortTrendChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant DiscomfortTrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        children: [
          SizedBox(
            height: 146,
            child: AnimatedBuilder(
              animation: _progress,
              builder: (_, _) => CustomPaint(
                size: Size.infinite,
                painter: _TrendChartPainter(
                  points: widget.points,
                  progress: _progress.value,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 26, right: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: widget.points
                  .map(
                    (p) => Text(
                      p.label,
                      style: AppTypography.caption.copyWith(fontSize: 12),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  const _TrendChartPainter({
    required this.points,
    required this.progress,
  });

  final List<TrendPoint> points;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 28.0;
    const rightPad = 10.0;
    const topPad = 12.0;
    const bottomPad = 6.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = AppColors.chartGrid
      ..strokeWidth = 1;

    final labelStyle = AppTypography.caption.copyWith(fontSize: 11.5);
    for (final tick in [10, 5, 0]) {
      final y = topPad + chartHeight * (1 - tick / 10);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: '$tick', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    if (points.length < 2) return;

    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = leftPad + (chartWidth / (points.length - 1)) * i;
      final normalized = (points[i].value.clamp(0, 10)) / 10;
      final y = topPad + chartHeight * (1 - normalized * progress);
      coords.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 1; i < coords.length; i++) {
      linePath.lineTo(coords[i].dx, coords[i].dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(coords.last.dx, topPad + chartHeight)
      ..lineTo(coords.first.dx, topPad + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.chartFillTop, AppColors.chartFillBottom],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, strokePaint);

    final dotPaint = Paint()..color = AppColors.primary;
    for (final c in coords) {
      canvas.drawCircle(c, 4.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.points != points;
  }
}
