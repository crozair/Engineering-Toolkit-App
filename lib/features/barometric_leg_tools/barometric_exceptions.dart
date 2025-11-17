class BarometricException implements Exception {
  final String message;
  BarometricException(this.message);

  @override
  String toString() => 'BarometricCalculator: $message';
}

class NetworkException extends BarometricException {
  NetworkException(super.message);
}

class CalculationException extends BarometricException {
  CalculationException(super.message);
}
