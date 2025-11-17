class BarometricCalculation {
  final double? pressure; // Pascals (Pa)
  final double fluidDensity; // kg/m³
  final double? latitude;
  final double? longitude;

  BarometricCalculation({
    this.pressure,
    required this.fluidDensity,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{
      'rho': fluidDensity,
      'mode': 'barometric', // Always barometric mode
    };

    if (pressure != null) data['p'] = pressure;
    if (latitude != null && longitude != null) {
      data['lat'] = latitude;
      data['lon'] = longitude;
    }

    return data;
  }
}
