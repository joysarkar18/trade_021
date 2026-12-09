import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/stock_detail/domain/entities/stock_candle.dart';

typedef ChartPinchCallback = void Function({
  required int baseStartIndex,
  required int baseVisibleCount,
  required double scale,
  required double focalRatio,
});

/// Interactive financial OHLC candlestick & volume chart with smooth line mode,
/// right-side price axis, live price marker, pinch/scroll zoom, horizontal pan,
/// and touch crosshair scrubbing.
class CandlestickChart extends StatefulWidget {
  final List<StockCandle> candles;
  final int visibleStartIndex;
  final int totalCandlesCount;
  final ChartDisplayMode displayMode;
  final int livePricePaise;
  final bool isDayPositive;
  final int? selectedIndex;
  final ValueChanged<int?> onScrubIndexChanged;
  final ChartPinchCallback? onPinchZoom;
  final ValueChanged<int>? onPanToStart;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onResetZoom;
  final double height;

  const CandlestickChart({
    super.key,
    required this.candles,
    required this.visibleStartIndex,
    required this.totalCandlesCount,
    required this.displayMode,
    required this.livePricePaise,
    required this.isDayPositive,
    required this.selectedIndex,
    required this.onScrubIndexChanged,
    this.onPinchZoom,
    this.onPanToStart,
    this.onZoomIn,
    this.onZoomOut,
    this.onResetZoom,
    this.height = 330,
  });

  @override
  State<CandlestickChart> createState() => _CandlestickChartState();
}

class _CandlestickChartState extends State<CandlestickChart> {
  static const double _rightAxisWidth = 54;
  static const double _topPadding = 12;
  static const double _bottomPadding = 8;

  int _gestureBaseStart = 0;
  int _gestureBaseCount = 0;
  double _panStartDx = 0;
  bool _isPinching = false;

  int? _indexForLocalDx(double localDx, double totalWidth) {
    if (widget.candles.isEmpty) return null;
    final plotWidth = math.max(1.0, totalWidth - _rightAxisWidth);
    final clampedX = localDx.clamp(0.0, plotWidth);
    final step = plotWidth / widget.candles.length;
    final rawIndex = (clampedX / step).floor();
    return rawIndex.clamp(0, widget.candles.length - 1);
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _gestureBaseStart = widget.visibleStartIndex;
    _gestureBaseCount = widget.candles.length;
    _panStartDx = details.localFocalPoint.dx;
    _isPinching = details.pointerCount >= 2;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details, double totalWidth) {
    if (widget.candles.isEmpty) return;
    final plotWidth = math.max(1.0, totalWidth - _rightAxisWidth);

    if (details.pointerCount >= 2 || (details.scale - 1.0).abs() > 0.02) {
      _isPinching = true;
      final focalRatio = (details.localFocalPoint.dx / plotWidth).clamp(0.0, 1.0);
      widget.onPinchZoom?.call(
        baseStartIndex: _gestureBaseStart,
        baseVisibleCount: _gestureBaseCount,
        scale: details.scale,
        focalRatio: focalRatio,
      );
      return;
    }

    if (_isPinching) return;

    // 1-finger horizontal drag pans across candle history if zoomed in,
    // or scrubs crosshair if already showing the entire candle history.
    if (widget.candles.length < widget.totalCandlesCount &&
        widget.onPanToStart != null) {
      final dx = details.localFocalPoint.dx - _panStartDx;
      final candlePx = plotWidth / math.max(1, widget.candles.length);
      final deltaCandles = (dx / candlePx).round();
      // Dragging right reveals older (left) candles -> subtract deltaCandles.
      widget.onPanToStart!(_gestureBaseStart - deltaCandles);
    } else {
      widget.onScrubIndexChanged(
        _indexForLocalDx(details.localFocalPoint.dx, totalWidth),
      );
    }
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _isPinching = false;
    if (widget.candles.length >= widget.totalCandlesCount) {
      widget.onScrubIndexChanged(null);
    }
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (event.scrollDelta.dy < 0) {
      widget.onZoomIn?.call();
    } else if (event.scrollDelta.dy > 0) {
      widget.onZoomOut?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Listener(
          onPointerSignal: _handlePointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) =>
                widget.onScrubIndexChanged(_indexForLocalDx(d.localPosition.dx, width)),
            onTapUp: (_) => widget.onScrubIndexChanged(null),
            onDoubleTap: widget.onResetZoom,
            onScaleStart: _handleScaleStart,
            onScaleUpdate: (d) => _handleScaleUpdate(d, width),
            onScaleEnd: _handleScaleEnd,
            onLongPressStart: (d) =>
                widget.onScrubIndexChanged(_indexForLocalDx(d.localPosition.dx, width)),
            onLongPressMoveUpdate: (d) =>
                widget.onScrubIndexChanged(_indexForLocalDx(d.localPosition.dx, width)),
            onLongPressEnd: (_) => widget.onScrubIndexChanged(null),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: CustomPaint(
                painter: _CandlestickChartPainter(
                  candles: widget.candles,
                  displayMode: widget.displayMode,
                  livePricePaise: widget.livePricePaise,
                  isDayPositive: widget.isDayPositive,
                  selectedIndex: widget.selectedIndex,
                  colors: colors,
                  rightAxisWidth: _rightAxisWidth,
                  topPadding: _topPadding,
                  bottomPadding: _bottomPadding,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CandlestickChartPainter extends CustomPainter {
  final List<StockCandle> candles;
  final ChartDisplayMode displayMode;
  final int livePricePaise;
  final bool isDayPositive;
  final int? selectedIndex;
  final AppThemeColors colors;
  final double rightAxisWidth;
  final double topPadding;
  final double bottomPadding;

  _CandlestickChartPainter({
    required this.candles,
    required this.displayMode,
    required this.livePricePaise,
    required this.isDayPositive,
    required this.selectedIndex,
    required this.colors,
    required this.rightAxisWidth,
    required this.topPadding,
    required this.bottomPadding,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    final plotWidth = math.max(1.0, size.width - rightAxisWidth);
    final totalUsableHeight =
        math.max(40.0, size.height - topPadding - bottomPadding);
    final volumeZoneHeight = totalUsableHeight * 0.18;
    final priceZoneHeight = totalUsableHeight - volumeZoneHeight - 8;
    final priceTop = topPadding;
    final priceBottom = priceTop + priceZoneHeight;
    final volumeBottom = size.height - bottomPadding;

    var minPaise = candles.first.lowPaise;
    var maxPaise = candles.first.highPaise;
    var maxVol = candles.first.volume;
    for (final c in candles) {
      minPaise = math.min(minPaise, c.lowPaise);
      maxPaise = math.max(maxPaise, c.highPaise);
      maxVol = math.max(maxVol, c.volume);
    }
    minPaise = math.min(minPaise, livePricePaise);
    maxPaise = math.max(maxPaise, livePricePaise);

    final rawSpan = math.max(100, maxPaise - minPaise);
    final paddedMin = minPaise - (rawSpan * 0.08).round();
    final paddedMax = maxPaise + (rawSpan * 0.08).round();
    final span = math.max(1, paddedMax - paddedMin);

    double yForPaise(int paise) {
      final norm = (paise - paddedMin) / span;
      return priceBottom - (norm * priceZoneHeight);
    }

    // 1. Horizontal gridlines & right-side price axis labels.
    final gridPaint = Paint()
      ..color = colors.border.withValues(alpha: 0.48)
      ..strokeWidth = 0.8;

    const gridSteps = 4;
    for (var i = 0; i <= gridSteps; i++) {
      final t = i / gridSteps;
      final y = priceTop + priceZoneHeight * t;
      _drawDashedLine(
        canvas,
        Offset(0, y),
        Offset(plotWidth, y),
        gridPaint,
        dashWidth: 3,
        gapWidth: 4,
      );

      final priceValue = (paddedMax - span * t).round();
      _drawAxisLabel(
        canvas,
        _formatAxisPrice(priceValue),
        Offset(plotWidth + 6, y),
        colors.textSecondary,
      );
    }

    final slotWidth = plotWidth / candles.length;
    final candleWidth = math.max(2.6, math.min(9.5, slotWidth * 0.62));

    // 2. Volume histogram bars along the bottom band.
    final safeMaxVol = math.max(1, maxVol);
    for (var i = 0; i < candles.length; i++) {
      final c = candles[i];
      final barHeight =
          math.max(2.0, (c.volume / safeMaxVol) * volumeZoneHeight);
      final centerX = slotWidth * i + slotWidth / 2;
      final volColor = c.isBullish ? colors.positive : colors.negative;
      final volPaint = Paint()
        ..color = volColor.withValues(alpha: 0.24)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            centerX - candleWidth / 2,
            volumeBottom - barHeight,
            candleWidth,
            barHeight,
          ),
          const Radius.circular(1.2),
        ),
        volPaint,
      );
    }

    // 3. Candlesticks OR smooth area line.
    if (displayMode == ChartDisplayMode.candles) {
      for (var i = 0; i < candles.length; i++) {
        final c = candles[i];
        final centerX = slotWidth * i + slotWidth / 2;
        final isBull = c.isBullish;
        final color = isBull ? colors.positive : colors.negative;

        final yHigh = yForPaise(c.highPaise);
        final yLow = yForPaise(c.lowPaise);
        final yOpen = yForPaise(c.openPaise);
        final yClose = yForPaise(c.closePaise);

        final wickPaint = Paint()
          ..color = color
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(centerX, yHigh), Offset(centerX, yLow), wickPaint);

        final bodyTop = math.min(yOpen, yClose);
        final bodyBottom = math.max(yOpen, yClose);
        final bodyHeight = math.max(2.0, bodyBottom - bodyTop);

        final bodyPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              centerX - candleWidth / 2,
              bodyTop,
              candleWidth,
              bodyHeight,
            ),
            const Radius.circular(1.2),
          ),
          bodyPaint,
        );
      }
    } else {
      final lineColor = isDayPositive ? colors.positive : colors.negative;
      final points = <Offset>[];
      for (var i = 0; i < candles.length; i++) {
        final centerX = slotWidth * i + slotWidth / 2;
        points.add(Offset(centerX, yForPaise(candles[i].closePaise)));
      }

      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final fillPath = Path.from(path)
        ..lineTo(points.last.dx, priceBottom)
        ..lineTo(points.first.dx, priceBottom)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.28),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, priceTop, plotWidth, priceZoneHeight));
      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);
    }

    // 4. Live LTP dashed line + axis badge pill.
    final liveY = yForPaise(livePricePaise).clamp(priceTop, priceBottom);
    final liveColor = isDayPositive ? colors.positive : colors.negative;
    _drawDashedLine(
      canvas,
      Offset(0, liveY),
      Offset(plotWidth, liveY),
      Paint()
        ..color = liveColor.withValues(alpha: 0.72)
        ..strokeWidth = 1.0,
      dashWidth: 4,
      gapWidth: 4,
    );
    _drawLivePriceBadge(
      canvas,
      _formatAxisPrice(livePricePaise),
      Offset(plotWidth + 3, liveY),
      liveColor,
      rightAxisWidth - 4,
    );

    // 5. Interactive touch crosshair.
    final activeIdx = selectedIndex;
    if (activeIdx != null && activeIdx >= 0 && activeIdx < candles.length) {
      final candle = candles[activeIdx];
      final cx = slotWidth * activeIdx + slotWidth / 2;
      final cy = yForPaise(candle.closePaise).clamp(priceTop, priceBottom);

      final crosshairPaint = Paint()
        ..color = colors.accent.withValues(alpha: 0.85)
        ..strokeWidth = 1.0;

      _drawDashedLine(
        canvas,
        Offset(cx, priceTop),
        Offset(cx, volumeBottom),
        crosshairPaint,
        dashWidth: 3,
        gapWidth: 3,
      );
      _drawDashedLine(
        canvas,
        Offset(0, cy),
        Offset(plotWidth, cy),
        crosshairPaint,
        dashWidth: 3,
        gapWidth: 3,
      );

      canvas.drawCircle(
        Offset(cx, cy),
        4.5,
        Paint()..color = colors.accent,
      );
      canvas.drawCircle(
        Offset(cx, cy),
        2.0,
        Paint()..color = colors.surface,
      );
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dashWidth,
    required double gapWidth,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance <= 0) return;

    final ux = dx / distance;
    final uy = dy / distance;
    var covered = 0.0;

    while (covered < distance) {
      final segmentEnd = math.min(distance, covered + dashWidth);
      canvas.drawLine(
        Offset(start.dx + ux * covered, start.dy + uy * covered),
        Offset(start.dx + ux * segmentEnd, start.dy + uy * segmentEnd),
        paint,
      );
      covered += dashWidth + gapWidth;
    }
  }

  void _drawAxisLabel(
    Canvas canvas,
    String text,
    Offset rightOriginCenterY,
    Color textColor,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTypography.numericSmall.copyWith(
          fontSize: 10,
          color: textColor,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: rightAxisWidth - 6);

    tp.paint(
      canvas,
      Offset(rightOriginCenterY.dx, rightOriginCenterY.dy - tp.height / 2),
    );
  }

  void _drawLivePriceBadge(
    Canvas canvas,
    String text,
    Offset leftCenter,
    Color badgeColor,
    double maxWidth,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTypography.numericSmall.copyWith(
          fontSize: 10,
          fontWeight: AppTypography.semiBold,
          color: AppColors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: maxWidth - 8);

    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        leftCenter.dx,
        leftCenter.dy - (tp.height + 6) / 2,
        math.min(maxWidth, tp.width + 10),
        tp.height + 6,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(badgeRect, Paint()..color = badgeColor);
    tp.paint(
      canvas,
      Offset(badgeRect.left + 5, badgeRect.top + 3),
    );
  }

  String _formatAxisPrice(int paise) {
    final rupees = paise / 100.0;
    return rupees >= 1000 ? rupees.toStringAsFixed(0) : rupees.toStringAsFixed(1);
  }

  @override
  bool shouldRepaint(covariant _CandlestickChartPainter oldDelegate) {
    return oldDelegate.candles != candles ||
        oldDelegate.displayMode != displayMode ||
        oldDelegate.livePricePaise != livePricePaise ||
        oldDelegate.isDayPositive != isDayPositive ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.colors != colors;
  }
}
