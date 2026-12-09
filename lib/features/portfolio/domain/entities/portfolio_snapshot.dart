import 'package:equatable/equatable.dart';

/// Derived per-holding presentation values computed strictly from integer paise.
class HoldingViewData extends Equatable {
  final String symbol;
  final int quantity;
  final int averageCostPaise;
  final int ltpPaise;
  final int investedValuePaise;
  final int currentValuePaise;
  final int pnlPaise;
  final int pnlBasisPoints;
  final bool hasLiveQuote;

  const HoldingViewData({
    required this.symbol,
    required this.quantity,
    required this.averageCostPaise,
    required this.ltpPaise,
    required this.investedValuePaise,
    required this.currentValuePaise,
    required this.pnlPaise,
    required this.pnlBasisPoints,
    this.hasLiveQuote = true,
  });

  @override
  List<Object> get props => [
        symbol,
        quantity,
        averageCostPaise,
        ltpPaise,
        investedValuePaise,
        currentValuePaise,
        pnlPaise,
        pnlBasisPoints,
        hasLiveQuote,
      ];
}

/// Derived aggregate portfolio summary and sorted holding items.
class PortfolioSummary extends Equatable {
  final int totalInvestedPaise;
  final int currentValuePaise;
  final int totalPnlPaise;
  final int totalPnlBasisPoints;
  final int availableBalancePaise;
  final List<HoldingViewData> holdings;

  const PortfolioSummary({
    required this.totalInvestedPaise,
    required this.currentValuePaise,
    required this.totalPnlPaise,
    required this.totalPnlBasisPoints,
    required this.availableBalancePaise,
    required this.holdings,
  });

  factory PortfolioSummary.empty({required int availableBalancePaise}) {
    return PortfolioSummary(
      totalInvestedPaise: 0,
      currentValuePaise: 0,
      totalPnlPaise: 0,
      totalPnlBasisPoints: 0,
      availableBalancePaise: availableBalancePaise,
      holdings: const [],
    );
  }

  @override
  List<Object> get props => [
        totalInvestedPaise,
        currentValuePaise,
        totalPnlPaise,
        totalPnlBasisPoints,
        availableBalancePaise,
        holdings,
      ];
}
