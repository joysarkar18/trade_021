import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';

/// Market summary card displaying live NIFTY 50 & SENSEX readings with a
/// clean architectural BSE tower vector illustration.
class IndexSummaryCard extends StatelessWidget {
  final MarketDataRepository marketData;

  const IndexSummaryCard({
    super.key,
    required this.marketData,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned(
              right: 8,
              bottom: 0,
              child: IgnorePointer(
                child: SizedBox(
                  width: 72,
                  height: 80,
                  child: CustomPaint(
                    painter: _BseTowerPainter(
                      highlightColor: AppColors.goldBright,
                      midGoldColor: AppColors.gold,
                      deepGoldColor: AppColors.goldDark,
                      bronzeShadowColor: AppColors.goldDeep,
                      glassColor: isDark
                          ? const Color(0xFF1D1911)
                          : const Color(0xFF4A3D24),
                      cardBackgroundColor: colors.stockCardBackground,
                      isDark: isDark,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Market Open',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11,
                          color: colors.positive,
                          fontWeight: AppTypography.semiBold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '10:15 AM · IST',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(
                          child: _IndexQuoteColumn(
                            listenable: marketData.indexFor('NIFTY50'),
                          ),
                        ),
                        Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          color: colors.border,
                        ),
                        Flexible(
                          child: _IndexQuoteColumn(
                            listenable: marketData.indexFor('SENSEX'),
                          ),
                        ),
                        const SizedBox(width: 64),
                      ],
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
}

class _IndexQuoteColumn extends StatelessWidget {
  final ValueListenable<MarketIndexQuote> listenable;

  const _IndexQuoteColumn({required this.listenable});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<MarketIndexQuote>(
      valueListenable: listenable,
      builder: (context, index, _) {
        final isPositive = index.changeHundredths >= 0;
        final trendColor = isPositive ? colors.positive : colors.negative;
        final arrow = isPositive ? '▲' : '▼';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              index.label,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11,
                color: colors.textSecondary,
                fontWeight: AppTypography.medium,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              MoneyFormatter.formatIndexValue(index.valueHundredths),
              style: AppTypography.numericLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '$arrow ${MoneyFormatter.formatSignedPoints(index.changeHundredths)} (${MoneyFormatter.formatSignedPercent(index.changePercent)})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.numericSmall.copyWith(
                fontSize: 10.5,
                color: trendColor,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Crisp vector illustration of the stepped BSE tower and curved crescent wing.
class _BseTowerPainter extends CustomPainter {
  final Color highlightColor;
  final Color midGoldColor;
  final Color deepGoldColor;
  final Color bronzeShadowColor;
  final Color glassColor;
  final Color cardBackgroundColor;
  final bool isDark;

  _BseTowerPainter({
    required this.highlightColor,
    required this.midGoldColor,
    required this.deepGoldColor,
    required this.bronzeShadowColor,
    required this.glassColor,
    required this.cardBackgroundColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --------------------------------------------------------
    // 1. Curved crescent right wing extending cleanly to the base
    // --------------------------------------------------------
    final wingTopCurve = Path()
      ..moveTo(w * 0.52, h * 0.16)
      ..quadraticBezierTo(w * 0.68, h * 0.35, w * 0.90, h * 0.38);

    final wingBody = Path()
      ..moveTo(w * 0.52, h)
      ..lineTo(w * 0.52, h * 0.16)
      ..quadraticBezierTo(w * 0.68, h * 0.35, w * 0.90, h * 0.38)
      ..lineTo(w * 0.92, h)
      ..close();

    canvas.drawPath(wingBody, Paint()..color = glassColor);

    canvas.save();
    canvas.clipPath(wingBody);
    for (var i = 1; i < 8; i++) {
      final t = i * 0.105;
      final yLeft = h * (0.16 + t);
      final yCtrl = h * (0.35 + t * 0.95);
      final yRight = h * (0.38 + t * 0.88);

      final rib = Path()
        ..moveTo(w * 0.51, yLeft)
        ..quadraticBezierTo(w * 0.68, yCtrl, w * 0.92, yRight);

      canvas.drawPath(
        rib,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              midGoldColor,
              deepGoldColor,
              bronzeShadowColor,
            ],
          ).createShader(Rect.fromLTWH(w * 0.50, yLeft, w * 0.44, h * 0.25)),
      );
    }
    canvas.restore();

    // Crisp unclipped top curved rim of the crescent wing.
    canvas.drawPath(
      wingTopCurve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            highlightColor,
            midGoldColor,
            deepGoldColor,
          ],
        ).createShader(Rect.fromLTWH(w * 0.52, h * 0.16, w * 0.38, h * 0.24)),
    );

    // Right vertical framing column of the curved wing.
    final wingEndColumn = Path()
      ..moveTo(w * 0.875, h * 0.375)
      ..lineTo(w * 0.915, h * 0.38)
      ..lineTo(w * 0.935, h)
      ..lineTo(w * 0.895, h)
      ..close();
    canvas.drawPath(
      wingEndColumn,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [midGoldColor, deepGoldColor, bronzeShadowColor],
        ).createShader(Rect.fromLTWH(w * 0.87, h * 0.37, w * 0.07, h * 0.63)),
    );

    // --------------------------------------------------------
    // 2. Left stepped fin + shadow slot
    // --------------------------------------------------------
    final leftFin = Path()
      ..moveTo(w * 0.14, h)
      ..lineTo(w * 0.22, h * 0.18)
      ..lineTo(w * 0.31, h * 0.145)
      ..lineTo(w * 0.29, h)
      ..close();

    canvas.drawPath(
      leftFin,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [midGoldColor, deepGoldColor, bronzeShadowColor],
        ).createShader(Rect.fromLTWH(w * 0.14, h * 0.14, w * 0.18, h * 0.86)),
    );

    final shadowSlot = Path()
      ..moveTo(w * 0.29, h)
      ..lineTo(w * 0.31, h * 0.145)
      ..lineTo(w * 0.365, h * 0.105)
      ..lineTo(w * 0.365, h)
      ..close();
    canvas.drawPath(shadowSlot, Paint()..color = glassColor);

    // --------------------------------------------------------
    // 3. Main central sunlit 3D spine
    // --------------------------------------------------------
    final spineLeft = Path()
      ..moveTo(w * 0.35, h)
      ..lineTo(w * 0.365, h * 0.095)
      ..lineTo(w * 0.44, h * 0.05)
      ..lineTo(w * 0.44, h)
      ..close();

    canvas.drawPath(
      spineLeft,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [highlightColor, midGoldColor, deepGoldColor],
        ).createShader(Rect.fromLTWH(w * 0.35, h * 0.05, w * 0.10, h * 0.95)),
    );

    final spineRight = Path()
      ..moveTo(w * 0.44, h * 0.05)
      ..lineTo(w * 0.545, h * 0.115)
      ..lineTo(w * 0.56, h)
      ..lineTo(w * 0.44, h)
      ..close();

    canvas.drawPath(
      spineRight,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [midGoldColor, deepGoldColor, bronzeShadowColor],
        ).createShader(Rect.fromLTWH(w * 0.44, h * 0.05, w * 0.12, h * 0.95)),
    );

    // Crisp sunlit ridge edge along the central corner.
    canvas.drawLine(
      Offset(w * 0.44, h * 0.052),
      Offset(w * 0.44, h * 0.94),
      Paint()
        ..color = highlightColor.withValues(alpha: 0.95)
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );

    // Vertical column of architectural window slots on the right tower face.
    final windowPaint = Paint()..color = glassColor;
    for (var i = 0; i < 8; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.488, h * (0.155 + i * 0.092), 2.3, 3.0),
          const Radius.circular(0.5),
        ),
        windowPaint,
      );
    }

    // --------------------------------------------------------
    // 4. Gentle bottom edge blend into the card background
    // --------------------------------------------------------
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.88, w, h * 0.12),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            cardBackgroundColor.withValues(alpha: 0),
            cardBackgroundColor.withValues(alpha: isDark ? 0.55 : 0.50),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.88, w, h * 0.12)),
    );
  }

  @override
  bool shouldRepaint(covariant _BseTowerPainter oldDelegate) {
    return oldDelegate.highlightColor != highlightColor ||
        oldDelegate.midGoldColor != midGoldColor ||
        oldDelegate.deepGoldColor != deepGoldColor ||
        oldDelegate.bronzeShadowColor != bronzeShadowColor ||
        oldDelegate.glassColor != glassColor ||
        oldDelegate.cardBackgroundColor != cardBackgroundColor ||
        oldDelegate.isDark != isDark;
  }
}
