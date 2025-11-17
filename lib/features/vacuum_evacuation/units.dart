// units.dart

class PressureUnits {
  static const String pascal = 'Pa';
  static const String kiloPascal = 'kPa';
  static const String bar = 'bar';
  static const String milliBar = 'mbar';
  static const String psi = 'psi';
  static const String torr = 'torr';
  static const String mmHg = 'mmHg';

  static const List<String> all = [
    pascal,
    kiloPascal,
    bar,
    milliBar,
    psi,
    torr,
    mmHg,
  ];

  // Conversion factors to Pa (base unit)
  static const Map<String, double> toPa = {
    pascal: 1.0,
    kiloPascal: 1000.0,
    bar: 100000.0,
    milliBar: 100.0,
    psi: 6894.76,
    torr: 133.322,
    mmHg: 133.322,
  };

  static double convert(double value, String fromUnit, String toUnit) {
    if (fromUnit == toUnit) return value;

    if (!toPa.containsKey(fromUnit) || !toPa.containsKey(toUnit)) {
      throw ArgumentError('Invalid pressure units: $fromUnit or $toUnit');
    }

    // Convert to base unit (Pa) first
    final valueInPa = value * toPa[fromUnit]!;
    // Convert from base unit to target unit
    return valueInPa / toPa[toUnit]!;
  }

  static String getDisplayName(String unit) {
    switch (unit) {
      case pascal:
        return 'Pascal (Pa)';
      case kiloPascal:
        return 'Kilopascal (kPa)';
      case bar:
        return 'Bar';
      case milliBar:
        return 'Millibar (mbar)';
      case psi:
        return 'PSI';
      case torr:
        return 'Torr';
      case mmHg:
        return 'mmHg';
      default:
        return unit;
    }
  }
}

class VolumeUnits {
  static const String cubicMeter = 'm3';
  static const String cubicFoot = 'ft3';
  static const String liter = 'L';

  static const List<String> all = [cubicMeter, cubicFoot, liter];

  // Conversion factors to m³ (base unit)
  static const Map<String, double> toCubicMeter = {
    cubicMeter: 1.0,
    cubicFoot: 0.0283168,
    liter: 0.001,
  };

  static double convert(double value, String fromUnit, String toUnit) {
    if (fromUnit == toUnit) return value;

    if (!toCubicMeter.containsKey(fromUnit) ||
        !toCubicMeter.containsKey(toUnit)) {
      throw ArgumentError('Invalid volume units: $fromUnit or $toUnit');
    }

    final valueInCubicMeter = value * toCubicMeter[fromUnit]!;
    return valueInCubicMeter / toCubicMeter[toUnit]!;
  }

  static String getDisplayName(String unit) {
    switch (unit) {
      case cubicMeter:
        return 'Cubic Meter (m³)';
      case cubicFoot:
        return 'Cubic Foot (ft³)';
      case liter:
        return 'Liter (L)';
      default:
        return unit;
    }
  }
}

class FlowRateUnits {
  static const String cubicMeterPerSecond = 'm3/s';
  static const String cubicMeterPerMinute = 'm3/min';
  static const String cubicFootPerSecond = 'ft3/s';
  static const String cubicFootPerMinute = 'ft3/min';
  static const String literPerSecond = 'L/s';
  static const String literPerMinute = 'L/min';

  static const List<String> all = [
    cubicMeterPerSecond,
    cubicMeterPerMinute,
    cubicFootPerSecond,
    cubicFootPerMinute,
    literPerSecond,
    literPerMinute,
  ];

  // Conversion factors to m³/s (base unit)
  static const Map<String, double> toCubicMeterPerSecond = {
    cubicMeterPerSecond: 1.0,
    cubicMeterPerMinute: 1.0 / 60.0,
    cubicFootPerSecond: 0.0283168,
    cubicFootPerMinute: 0.0283168 / 60.0,
    literPerSecond: 0.001,
    literPerMinute: 0.001 / 60.0,
  };

  static double convert(double value, String fromUnit, String toUnit) {
    if (fromUnit == toUnit) return value;

    if (!toCubicMeterPerSecond.containsKey(fromUnit) ||
        !toCubicMeterPerSecond.containsKey(toUnit)) {
      throw ArgumentError('Invalid flow rate units: $fromUnit or $toUnit');
    }

    final valueInCubicMeterPerSecond = value * toCubicMeterPerSecond[fromUnit]!;
    return valueInCubicMeterPerSecond / toCubicMeterPerSecond[toUnit]!;
  }

  static String getDisplayName(String unit) {
    switch (unit) {
      case cubicMeterPerSecond:
        return 'm³/s';
      case cubicMeterPerMinute:
        return 'm³/min';
      case cubicFootPerSecond:
        return 'ft³/s';
      case cubicFootPerMinute:
        return 'ft³/min';
      case literPerSecond:
        return 'L/s';
      case literPerMinute:
        return 'L/min';
      default:
        return unit;
    }
  }
}

class TimeUnits {
  static const String second = 's';
  static const String minute = 'min';
  static const String hour = 'h';

  static const List<String> all = [second, minute, hour];

  // Conversion factors to seconds (base unit)
  static const Map<String, double> toSecond = {
    second: 1.0,
    minute: 60.0,
    hour: 3600.0,
  };

  static double convert(double value, String fromUnit, String toUnit) {
    if (fromUnit == toUnit) return value;

    if (!toSecond.containsKey(fromUnit) || !toSecond.containsKey(toUnit)) {
      throw ArgumentError('Invalid time units: $fromUnit or $toUnit');
    }

    final valueInSeconds = value * toSecond[fromUnit]!;
    return valueInSeconds / toSecond[toUnit]!;
  }

  static String getDisplayName(String unit) {
    switch (unit) {
      case second:
        return 'Seconds (s)';
      case minute:
        return 'Minutes (min)';
      case hour:
        return 'Hours (h)';
      default:
        return unit;
    }
  }
}

// Helper class for unit validation and management
class UnitValidator {
  static bool isValidPressureUnit(String unit) {
    return PressureUnits.all.contains(unit);
  }

  static bool isValidVolumeUnit(String unit) {
    return VolumeUnits.all.contains(unit);
  }

  static bool isValidFlowRateUnit(String unit) {
    return FlowRateUnits.all.contains(unit);
  }

  static bool isValidTimeUnit(String unit) {
    return TimeUnits.all.contains(unit);
  }

  static String getUnitCategory(String unit) {
    if (PressureUnits.all.contains(unit)) return 'pressure';
    if (VolumeUnits.all.contains(unit)) return 'volume';
    if (FlowRateUnits.all.contains(unit)) return 'flow_rate';
    if (TimeUnits.all.contains(unit)) return 'time';
    return 'unknown';
  }

  static List<String> getUnitsForCategory(String category) {
    switch (category) {
      case 'pressure':
        return PressureUnits.all;
      case 'volume':
        return VolumeUnits.all;
      case 'flow_rate':
        return FlowRateUnits.all;
      case 'time':
        return TimeUnits.all;
      default:
        return [];
    }
  }
}

// Example class for demonstrating unit conversions (without print statements)
class UnitConversionExample {
  static Map<String, dynamic> demonstrateUnitConversions() {
    final results = <String, dynamic>{};

    // Convert pressure from psi to mbar
    double pressureInPsi = 14.7;
    double pressureInMbar = PressureUnits.convert(
      pressureInPsi,
      PressureUnits.psi,
      PressureUnits.milliBar,
    );
    results['pressure'] = {'psi': pressureInPsi, 'mbar': pressureInMbar};

    // Convert volume from ft³ to m³
    double volumeInFt3 = 35.3;
    double volumeInM3 = VolumeUnits.convert(
      volumeInFt3,
      VolumeUnits.cubicFoot,
      VolumeUnits.cubicMeter,
    );
    results['volume'] = {'ft3': volumeInFt3, 'm3': volumeInM3};

    // Convert flow rate from liter/min to m³/s
    double flowInLiterPerMin = 100.0;
    double flowInM3PerS = FlowRateUnits.convert(
      flowInLiterPerMin,
      FlowRateUnits.literPerMinute,
      FlowRateUnits.cubicMeterPerSecond,
    );
    results['flow_rate'] = {
      'liter_min': flowInLiterPerMin,
      'm3_s': flowInM3PerS,
    };

    return results;
  }
}
