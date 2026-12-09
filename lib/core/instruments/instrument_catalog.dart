import 'package:material_ui/material_ui.dart';
import 'package:trade_021/generated/assets.dart';
import 'instrument_definition.dart';

/// Authoritative static definitions for the 10 assignment instruments.
const List<InstrumentDefinition> kAssignmentInstruments = <InstrumentDefinition>[
  InstrumentDefinition(
    symbol: 'TCS',
    displayName: 'Tata Consultancy Services',
    homePrimaryTitle: 'TCS',
    homeSubtitle: 'Tata Consultancy\nServices',
    badgeText: 'TCS',
    badgeColor: Color(0xFF0A66C2),
    logoAssetPath: Assets.imagesStocksTcs,
    sector: 'IT Services',
    initialPricePaise: 345000,
    previousClosePaise: 341314,
  ),
  InstrumentDefinition(
    symbol: 'INFY',
    displayName: 'Infosys Limited',
    homePrimaryTitle: 'Infosys',
    badgeText: 'INFY',
    badgeColor: Color(0xFF0A66C2),
    logoAssetPath: Assets.imagesStocksInfy,
    sector: 'IT Services',
    initialPricePaise: 162000,
    previousClosePaise: 160000,
  ),
  InstrumentDefinition(
    symbol: 'HDFCBANK',
    displayName: 'HDFC Bank Limited',
    homePrimaryTitle: 'HDFCBANK',
    homeSubtitle: 'HDFC Bank',
    badgeText: 'HDFC',
    badgeColor: Color(0xFFD31920),
    logoAssetPath: Assets.imagesStocksHdfcbank,
    sector: 'Banking',
    initialPricePaise: 178000,
    previousClosePaise: 178643,
  ),
  InstrumentDefinition(
    symbol: 'RELIANCE',
    displayName: 'Reliance Industries',
    homePrimaryTitle: 'Reliance',
    homeSubtitle: 'Industries',
    badgeText: 'RIL',
    badgeColor: Color(0xFF9E7B34),
    logoAssetPath: Assets.imagesStocksReliance,
    sector: 'Energy',
    initialPricePaise: 125000,
    previousClosePaise: 124477,
  ),
  InstrumentDefinition(
    symbol: 'ITC',
    displayName: 'ITC Limited',
    homePrimaryTitle: 'ITC Ltd.',
    badgeText: 'ITC',
    badgeColor: Color(0xFF0B62B8),
    logoAssetPath: Assets.imagesStocksItc,
    sector: 'FMCG',
    initialPricePaise: 47000,
    previousClosePaise: 47465,
  ),
  InstrumentDefinition(
    symbol: 'ICICIBANK',
    displayName: 'ICICI Bank Limited',
    homePrimaryTitle: 'ICICIBANK',
    homeSubtitle: 'ICICI Bank',
    badgeText: 'ICICI',
    badgeColor: Color(0xFFB45309),
    logoAssetPath: Assets.imagesStocksIcicibank,
    sector: 'Banking',
    initialPricePaise: 128500,
    previousClosePaise: 127400,
  ),
  InstrumentDefinition(
    symbol: 'SBIN',
    displayName: 'State Bank of India',
    homePrimaryTitle: 'SBIN',
    homeSubtitle: 'State Bank of India',
    badgeText: 'SBI',
    badgeColor: Color(0xFF1D4ED8),
    logoAssetPath: Assets.imagesStocksSbin,
    sector: 'Banking',
    initialPricePaise: 81200,
    previousClosePaise: 80500,
  ),
  InstrumentDefinition(
    symbol: 'LT',
    displayName: 'Larsen & Toubro',
    homePrimaryTitle: 'L&T',
    homeSubtitle: 'Larsen & Toubro',
    badgeText: 'L&T',
    badgeColor: Color(0xFF0F766E),
    logoAssetPath: Assets.imagesStocksLt,
    sector: 'Infrastructure',
    initialPricePaise: 362000,
    previousClosePaise: 358000,
  ),
  InstrumentDefinition(
    symbol: 'BHARTIARTL',
    displayName: 'Bharti Airtel Limited',
    homePrimaryTitle: 'BHARTIARTL',
    homeSubtitle: 'Bharti Airtel',
    badgeText: 'AIR',
    badgeColor: Color(0xFFDC2626),
    logoAssetPath: Assets.imagesStocksBhartiartl,
    sector: 'Telecom',
    initialPricePaise: 164500,
    previousClosePaise: 162800,
  ),
  InstrumentDefinition(
    symbol: 'AXISBANK',
    displayName: 'Axis Bank Limited',
    homePrimaryTitle: 'AXISBANK',
    homeSubtitle: 'Axis Bank',
    badgeText: 'AXIS',
    badgeColor: Color(0xFF881337),
    logoAssetPath: Assets.imagesStocksAxisbank,
    sector: 'Banking',
    initialPricePaise: 119200,
    previousClosePaise: 119800,
  ),
];

/// Data-driven catalog of supported tradable instruments.
class InstrumentCatalog {
  final Map<String, InstrumentDefinition> _bySymbol;
  final List<InstrumentDefinition> _ordered;

  InstrumentCatalog({List<InstrumentDefinition>? definitions})
      : _bySymbol = {},
        _ordered = [] {
    final source = definitions ?? kAssignmentInstruments;
    for (final raw in source) {
      final normalizedSymbol = raw.symbol.trim().toUpperCase();
      if (normalizedSymbol.isEmpty) {
        throw ArgumentError('Instrument symbol must not be empty');
      }
      if (raw.initialPricePaise <= 0 || raw.previousClosePaise <= 0) {
        throw ArgumentError(
          'Instrument prices must be positive for $normalizedSymbol',
        );
      }
      if (_bySymbol.containsKey(normalizedSymbol)) {
        throw StateError('Duplicate instrument symbol: $normalizedSymbol');
      }
      final normalized = InstrumentDefinition(
        symbol: normalizedSymbol,
        displayName: raw.displayName,
        homePrimaryTitle: raw.homePrimaryTitle,
        homeSubtitle: raw.homeSubtitle,
        badgeText: raw.badgeText,
        badgeColor: raw.badgeColor,
        logoAssetPath: raw.logoAssetPath,
        sector: raw.sector,
        initialPricePaise: raw.initialPricePaise,
        previousClosePaise: raw.previousClosePaise,
        isTradable: raw.isTradable,
      );
      _bySymbol[normalizedSymbol] = normalized;
      _ordered.add(normalized);
    }
  }

  List<InstrumentDefinition> get all => List<InstrumentDefinition>.unmodifiable(_ordered);

  List<String> get symbols => _ordered.map((e) => e.symbol).toList(growable: false);

  InstrumentDefinition? findBySymbol(String symbol) =>
      _bySymbol[symbol.trim().toUpperCase()];

  InstrumentDefinition getBySymbol(String symbol) {
    final found = findBySymbol(symbol);
    if (found == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown instrument');
    }
    return found;
  }

  bool contains(String symbol) => _bySymbol.containsKey(symbol.trim().toUpperCase());
}
