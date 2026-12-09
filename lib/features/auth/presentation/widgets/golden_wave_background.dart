import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';

/// Decorative sweeping golden wave ribbons anchored at the bottom of the screen.
class GoldenWaveBackground extends StatelessWidget {
  const GoldenWaveBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IgnorePointer(
      child: CustomPaint(
        painter: _GoldenWavePainter(
          strokeColor: colors.waveStroke,
          fillStartColor: colors.waveFillStart,
          fillEndColor: colors.waveFillEnd,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _GoldenWavePainter extends CustomPainter {
  final Color strokeColor;
  final Color fillStartColor;
  final Color fillEndColor;

  _GoldenWavePainter({
    required this.strokeColor,
    required this.fillStartColor,
    required this.fillEndColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;

    // Primary sweeping upper wave from bottom-left rising toward mid-right.
    final upperWave = Path()
      ..moveTo(0, h * 0.96)
      ..cubicTo(
        w * 0.28,
        h * 0.91,
        w * 0.56,
        h * 0.87,
        w,
        h * 0.72,
      );

    final upperFill = Path.from(upperWave)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final upperFillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          fillStartColor.withValues(alpha: fillStartColor.a * 0.85),
          fillEndColor,
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.70, w, h * 0.30));

    canvas.drawPath(upperFill, upperFillPaint);

    // Soft secondary ribbon curving upward from left to right.
    final secondaryWave = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(
        w * 0.24,
        h * 0.83,
        w * 0.42,
        h * 0.93,
        w,
        h * 0.95,
      );

    final secondaryFill = Path.from(secondaryWave)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final secondaryFillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomCenter,
        colors: [
          fillStartColor,
          fillEndColor,
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.82, w, h * 0.18));

    canvas.drawPath(secondaryFill, secondaryFillPaint);

    // Subtle tertiary mid-ribbon for layered depth.
    final tertiaryWave = Path()
      ..moveTo(w * 0.08, h)
      ..cubicTo(
        w * 0.38,
        h * 0.91,
        w * 0.68,
        h * 0.82,
        w,
        h * 0.80,
      );

    final glowStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = strokeColor.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final primaryStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          strokeColor.withValues(alpha: 0.15),
          strokeColor.withValues(alpha: 0.85),
          strokeColor.withValues(alpha: 0.45),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.70, w, h * 0.30));

    final secondaryStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          strokeColor.withValues(alpha: 0.08),
          strokeColor.withValues(alpha: 0.75),
          strokeColor.withValues(alpha: 0.20),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.80, w, h * 0.20));

    canvas.drawPath(upperWave, glowStrokePaint);
    canvas.drawPath(upperWave, primaryStrokePaint);

    canvas.drawPath(secondaryWave, glowStrokePaint);
    canvas.drawPath(secondaryWave, secondaryStrokePaint);

    canvas.drawPath(
      tertiaryWave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = strokeColor.withValues(alpha: 0.28),
    );
  }

  @override
  bool shouldRepaint(covariant _GoldenWavePainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.fillStartColor != fillStartColor ||
        oldDelegate.fillEndColor != fillEndColor;
  }
}
