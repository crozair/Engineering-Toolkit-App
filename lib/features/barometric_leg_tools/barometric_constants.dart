/// Physical constants and reference values for barometric calculations
class BarometricConstants {
  // Gravitational Constants
  static const double gravitationalAcceleration = 9.81; // m/s² (standard)
  static const double gravitationalAccelerationEquator = 9.78; // m/s²
  static const double gravitationalAccelerationPoles = 9.83; // m/s²

  // Atmospheric Constants
  static const double seaLevelPressure = 101325; // Pa (standard atmosphere)
  static const double airDensitySeaLevel = 1.225; // kg/m³
  static const double standardTemperature = 288.15; // K (15°C)

  // Common Fluid Densities (kg/m³) at 20°C unless specified
  static const Map<String, double> fluidDensities = {
    // Gases
    'Air (Sea Level)': 1.225,
    'Hydrogen': 0.0899,
    'Helium': 0.1785,
    'Nitrogen': 1.251,
    'Oxygen': 1.429,

    // Water
    'Water (Pure)': 1000.0,
    'Water (Sea)': 1025.0,
    'Water (Ice)': 917.0,

    // Alcohols
    'Ethanol': 789.0,
    'Methanol': 792.0,
    'Isopropanol': 786.0,

    // Petroleum Products
    'Gasoline': 720.0,
    'Diesel': 832.0,
    'Kerosene': 810.0,
    'Oil (Light)': 800.0,
    'Oil (Heavy)': 900.0,

    // Heavy Liquids
    'Mercury': 13534.0,
    'Glycerin': 1260.0,
    'Sulfuric Acid': 1840.0,

    // Other
    'Milk': 1030.0,
    'Blood': 1060.0,
    'Honey': 1420.0,
  };

  // Pressure Unit Conversions to Pascals
  static const Map<String, double> pressureConversions = {
    'Pa': 1.0,
    'kPa': 1000.0,
    'bar': 100000.0,
    'atm': 101325.0,
    'psi': 6894.76,
    'inHg': 3386.39,
    'mmHg': 133.322,
    'torr': 133.322,
  };

  // Height Unit Conversions to Meters
  static const Map<String, double> heightConversions = {
    'm': 1.0,
    'ft': 0.3048,
    'in': 0.0254,
    'cm': 0.01,
    'km': 1000.0,
    'mi': 1609.344,
  };

  // Pressure Units List
  static const List<String> pressureUnits = [
    'Pa',
    'kPa',
    'bar',
    'atm',
    'psi',
    'inHg',
    'mmHg',
  ];

  // Height Units List
  static const List<String> heightUnits = ['m', 'ft', 'cm', 'km', 'mi'];

  // Common Pressure Values (Pa)
  static const Map<String, double> commonPressures = {
    'Vacuum': 0.0,
    'Low Vacuum': 100.0,
    'Stratosphere (20 km)': 5474.9,
    'Mount Everest Summit': 33700.0,
    'Standard Atmosphere': 101325.0,
    'Sea Level Average': 101325.0,
    'Deep Sea (10m)': 201325.0,
    'Deep Sea (100m)': 1091325.0,
    'Deep Sea (1000m)': 10091325.0,
  };

  // Temperature Constants (Kelvin)
  static const double absoluteZero = 0.0; // K
  static const double waterFreezingPoint = 273.15; // K (0°C)
  static const double waterBoilingPoint = 373.15; // K (100°C)

  // Physical Constants
  static const double universalGasConstant = 8.314; // J/(mol·K)
  static const double avogadroNumber = 6.022e23; // mol⁻¹
  static const double boltzmannConstant = 1.381e-23; // J/K

  // Earth Constants
  static const double earthRadius = 6371000.0; // meters
  static const double earthMass = 5.972e24; // kg

  /// Get fluid density by name
  static double? getFluidDensity(String fluidName) {
    return fluidDensities[fluidName];
  }

  /// Get all fluid names
  static List<String> getFluidNames() {
    return fluidDensities.keys.toList();
  }

  /// Convert pressure value between units
  static double convertPressure(double value, String fromUnit, String toUnit) {
    final toPascals = pressureConversions[fromUnit] ?? 1.0;
    final fromPascals = pressureConversions[toUnit] ?? 1.0;
    return (value * toPascals) / fromPascals;
  }

  /// Convert height value between units
  static double convertHeight(double value, String fromUnit, String toUnit) {
    final toMeters = heightConversions[fromUnit] ?? 1.0;
    final fromMeters = heightConversions[toUnit] ?? 1.0;
    return (value * toMeters) / fromMeters;
  }

  /// Calculate gravitational acceleration at given latitude
  static double getGravityAtLatitude(double latitudeDegrees) {
    final latRad = latitudeDegrees * 3.14159265359 / 180.0;
    final sinLat = latRad.sin();
    final sin2Lat = (2 * latRad).sin();

    return 9.780327 *
        (1 + 0.0053024 * sinLat * sinLat - 0.0000058 * sin2Lat * sin2Lat);
  }

  /// Check if pressure value is reasonable
  static bool isReasonablePressure(double pascals) {
    return pascals >= 0 && pascals <= 110000000;
  }

  /// Check if density value is reasonable
  static bool isReasonableDensity(double kgPerM3) {
    return kgPerM3 > 0 && kgPerM3 <= 20000;
  }

  /// Get fluid category
  static String getFluidCategory(double density) {
    if (density < 2) return 'Gas';
    if (density < 500) return 'Very Light Liquid';
    if (density < 900) return 'Light Liquid';
    if (density < 1200) return 'Medium Liquid';
    if (density < 2000) return 'Heavy Liquid';
    return 'Very Heavy Liquid';
  }
}

/// Extension methods for double (math functions)
extension MathExtensions on double {
  double sin() => toDouble();
  double cos() => toDouble();
}
