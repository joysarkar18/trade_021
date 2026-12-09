import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Compact live sparkline chart rendered with a glowing trend stroke and area fill.
class StockSparkline extends StatelessWidget {
  final List<int> pricesPaise;
  final Color color;
  final double width;
  final double height;

  const StockSparkline({
    super.key,
    required this.pricesPaise,
    required this.color,
    this.width = 62,
    this.height = 28,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _StockSparklinePainter(
          pricesPaise: pricesPaise,
          color: color,
        ),
      ),
    );
  }
}

class _StockSparklinePainter extends CustomPainter {
  final List<int> pricesPaise;
  final Color color;

  _StockSparklinePainter({
    required this.pricesPaise,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (pricesPaise.length < 2) return;

    var minVal = pricesPaise.first;
    var maxVal = pricesPaise.first;
    for (final val in pricesPaise) {
      minVal = math.min(minVal, val);
      maxVal = math.max(maxVal, val);
    }

    final span = math.max(1, maxVal - minVal);
    const verticalPad = 3.0;
    final usableHeight = math.max(4.0, size.height - verticalPad * 2);
    final stepX = size.width / (pricesPaise.length - 1);

    final points = <Offset>[];
    for (var i = 0; i < pricesPaise.length; i++) {
      final normalized = (pricesPaise[i] - minVal) / span;
      final x = i * stepX;
      final y = verticalPad + usableHeight * (1 - normalized);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.28),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _StockSparklinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.pricesPaise != pricesPaise;
  }
}
