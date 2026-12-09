import 'package:material_ui/material_ui.dart';

/// Immutable metadata definition for a supported tradable instrument.
class InstrumentDefinition {
  final String symbol;
  final String displayName;
  final String homePrimaryTitle;
  final String? homeSubtitle;
  final String badgeText;
  final Color badgeColor;
  final String? logoAssetPath;
  final String sector;
  final int initialPricePaise;
  final int previousClosePaise;
  final bool isTradable;

  const InstrumentDefinition({
    required this.symbol,
    required this.displayName,
    required this.homePrimaryTitle,
    this.homeSubtitle,
    required this.badgeText,
    required this.badgeColor,
    this.logoAssetPath,
    required this.sector,
    required this.initialPricePaise,
    required this.previousClosePaise,
    this.isTradable = true,
  });
}
