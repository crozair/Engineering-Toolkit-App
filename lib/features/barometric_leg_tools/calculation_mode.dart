enum CalculationMode {
  standard('Standard', 'Uses simple h = P/(ρ*g) formula'),
  barometric('Barometric', 'Accounts for elevation and atmospheric variations'),
  custom('Custom', 'User-defined parameters');

  final String name;
  final String description;
  const CalculationMode(this.name, this.description);
}
