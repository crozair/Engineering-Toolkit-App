// altimeter_controller.dart

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'location_service.dart';

/// Controller for managing altimeter data and business logic (API-Only Mode)
class AltimeterController extends ChangeNotifier {
  // --- API Configuration ---
  static const String _apiBaseUrl = 'https://api.crozair.com';
  static const String _apiKey = 'crozair-secret-2025';

  // --- Unit Constants ---
  // UPDATED: Added new units (ft, kPa, bar, inHg, ft H₂O)
  static const List<String> kElevationUnits = ['m', 'ft'];
  static const List<String> kPressureUnits = ['Pa', 'mbar', 'mmHg', 'torr'];
  static const List<String> kVacuumUnits = ['Pa', 'mbar', 'mmHg', 'torr'];

  // --- Private Fields ---
  double _rawElevationMeters = 0.0;
  double _rawPressurePa = 0.0;
  double _rawVacuumPa = 0.0;
  bool _loading = false;
  String? _errorMessage;
  Position? _locationData;

  String _elevationUnit = 'm';
  // UPDATED: Set default pressure/vacuum unit to the most common (Pa)
  String _pressureUnit = 'Pa';
  String _vacuumUnit = 'Pa';

  // --- Public Getters ---
  double get rawElevationMeters => _rawElevationMeters;
  double get rawPressurePa => _rawPressurePa;
  double get rawVacuumPa => _rawVacuumPa;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;
  Position? get locationData => _locationData;

  String get elevationUnit => _elevationUnit;
  String get pressureUnit => _pressureUnit;
  String get vacuumUnit => _vacuumUnit;

  double get latitude => _locationData?.latitude ?? 0.0;
  double get longitude => _locationData?.longitude ?? 0.0;

  // --- Displayed Values (Conversion Logic) ---

  // Converts the raw elevation (meters) to the selected unit
  double get displayedElevation {
    return _toElevationUnit(_rawElevationMeters, _elevationUnit);
  }

  // Converts the raw pressure (Pascals) to the selected unit
  double get displayedPressure {
    return _toPressureUnit(_rawPressurePa, _pressureUnit);
  }

  // Converts the raw vacuum (Pascals) to the selected unit
  double get displayedVacuum {
    return _toVacuumUnit(_rawVacuumPa, _vacuumUnit);
  }

  // --- Conversion Methods ---

  // NOTE: This method now handles conversions for multiple units.
  double _toElevationUnit(double meters, String unit) {
    switch (unit) {
      case 'ft':
        return meters * 3.28084;
      case 'm':
      default:
        return meters;
    }
  }

  // UPDATED: Pressure unit conversion (from Pa)
  double _toPressureUnit(double pa, String unit) {
    // Conversion factors from Pascal (Pa)
    const double paToMbar =
        0.01; // 1 Pa = 0.01 mbar (since 1 bar = 100,000 Pa, 1 mbar = 100 Pa)
    const double paToMmHg = 0.00750062; // 1 Pa ≈ 0.00750062 mmHg (or torr)
    // mmHg and torr are handled by the same factor

    switch (unit) {
      case 'mbar':
        return pa * paToMbar;
      case 'mmHg':
      case 'torr':
        return pa * paToMmHg;
      case 'Pa':
      default:
        return pa;
    }
  }

  // UPDATED: Vacuum unit conversion (from Pa)
  double _toVacuumUnit(double pa, String unit) {
    // Conversion factors from Pascal (Pa)
    const double paToMbar = 0.01; // 1 Pa = 0.01 mbar
    const double paToMmHg = 0.00750062; // 1 Pa ≈ 0.00750062 mmHg (or torr)

    switch (unit) {
      case 'mbar':
        return pa * paToMbar;
      case 'mmHg':
      case 'torr':
        return pa * paToMmHg;
      case 'Pa':
      default:
        return pa;
    }
  }

  // --- Public Setters (Triggers UI update via notifyListeners) ---

  void setElevationUnit(String? unit) {
    if (unit != null) {
      _elevationUnit = unit;
      notifyListeners();
    }
  }

  void setPressureUnit(String? unit) {
    if (unit != null) {
      _pressureUnit = unit;
      notifyListeners();
    }
  }

  void setVacuumUnit(String? unit) {
    if (unit != null) {
      _vacuumUnit = unit;
      notifyListeners();
    }
  }

  // --- Error Handling ---

  void _setError(String message) {
    _errorMessage = message;
    _loading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // --- Location and API Fetching ---

  Future<void> requestLocationAndFetchData() async {
    _loading = true;
    notifyListeners();

    try {
      _locationData = await LocationService.fetchLocation();
      debugPrint('📍 Location: Lat: $latitude, Lon: $longitude');
      await _fetchDataFromApi(latitude, longitude);
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // UPDATED: Added X-API-Key header to the API request
  Future<void> _fetchDataFromApi(double lat, double lon) async {
    final url = Uri.parse('$_apiBaseUrl/elevation/?lat=$lat&lon=$lon');
    debugPrint('URI: -->$url');

    try {
      final response = await http
          .get(
            url,
            headers: {'X-API-KEY': _apiKey, 'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}'); // <-- full body

      if (response.statusCode == 200) {
        debugPrint('HTTP 200 OK');

        final Map<String, dynamic> data = json.decode(response.body);

        // Parsing required fields from the API response (base units)
        final double elevationM =
            (data['elevation_m'] as num?)?.toDouble() ?? 0.0;
        final double pressurePa =
            (data['pressure_pa'] as num?)?.toDouble() ?? 0.0;
        final double vacuumPa = (data['vacuum_pa'] as num?)?.toDouble() ?? 0.0;

        _rawElevationMeters = elevationM;
        _rawPressurePa = pressurePa;
        _rawVacuumPa = vacuumPa;

        debugPrint(
          '🌐 API Data: E(m): $_rawElevationMeters, P(Pa): $_rawPressurePa, V(Pa): $_rawVacuumPa',
        );
        notifyListeners();
      } else {
        _setError(
          "Elevation API failed with status code ${response.statusCode}",
        );
      }
    } catch (e) {
      _setError("Failed to connect to the server: $e");
    }
  }
}
