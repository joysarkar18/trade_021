import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';

/// Shared rounded stock logo widget using [InstrumentDefinition.logoAssetPath]
/// from [Assets] with a clean colored monogram fallback.
class StockLogo extends StatelessWidget {
  final InstrumentDefinition instrument;
  final double size;
  final double borderRadius;

  const StockLogo({
    super.key,
    required this.instrument,
    this.size = 38,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = instrument.logoAssetPath;
    if (assetPath == null || assetPath.isEmpty) {
      return _FallbackBadge(
        instrument: instrument,
        size: size,
        borderRadius: borderRadius,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _FallbackBadge(
          instrument: instrument,
          size: size,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}

class _FallbackBadge extends StatelessWidget {
  final InstrumentDefinition instrument;
  final double size;
  final double borderRadius;

  const _FallbackBadge({
    required this.instrument,
    required this.size,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: instrument.badgeColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Text(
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
