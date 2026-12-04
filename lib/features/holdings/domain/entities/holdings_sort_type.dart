enum HoldingsSortType {
  profitLoss('P&L'),
  symbol('Symbol'),
  currentValue('Current Value');

  final String label;

  const HoldingsSortType(this.label);
}
