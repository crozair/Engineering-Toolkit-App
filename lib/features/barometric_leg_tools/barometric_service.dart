import 'dart:convert';
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'barometric_calculation.dart';
import 'barometric_result.dart';
import 'barometric_exceptions.dart';
import 'package:mechanicalengineering/features/altimeter_tools/location_service.dart';

class BarometricService {
  static const String baseUrl = 'https://api.crozair.com/barometric-leg/';
  static const String elevationApiUrl = 'https://api.crozair.com/elevation/';
  static const String _apiKey = 'crozair-secret-2025';
  static const Duration timeout = Duration(seconds: 30);
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    // 'Accept': 'application/json',
    'X-API-KEY': _apiKey,
  };

  /// Calculate the height of a fluid column based on pressure and fluid properties
  Future<BarometricResult> calculateHeight(
    BarometricCalculation calculation,
  ) async {
    _validateCalculation(calculation);

    try {
      if (calculation.pressure == null &&
          calculation.latitude != null &&
          calculation.longitude != null) {
        final pressure = await _fetchPressureFromCoordinates(
          calculation.latitude!,
          calculation.longitude!,
        );

        final updatedCalculation = BarometricCalculation(
          pressure: pressure,
          fluidDensity: calculation.fluidDensity,
          latitude: calculation.latitude,
          longitude: calculation.longitude,
        );

        return await _sendCalculationRequest(updatedCalculation);
      }

      return await _sendCalculationRequest(calculation);
    } on TimeoutException {
      throw NetworkException(
        'Request timed out. Please check your connection and try again.',
      );
    } on http.ClientException catch (e) {
      throw NetworkException(
        'Connection failed: ${e.message}. Please check if the server is running.',
      );
    } on FormatException catch (e) {
      throw CalculationException(
        'Invalid response format from server: ${e.message}',
      );
    } on BarometricException {
      rethrow;
    } catch (e) {
      throw BarometricException('Unexpected error: $e');
    }
  }

  /// Fetch pressure from coordinates using the elevation API
  Future<double> _fetchPressureFromCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse('$elevationApiUrl?lat=$lat&lon=$lon');

      // Add the same headers as your other API calls
      final headers = <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // 'Accept': 'application/json',
        'X-API-KEY': _apiKey, // Add the API key header
      };

      final response = await http.get(url, headers: headers).timeout(timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final double pressurePa =
            (data['pressure_pa'] as num?)?.toDouble() ?? 0.0;

        if (pressurePa <= 0) {
          throw CalculationException(
            'Unable to fetch valid pressure data for the given coordinates',
          );
        }

        return pressurePa;
      } else {
        throw NetworkException(
          'Failed to fetch pressure data (HTTP ${response.statusCode})',
        );
      }
    } on TimeoutException {
      throw NetworkException('Pressure data request timed out');
    } catch (e) {
      throw BarometricException('Failed to fetch pressure: $e');
    }
  }

  /// Get current device location and pressure automatically
  Future<BarometricResult> calculateHeightWithDeviceLocation(
    double fluidDensity,
  ) async {
    try {
      final position = await LocationService.fetchLocation();

      final pressure = await _fetchPressureFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final calculation = BarometricCalculation(
        pressure: pressure,
        fluidDensity: fluidDensity,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      return await calculateHeight(calculation);
    } on BarometricException {
      rethrow;
    } catch (e) {
      throw BarometricException('Failed to get device location: $e');
    }
  }

  /// Send calculation request to the barometric API
  Future<BarometricResult> _sendCalculationRequest(
    BarometricCalculation calculation,
  ) async {
    final requestBody = json.encode(calculation.toJson());

    debugPrint('🔍 Sending request to: $baseUrl');
    debugPrint('🔍 Request body: $requestBody');

    final response = await http
        .post(Uri.parse(baseUrl), headers: headers, body: requestBody)
        .timeout(timeout);

    return _handleResponse(response);
  }

  /// Validate calculation input
  void _validateCalculation(BarometricCalculation calculation) {
    if (calculation.fluidDensity <= 0) {
      throw CalculationException('Fluid density must be greater than 0');
    }

    if (calculation.pressure != null) {
      if (calculation.pressure! <= 0) {
        throw CalculationException('Pressure must be greater than 0');
      }

      if (calculation.pressure! > 1e9) {
        throw CalculationException('Pressure value is unrealistically high');
      }
    }

    if (calculation.fluidDensity > 20000) {
      throw CalculationException('Fluid density value is unrealistically high');
    }

    if (calculation.latitude != null) {
      if (calculation.latitude! < -90 || calculation.latitude! > 90) {
        throw CalculationException('Latitude must be between -90 and 90');
      }
    }

    if (calculation.longitude != null) {
      if (calculation.longitude! < -180 || calculation.longitude! > 180) {
        throw CalculationException('Longitude must be between -180 and 180');
      }
    }

    if (calculation.pressure == null &&
        (calculation.latitude == null || calculation.longitude == null)) {
      throw CalculationException(
        'Either pressure or both coordinates must be provided',
      );
    }
  }

  /// Handle HTTP response and parse result
  BarometricResult _handleResponse(http.Response response) {
    debugPrint('🔍 API Response Status: ${response.statusCode}');
    debugPrint('🔍 API Response Body: ${response.body}');

    switch (response.statusCode) {
      case 200:
        try {
          final Map<String, dynamic> responseData = json.decode(response.body);

          debugPrint('🔍 Response keys: ${responseData.keys.toList()}');

          final bool hasHeight = _hasHeightData(responseData);

          if (!hasHeight) {
            debugPrint(
              '❌ No height data found in response. Available fields: ${responseData.keys}',
            );
            throw CalculationException(
              'Invalid response: no height data found. Server returned: ${responseData.keys}',
            );
          }

          return BarometricResult.fromJson(responseData);
        } on FormatException catch (e) {
          debugPrint('❌ JSON Parse Error: $e');
          throw CalculationException('Failed to parse server response: $e');
        }

      case 400:
        String errorMsg = 'Invalid input data';
        try {
          final errorData = json.decode(response.body);
          if (errorData['detail'] != null) {
            errorMsg = errorData['detail'];
          } else if (errorData['message'] != null) {
            errorMsg = errorData['message'];
          }
        } catch (_) {}
        throw CalculationException(errorMsg);

      case 404:
        throw NetworkException(
          'API endpoint not found. Please verify the server URL: $baseUrl',
        );

      case 422:
        String errorMsg = 'Validation error';
        try {
          final errorData = json.decode(response.body);
          if (errorData['detail'] != null) {
            errorMsg = 'Validation error: ${errorData['detail']}';
          }
        } catch (_) {}
        throw CalculationException(errorMsg);

      case 500:
        throw NetworkException(
          'Server error occurred. Please try again later.',
        );

      case 503:
        throw NetworkException(
          'Service temporarily unavailable. Please try again later.',
        );

      default:
        throw NetworkException(
          'Unexpected error (HTTP ${response.statusCode})',
        );
    }
  }

  /// Helper method to check if response contains height data
  bool _hasHeightData(Map<String, dynamic> responseData) {
    if (responseData.containsKey('height')) return true;

    if (responseData['result'] is Map) {
      final result = responseData['result'] as Map<String, dynamic>;
      if (result.containsKey('h_meters') ||
          result.containsKey('height') ||
          result.containsKey('column_height')) {
        return true;
      }
    }

    return false;
  }

  /// Get common fluid densities (kg/m³)
  static Map<String, double> getCommonFluidDensities() {
    return {
      'Air (Sea Level)': 1.225,
      'Water (Pure)': 1000.0,
      'Water (Sea)': 1025.0,
      'Ethanol': 789.0,
      'Mercury': 13534.0,
      'Oil (Light)': 800.0,
      'Oil (Heavy)': 900.0,
      'Glycerin': 1260.0,
      'Gasoline': 720.0,
      'Diesel': 832.0,
    };
  }

  /// Convert pressure from various units to Pascals
  static double convertToPascals(double value, String unit) {
    if (value < 0) {
      throw CalculationException('Pressure cannot be negative');
    }

    switch (unit) {
      case 'Pa':
        return value;
      case 'kPa':
        return value * 1000;
      case 'bar':
        return value * 100000;
      case 'atm':
        return value * 101325;
      case 'psi':
        return value * 6894.76;
      case 'inHg':
        return value * 3386.39;
      case 'mmHg':
        return value * 133.322;
      default:
        throw CalculationException('Unknown pressure unit: $unit');
    }
  }

  /// Convert pressure from Pascals to other units
  static double convertFromPascals(double value, String unit) {
    if (value < 0) return 0;

    switch (unit) {
      case 'Pa':
        return value;
      case 'kPa':
        return value / 1000;
      case 'bar':
        return value / 100000;
      case 'atm':
        return value / 101325;
      case 'psi':
        return value / 6894.76;
      case 'inHg':
        return value / 3386.39;
      case 'mmHg':
        return value / 133.322;
      default:
        return value;
    }
  }

  /// Convert height from meters to other units
  static double convertHeight(double meters, String targetUnit) {
    switch (targetUnit) {
      case 'm':
        return meters;
      case 'ft':
        return meters * 3.28084;
      case 'in':
        return meters * 39.3701;
      case 'cm':
        return meters * 100;
      case 'km':
        return meters / 1000;
      case 'mi':
        return meters / 1609.34;
      default:
        return meters;
    }
  }

  /// Get pressure unit name
  static String getPressureUnitName(String unit) {
    switch (unit) {
      case 'Pa':
        return 'Pascals';
      case 'kPa':
        return 'Kilopascals';
      case 'bar':
        return 'Bar';
      case 'atm':
        return 'Atmospheres';
      case 'psi':
        return 'Pounds per Square Inch';
      case 'inHg':
        return 'Inches of Mercury';
      case 'mmHg':
        return 'Millimeters of Mercury';
      default:
        return unit;
    }
  }

  /// Calculate theoretical height locally
  static double calculateHeightLocally(double pressure, double density) {
    const double g = 9.81;
    if (density <= 0) {
      throw CalculationException('Density must be positive');
    }
    return pressure / (density * g);
  }
}
