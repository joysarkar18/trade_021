/// Supported sorting modes for Portfolio holdings.
enum PortfolioSort {
  pnlHighToLow('P&L (High to Low)'),
  pnlLowToHigh('P&L (Low to High)'),
  symbolAZ('Symbol (A–Z)'),
  currentValueHighToLow('Value (High to Low)'),
  currentValueLowToHigh('Value (Low to High)');

  final String label;
  const PortfolioSort(this.label);
}
