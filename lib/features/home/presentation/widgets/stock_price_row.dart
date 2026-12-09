import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';

import 'stock_sparkline.dart';

/// Reusable per-symbol stock row subscribing exclusively to its symbol's
/// [ValueNotifier<StockQuote>] so unrelated rows do not rebuild on price ticks.
class StockPriceRow extends StatelessWidget {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;

  const StockPriceRow({
    super.key,
    required this.instrument,
    required this.marketData,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final staticLeading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _InstrumentBadge(instrument: instrument),
        const SizedBox(width: 10),
        SizedBox(
          width: 88,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                instrument.homePrimaryTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 13.5,
                  color: colors.textPrimary,
                ),
              ),
              if (instrument.homeSubtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  instrument.homeSubtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10,
                    height: 1.2,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    const staticWatchlistButton = _WatchlistIconButton();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        children: [
          staticLeading,
          const SizedBox(width: 6),
          Expanded(
            child: ValueListenableBuilder<StockQuote>(
              valueListenable: marketData.quoteFor(instrument.symbol),
              builder: (context, quote, _) {
                return _LiveQuoteMetrics(quote: quote);
              },
            ),
          ),
          const SizedBox(width: 8),
          staticWatchlistButton,
        ],
      ),
    );
  }
}

class _LiveQuoteMetrics extends StatelessWidget {
  final StockQuote quote;

  const _LiveQuoteMetrics({required this.quote});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPositive = quote.changePaise >= 0;
    final trendColor = isPositive ? colors.positive : colors.negative;

    return Row(
      children: [
        Expanded(
          child: Center(
            child: StockSparkline(
              pricesPaise: quote.recentPricesPaise,
              color: trendColor,
              width: 50,
              height: 22,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              MoneyFormatter.formatPaise(quote.lastPricePaise),
              style: AppTypography.numericMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              MoneyFormatter.formatSignedPercent(quote.changePercent),
              style: AppTypography.numericSmall.copyWith(color: trendColor),
            ),
          ],
        ),
      ],
    );
  }
}

class _StockLogoResolver {
  _StockLogoResolver._();

  static Future<Set<String>>? _assetSetFuture;

  static Future<Set<String>> _loadAssets() {
    return _assetSetFuture ??= AssetManifest.loadFromAssetBundle(rootBundle)
        .then((manifest) => manifest.listAssets().toSet())
        .catchError((_) => <String>{});
  }

  static Future<String?> resolve(InstrumentDefinition instrument) async {
    final assets = await _loadAssets();
    if (assets.isEmpty) return null;

    final explicit = instrument.logoAssetPath;
    if (explicit != null && assets.contains(explicit)) {
      return explicit;
    }

    final slug = instrument.symbol.toLowerCase();
    const dirs = ['assets/images/stocks', 'assets/icons'];
    const exts = ['png', 'jpg', 'jpeg', 'webp'];
    for (final dir in dirs) {
      for (final ext in exts) {
        final candidate = '$dir/$slug.$ext';
        if (assets.contains(candidate)) {
          return candidate;
        }
      }
    }
    return null;
  }
}

class _InstrumentBadge extends StatelessWidget {
  final InstrumentDefinition instrument;

  const _InstrumentBadge({required this.instrument});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _StockLogoResolver.resolve(instrument),
      builder: (context, snapshot) {
        final assetPath = snapshot.data;
        if (assetPath != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              assetPath,
              width: 38,
              height: 38,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _FallbackBadge(instrument: instrument),
            ),
          );
        }
        return _FallbackBadge(instrument: instrument);
      },
    );
  }
}

class _FallbackBadge extends StatelessWidget {
  final InstrumentDefinition instrument;

  const _FallbackBadge({required this.instrument});

  @override
  Widget build(BuildContext context) {
    final isHdfc = instrument.symbol == 'HDFCBANK';
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: instrument.badgeColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: isHdfc
          ? SizedBox(
              width: 20,
              height: 20,
              child: CustomPaint(painter: _HdfcMarkPainter()),
            )
          : Text(
              instrument.badgeText,
              maxLines: 1,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.white,
                fontWeight: AppTypography.bold,
                fontSize: instrument.badgeText.length > 4 ? 9.5 : 11,
                letterSpacing: 0.2,
              ),
            ),
    );
  }
}

class _HdfcMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final whitePaint = Paint()..color = AppColors.white;
    final redCenter = Paint()..color = const Color(0xFF004C8F);

    final redPaint = Paint()..color = const Color(0xFFD31920);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.1, h * 0.1, w * 0.8, h * 0.8),
      whitePaint,
    );
    canvas.drawRect(Rect.fromLTWH(w * 0.42, 0, w * 0.16, h), redPaint);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.42, w, h * 0.16), redPaint);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.34, h * 0.34, w * 0.32, h * 0.32),
      redCenter,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WatchlistIconButton extends StatelessWidget {
  const _WatchlistIconButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: 'Add to watchlist',
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Icon(
          Icons.bookmark_add_outlined,
          size: 18,
          color: colors.accentText,
        ),
      ),
    );
  }
}
