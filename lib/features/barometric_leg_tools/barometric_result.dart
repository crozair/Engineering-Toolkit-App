class BarometricResult {
  final double height; // meters (m)
  final double pressure; // Pascals (Pa)
  final double fluidDensity; // kg/m³
  final double? elevation; // meters (m)
  final String calculationType;
  final Map<String, dynamic>? metadata;
  final double gravitationalAcceleration; // m/s²

  BarometricResult({
    required this.height,
    required this.pressure,
    required this.fluidDensity,
    this.elevation,
    required this.calculationType,
    this.metadata,
    this.gravitationalAcceleration = 9.81,
  });

  factory BarometricResult.fromJson(Map<String, dynamic> json) {
    // Extract data from the nested structure
    final input = json['input'] as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    final units = json['units'] as Map<String, dynamic>? ?? {};

    // Get height from result object
    final height = _parseDouble(
      result['h_meters'] ?? result['height'] ?? result['column_height'] ?? 0.0,
    );

    // Get pressure from input object
    final pressure = _parseDouble(
      input['p'] ?? input['pressure'] ?? input['computed_pressure'] ?? 0.0,
    );

    // Get fluid density from input object
    final fluidDensity = _parseDouble(
      input['rho'] ?? input['fluid_density'] ?? input['density'] ?? 0.0,
    );

    // Get elevation from input object
    final elevation = _parseDouble(input['elevation'] ?? 0.0);

    return BarometricResult(
      height: height,
      pressure: pressure,
      fluidDensity: fluidDensity,
      elevation: elevation > 0 ? elevation : null,
      calculationType: 'Barometric',
      metadata: {'input': input, 'result': result, 'units': units},
      gravitationalAcceleration: _parseDouble(input['g'] ?? 9.81),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Helper methods for unit conversion in UI
  double getHeightInMeters() => height;
  double getHeightInFeet() => height * 3.28084;
  double getHeightInInches() => height * 39.3701;
  double getHeightInCentimeters() => height * 100;

  double getPressureInPascals() => pressure;
  double getPressureInKpa() => pressure / 1000;
  double getPressureInBar() => pressure / 100000;
  double getPressureInPsi() => pressure / 6894.76;
  double getPressureInInHg() => pressure / 3386.39;
  double getPressureInMmHg() => pressure / 133.322;
  double getPressureInAtm() => pressure / 101325;

  // Method to get height in specific unit from the result metadata
  double getHeightInUnit(String unit) {
    // First try to get from metadata if available
    if (metadata != null && metadata!['result'] is Map) {
      final result = metadata!['result'] as Map<String, dynamic>;
      switch (unit) {
        case 'ft':
          return _parseDouble(result['h_feet'] ?? getHeightInFeet());
        case 'km':
          return _parseDouble(result['h_kilometers'] ?? height / 1000);
        case 'mi':
          return _parseDouble(result['h_miles'] ?? height / 1609.34);
        default:
          return _parseDouble(result['h_meters'] ?? height);
      }
    }

    // Fallback to original conversion methods
    switch (unit) {
      case 'ft':
        return getHeightInFeet();
      case 'in':
        return getHeightInInches();
      case 'cm':
        return getHeightInCentimeters();
      case 'km':
        return height / 1000;
      case 'mi':
        return height / 1609.34;
      default:
        return getHeightInMeters();
    }
  }

  // Method to get display string with units
  String getFormattedHeight(String unit) {
    final value = getHeightInUnit(unit);

    switch (unit) {
      case 'ft':
        return '${value.toStringAsFixed(4)} ft';
      case 'in':
        return '${value.toStringAsFixed(4)} in';
      case 'cm':
        return '${value.toStringAsFixed(2)} cm';
      case 'km':
        return '${value.toStringAsFixed(6)} km';
      case 'mi':
        return '${value.toStringAsFixed(6)} mi';
      default:
        return '${value.toStringAsFixed(4)} m';
    }
  }

  String getFormattedPressure(String unit) {
    switch (unit) {
      case 'kPa':
        return '${getPressureInKpa().toStringAsFixed(2)} kPa';
      case 'bar':
        return '${getPressureInBar().toStringAsFixed(4)} bar';
      case 'psi':
        return '${getPressureInPsi().toStringAsFixed(2)} psi';
      case 'inHg':
        return '${getPressureInInHg().toStringAsFixed(2)} inHg';
      case 'mmHg':
        return '${getPressureInMmHg().toStringAsFixed(1)} mmHg';
      case 'atm':
        return '${getPressureInAtm().toStringAsFixed(4)} atm';
      default:
        return '${getPressureInPascals().toStringAsFixed(0)} Pa';
    }
  }

  // Method to get calculation details
  Map<String, String> getCalculationDetails() {
    return {
      'Formula Used': 'Barometric Formula with Elevation Correction',
      'Gravitational Acceleration':
          '${gravitationalAcceleration.toStringAsFixed(2)} m/s²',
      'Fluid Type': _getFluidTypeDescription(),
      'Elevation Used': elevation != null
          ? '${elevation!.toStringAsFixed(1)} m'
          : 'Not provided',
    };
  }

  String _getFluidTypeDescription() {
    if (fluidDensity >= 13500 && fluidDensity <= 13600) return 'Mercury';
    if (fluidDensity >= 990 && fluidDensity <= 1010) return 'Water (Pure)';
    if (fluidDensity >= 1020 && fluidDensity <= 1030) return 'Water (Sea)';
    if (fluidDensity >= 780 && fluidDensity <= 800) return 'Ethanol';
    if (fluidDensity >= 1.2 && fluidDensity <= 1.3) return 'Air';
    if (fluidDensity >= 800 && fluidDensity <= 850) return 'Oil (Light)';
    if (fluidDensity >= 880 && fluidDensity <= 920) return 'Oil (Heavy)';
    return 'Custom Fluid';
  }

  // Convert to map for serialization if needed
  Map<String, dynamic> toJson() {
    return {
      'height': height,
      'pressure': pressure,
      'fluid_density': fluidDensity,
      'elevation': elevation,
      'calculation_type': calculationType,
      'gravitational_acceleration': gravitationalAcceleration,
      'metadata': metadata,
    };
  }

  @override
  String toString() {
    return 'BarometricResult{height: ${height}m, pressure: ${pressure}Pa, density: ${fluidDensity}kg/m³, elevation: $elevation, type: $calculationType}';
  }
}

// Enum for different calculation types (Note: this is redundant with CalculationMode.dart but kept for completeness of the original file)
enum CalculationType {
  standard('Standard', 'Simple h = P/(ρ*g) calculation'),
  barometric('Barometric', 'Accounts for elevation and atmospheric variations'),
  custom('Custom', 'User-defined parameters');

  final String name;
  final String description;
  const CalculationType(this.name, this.description);
}

// Extension for calculation type conversion
extension CalculationTypeExtension on String {
  CalculationType toCalculationType() {
    switch (this) {
      case 'Barometric':
        return CalculationType.barometric;
      case 'Custom':
        return CalculationType.custom;
      default:
        return CalculationType.standard;
    }
  }
}
