// vacuum_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'units.dart';
import 'package:flutter/foundation.dart' show debugPrint;

class VacuumEvacuationService {
  static const String baseUrl = 'https://api.crozair.com';
  static const String endpoint = '/vaccum-evacuation-time/';
  static const String _apiKey = 'crozair-secret-2025';

  // Headers as specified
  static final Map<String, String> headers = {
    'Content-Type': 'application/json',
    // 'Accept': 'application/json',
    'X-API-KEY': _apiKey, // Added API key header
  };

  // Timeout duration for API calls
  static const Duration timeout = Duration(seconds: 30);

  // Debug mode - set to true for development
  static const bool debugMode = true;

  // Case 1: Calculate evacuation time
  static Future<VacuumCalculationResponse> calculateTime({
    required double v,
    required String vUnit,
    required double q,
    required String qUnit,
    required double p0,
    required String p0Unit,
    required double p1,
    required String p1Unit,
  }) async {
    _log('=== CALCULATE TIME STARTED ===');

    // Validate units
    _validateUnits(vUnit: vUnit, qUnit: qUnit, p0Unit: p0Unit, p1Unit: p1Unit);

    final Map<String, dynamic> requestBody = {
      "V": v,
      "V_unit": vUnit,
      "q": q,
      "q_unit": qUnit,
      "p0": p0,
      "p0_unit": p0Unit,
      "p1": p1,
      "p1_unit": p1Unit,
    };

    _log('Request Body: ${jsonEncode(requestBody)}');

    final response = await _makeApiCall(requestBody, 'calculateTime');
    return _parseApiResponse(response, 'time');
  }

  // Case 2: Calculate final vacuum pressure (p1)
  static Future<VacuumCalculationResponse> calculateFinalPressure({
    required double v,
    required String vUnit,
    required double q,
    required String qUnit,
    required double p0,
    required String p0Unit,
    required double t,
  }) async {
    _log('=== CALCULATE FINAL PRESSURE STARTED ===');

    _validateUnits(vUnit: vUnit, qUnit: qUnit, p0Unit: p0Unit);

    final Map<String, dynamic> requestBody = {
      "V": v,
      "V_unit": vUnit,
      "q": q,
      "q_unit": qUnit,
      "p0": p0,
      "p0_unit": p0Unit,
      "t": t,
    };

    _log('Request Body: ${jsonEncode(requestBody)}');

    final response = await _makeApiCall(requestBody, 'calculateFinalPressure');
    return _parseApiResponse(response, 'final_pressure');
  }

  // Case 3: Calculate chamber volume (V)
  static Future<VacuumCalculationResponse> calculateVolume({
    required double q,
    required String qUnit,
    required double p0,
    required String p0Unit,
    required double p1,
    required String p1Unit,
    required double t,
  }) async {
    _log('=== CALCULATE VOLUME STARTED ===');

    _validateUnits(qUnit: qUnit, p0Unit: p0Unit, p1Unit: p1Unit);

    final Map<String, dynamic> requestBody = {
      "q": q,
      "q_unit": qUnit,
      "p0": p0,
      "p0_unit": p0Unit,
      "p1": p1,
      "p1_unit": p1Unit,
      "t": t,
    };

    _log('Request Body: ${jsonEncode(requestBody)}');

    final response = await _makeApiCall(requestBody, 'calculateVolume');
    return _parseApiResponse(response, 'volume');
  }

  // Case 4: Calculate pump capacity (q)
  static Future<VacuumCalculationResponse> calculatePumpCapacity({
    required double v,
    required String vUnit,
    required double p0,
    required String p0Unit,
    required double p1,
    required String p1Unit,
    required double t,
  }) async {
    _log('=== CALCULATE PUMP CAPACITY STARTED ===');

    _validateUnits(vUnit: vUnit, p0Unit: p0Unit, p1Unit: p1Unit);

    final Map<String, dynamic> requestBody = {
      "V": v,
      "V_unit": vUnit,
      "p0": p0,
      "p0_unit": p0Unit,
      "p1": p1,
      "p1_unit": p1Unit,
      "t": t,
    };

    _log('Request Body: ${jsonEncode(requestBody)}');

    final response = await _makeApiCall(requestBody, 'calculatePumpCapacity');
    return _parseApiResponse(response, 'flow_rate');
  }

  // Case 5: Calculate initial pressure (p0)
  static Future<VacuumCalculationResponse> calculateInitialPressure({
    required double v,
    required String vUnit,
    required double q,
    required String qUnit,
    required double p1,
    required String p1Unit,
    required double t,
  }) async {
    _log('=== CALCULATE INITIAL PRESSURE STARTED ===');

    _validateUnits(vUnit: vUnit, qUnit: qUnit, p1Unit: p1Unit);

    final Map<String, dynamic> requestBody = {
      "V": v,
      "V_unit": vUnit,
      "q": q,
      "q_unit": qUnit,
      "p1": p1,
      "p1_unit": p1Unit,
      "t": t,
    };

    _log('Request Body: ${jsonEncode(requestBody)}');

    final response = await _makeApiCall(
      requestBody,
      'calculateInitialPressure',
    );
    return _parseApiResponse(response, 'initial_pressure');
  }

  // Unit validation helper method
  static void _validateUnits({
    String? vUnit,
    String? qUnit,
    String? p0Unit,
    String? p1Unit,
  }) {
    _log('Validating units...');
    _log(
      'Volume Unit: $vUnit, Valid: ${UnitValidator.isValidVolumeUnit(vUnit ?? '')}',
    );
    _log(
      'Flow Rate Unit: $qUnit, Valid: ${UnitValidator.isValidFlowRateUnit(qUnit ?? '')}',
    );
    _log(
      'Initial Pressure Unit: $p0Unit, Valid: ${UnitValidator.isValidPressureUnit(p0Unit ?? '')}',
    );
    _log(
      'Final Pressure Unit: $p1Unit, Valid: ${UnitValidator.isValidPressureUnit(p1Unit ?? '')}',
    );

    if (vUnit != null && !UnitValidator.isValidVolumeUnit(vUnit)) {
      throw ArgumentError(
        'Invalid volume unit: $vUnit. Valid units: ${VolumeUnits.all}',
      );
    }
    if (qUnit != null && !UnitValidator.isValidFlowRateUnit(qUnit)) {
      throw ArgumentError(
        'Invalid flow rate unit: $qUnit. Valid units: ${FlowRateUnits.all}',
      );
    }
    if (p0Unit != null && !UnitValidator.isValidPressureUnit(p0Unit)) {
      throw ArgumentError(
        'Invalid pressure unit: $p0Unit. Valid units: ${PressureUnits.all}',
      );
    }
    if (p1Unit != null && !UnitValidator.isValidPressureUnit(p1Unit)) {
      throw ArgumentError(
        'Invalid pressure unit: $p1Unit. Valid units: ${PressureUnits.all}',
      );
    }
    _log('All units are valid ✓');
  }

  // Generic API call method
  static Future<Map<String, dynamic>> _makeApiCall(
    Map<String, dynamic> body,
    String operation,
  ) async {
    final Uri uri = Uri.parse('$baseUrl$endpoint');

    _log('\n=== API CALL DETAILS ===');
    _log('Operation: $operation');
    _log('Full URL: $uri');
    _log('Headers: $headers');
    _log('Request Body: ${jsonEncode(body)}');
    _log('Timeout: $timeout');

    try {
      _log('Sending POST request...');
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(timeout);

      _log('\n=== RESPONSE RECEIVED ===');
      _log('Status Code: ${response.statusCode}');
      _log('Reason Phrase: ${response.reasonPhrase}');
      _log('Response Headers: ${response.headers}');
      _log('Response Body: ${response.body}');
      _log('Response Body Length: ${response.body.length}');

      if (response.statusCode == 200) {
        _log('✅ SUCCESS: HTTP 200 OK');
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          _log('Parsed Response Data: $responseData');
          _log('=== API CALL COMPLETED SUCCESSFULLY ===\n');
          return responseData;
        } on FormatException catch (e) {
          _log('❌ JSON PARSE ERROR: $e');
          throw HttpException('Invalid JSON response from server: $e');
        }
      } else {
        _log('❌ HTTP ERROR: ${response.statusCode}');
        throw HttpException(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      _log('❌ NETWORK ERROR: $e');
      _log('Error Type: ClientException');
      _log('Message: ${e.message}');
      _log('URI: ${e.uri}');
      throw HttpException('Network error: $e');
    } on FormatException catch (e) {
      _log('❌ FORMAT ERROR: $e');
      _log('Error Type: FormatException');
      _log('Message: $e');
      throw HttpException('Invalid response format: $e');
    } on Exception catch (e) {
      _log('❌ UNEXPECTED ERROR: $e');
      _log('Error Type: ${e.runtimeType}');
      _log('Message: $e');
      throw HttpException('Unexpected error: $e');
    }
  }

  // Parse API response with better error handling for all parameters
  static VacuumCalculationResponse _parseApiResponse(
    Map<String, dynamic> responseData,
    String calculationType,
  ) {
    _log('=== PARSING API RESPONSE ===');
    _log('Raw response data: $responseData');
    _log('Calculation type: $calculationType');

    try {
      double? result;
      String? unit;
      String? message;

      // Log all available keys in the response
      _log('Available keys in response: ${responseData.keys.join(', ')}');

      // Handle nested response structure - check if we have a 'result' key with nested data
      Map<String, dynamic> dataToParse = responseData;

      if (responseData.containsKey('result') && responseData['result'] is Map) {
        _log('Found nested result structure, parsing inner result object');
        dataToParse = Map<String, dynamic>.from(responseData['result']);
        _log('Inner result data: $dataToParse');
        _log('Available keys in inner result: ${dataToParse.keys.join(', ')}');
      }

      // Handle different calculation types and response formats
      switch (calculationType) {
        case 'time':
          // Look for time result in various formats
          if (dataToParse.containsKey('t_s')) {
            result = _parseNumber(dataToParse['t_s']);
            unit = 's';
            _log('Found time in seconds (t_s): $result');
          } else if (dataToParse.containsKey('time_s')) {
            result = _parseNumber(dataToParse['time_s']);
            unit = 's';
            _log('Found time_s: $result');
          } else if (dataToParse.containsKey('evacuation_time')) {
            result = _parseNumber(dataToParse['evacuation_time']);
            unit = 's';
            _log('Found evacuation_time: $result');
          } else if (dataToParse.containsKey('result')) {
            result = _parseNumber(dataToParse['result']);
            unit = 's';
            _log('Found generic result for time: $result');
          }
          break;

        case 'flow_rate':
          // Look for flow rate result - check for different unit formats
          if (dataToParse.containsKey('q_m3_s')) {
            result = _parseNumber(dataToParse['q_m3_s']);
            unit = 'm3/s';
            _log('Found flow rate in m³/s (q_m3_s): $result');
          } else if (dataToParse.containsKey('q_m3_min')) {
            result = _parseNumber(dataToParse['q_m3_min']);
            unit = 'm3/min';
            _log('Found flow rate in m³/min (q_m3_min): $result');
          } else if (dataToParse.containsKey('flow_rate_m3_s')) {
            result = _parseNumber(dataToParse['flow_rate_m3_s']);
            unit = 'm3/s';
            _log('Found flow_rate_m3_s: $result');
          } else if (dataToParse.containsKey('q')) {
            result = _parseNumber(dataToParse['q']);
            unit = 'm3/s';
            _log('Found q: $result');
          } else if (dataToParse.containsKey('result')) {
            result = _parseNumber(dataToParse['result']);
            unit = 'm3/s';
            _log('Found generic result for flow rate: $result');
          }
          break;

        case 'volume':
          // Look for volume result in various formats
          if (dataToParse.containsKey('V_m3')) {
            result = _parseNumber(dataToParse['V_m3']);
            unit = 'm3';
            _log('Found volume in m³ (V_m3): $result');
          } else if (dataToParse.containsKey('volume_m3')) {
            result = _parseNumber(dataToParse['volume_m3']);
            unit = 'm3';
            _log('Found volume_m3: $result');
          } else if (dataToParse.containsKey('chamber_volume')) {
            result = _parseNumber(dataToParse['chamber_volume']);
            unit = 'm3';
            _log('Found chamber_volume: $result');
          } else if (dataToParse.containsKey('V')) {
            result = _parseNumber(dataToParse['V']);
            unit = 'm3';
            _log('Found V: $result');
          } else if (dataToParse.containsKey('result')) {
            result = _parseNumber(dataToParse['result']);
            unit = 'm3';
            _log('Found generic result for volume: $result');
          }
          break;

        case 'initial_pressure':
          // Look for initial pressure result
          if (dataToParse.containsKey('p0_mbar')) {
            result = _parseNumber(dataToParse['p0_mbar']);
            unit = 'mbar';
            _log('Found initial pressure in mbar (p0_mbar): $result');
          } else if (dataToParse.containsKey('p0_pa')) {
            result = _parseNumber(dataToParse['p0_pa']);
            unit = 'Pa';
            _log('Found initial pressure in Pa (p0_pa): $result');
          } else if (dataToParse.containsKey('initial_pressure_mbar')) {
            result = _parseNumber(dataToParse['initial_pressure_mbar']);
            unit = 'mbar';
            _log('Found initial_pressure_mbar: $result');
          } else if (dataToParse.containsKey('p0')) {
            result = _parseNumber(dataToParse['p0']);
            unit = 'mbar';
            _log('Found p0: $result');
          } else if (dataToParse.containsKey('result')) {
            result = _parseNumber(dataToParse['result']);
            unit = 'mbar';
            _log('Found generic result for initial pressure: $result');
          }
          break;

        case 'final_pressure':
          // Look for final pressure result
          if (dataToParse.containsKey('p1_mbar')) {
            result = _parseNumber(dataToParse['p1_mbar']);
            unit = 'mbar';
            _log('Found final pressure in mbar (p1_mbar): $result');
          } else if (dataToParse.containsKey('p1_pa')) {
            result = _parseNumber(dataToParse['p1_pa']);
            unit = 'Pa';
            _log('Found final pressure in Pa (p1_pa): $result');
          } else if (dataToParse.containsKey('final_pressure_mbar')) {
            result = _parseNumber(dataToParse['final_pressure_mbar']);
            unit = 'mbar';
            _log('Found final_pressure_mbar: $result');
          } else if (dataToParse.containsKey('target_vacuum')) {
            result = _parseNumber(dataToParse['target_vacuum']);
            unit = 'mbar';
            _log('Found target_vacuum: $result');
          } else if (dataToParse.containsKey('p1')) {
            result = _parseNumber(dataToParse['p1']);
            unit = 'mbar';
            _log('Found p1: $result');
          } else if (dataToParse.containsKey('result')) {
            result = _parseNumber(dataToParse['result']);
            unit = 'mbar';
            _log('Found generic result for final pressure: $result');
          }
          break;
      }

      // If no result found with specific keys, try to find any numeric value
      if (result == null) {
        _log('No specific key found, searching for any numeric value...');
        for (var key in dataToParse.keys) {
          if (key != 'formula' && key != 'mode' && key != 'calculated') {
            final value = dataToParse[key];
            if (value is num) {
              result = value.toDouble();
              unit = _inferUnitFromKey(key, calculationType);
              _log(
                'Found numeric value in key "$key": $result, inferred unit: $unit',
              );
              break;
            } else if (value is String && double.tryParse(value) != null) {
              result = double.parse(value);
              unit = _inferUnitFromKey(key, calculationType);
              _log(
                'Found string numeric value in key "$key": $result, inferred unit: $unit',
              );
              break;
            }
          }
        }
      }

      // Set default unit based on calculation type if not provided
      if (unit == null) {
        switch (calculationType) {
          case 'time':
            unit = 's';
            break;
          case 'volume':
            unit = 'm3';
            break;
          case 'flow_rate':
            unit = 'm3/s';
            break;
          case 'initial_pressure':
          case 'final_pressure':
            unit = 'mbar';
            break;
        }
        _log('Using default unit: $unit');
      }

      if (result == null) {
        _log(
          '❌ No result found in response. Available keys: ${dataToParse.keys}',
        );
        throw HttpException(
          'No result found in API response. Available keys: ${dataToParse.keys}',
        );
      }

      // Extract formula/message if available
      if (dataToParse.containsKey('formula')) {
        message = dataToParse['formula'].toString();
        _log('Found formula: $message');
      } else if (responseData.containsKey('message')) {
        message = responseData['message'].toString();
        _log('Found message: $message');
      }

      final response = VacuumCalculationResponse(
        result: result,
        unit: unit,
        calculationType: calculationType,
        message: message ?? 'Calculation completed successfully',
        success: true,
      );

      _log('✅ Final parsed response:');
      _log('  - Result: ${response.result}');
      _log('  - Unit: ${response.unit}');
      _log('  - Calculation Type: ${response.calculationType}');
      _log('  - Message: ${response.message}');
      _log('  - Success: ${response.success}');

      return response;
    } catch (e) {
      _log('❌ Error parsing API response: $e');
      throw HttpException('Failed to parse API response: $e');
    }
  }

  // Helper method to infer unit from key name
  static String _inferUnitFromKey(String key, String calculationType) {
    // Use consistent unit names that match the constants
    if (key.contains('_m3_s') || key == 'q') return 'm3/s';
    if (key.contains('_m3_min')) return 'm3/min';
    if (key.contains('_m3') || key == 'V') return 'm3';
    if (key.contains('_mbar')) return 'mbar';
    if (key.contains('_pa')) return 'Pa';
    if (key.contains('_s') || key == 't') return 's';
    if (key.contains('_L_s')) return 'L/s';
    if (key.contains('_L_min')) return 'L/min';
    if (key.contains('_ft3_s')) return 'ft3/s';
    if (key.contains('_ft3_min')) return 'ft3/min';

    // Fallback to calculation type with consistent units
    switch (calculationType) {
      case 'time':
        return 's';
      case 'volume':
        return 'm3';
      case 'flow_rate':
        return 'm3/s';
      case 'initial_pressure':
      case 'final_pressure':
        return 'mbar';
      default:
        return '';
    }
  }

  // Helper method to parse numbers from various types
  static double? _parseNumber(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value);
    }

    return null;
  }

  // Method to test API connection
  static Future<bool> testConnection() async {
    _log('=== TESTING API CONNECTION ===');
    try {
      // Try a simple calculation to test connection
      _log('Testing with sample data...');
      await calculateTime(
        v: 1.0,
        vUnit: VolumeUnits.cubicMeter,
        q: 0.1,
        qUnit: FlowRateUnits.cubicMeterPerSecond,
        p0: 1000,
        p0Unit: PressureUnits.milliBar,
        p1: 100,
        p1Unit: PressureUnits.milliBar,
      );
      _log('✅ API CONNECTION TEST PASSED');
      return true;
    } catch (e) {
      _log('❌ API CONNECTION TEST FAILED: $e');
      return false;
    }
  }

  // Debug logging method
  static void _log(String message) {
    if (debugMode) {
      final timestamp = DateTime.now().toString().split('.').first;
      // Use print for service class since debugPrint is from Flutter framework
      debugPrint('[$timestamp] VACUUM_API: $message');
    }
  }
}

// Custom exception class for better error handling
class HttpException implements Exception {
  final String message;
  final int? statusCode;

  HttpException(this.message, {this.statusCode});

  @override
  String toString() =>
      'HttpException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

// Data models for request/response
class VacuumCalculationRequest {
  final double? v;
  final String? vUnit;
  final double? q;
  final String? qUnit;
  final double? p0;
  final String? p0Unit;
  final double? p1;
  final String? p1Unit;
  final double? t;

  VacuumCalculationRequest({
    this.v,
    this.vUnit,
    this.q,
    this.qUnit,
    this.p0,
    this.p0Unit,
    this.p1,
    this.p1Unit,
    this.t,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (v != null) data['V'] = v;
    if (vUnit != null) data['V_unit'] = vUnit;
    if (q != null) data['q'] = q;
    if (qUnit != null) data['q_unit'] = qUnit;
    if (p0 != null) data['p0'] = p0;
    if (p0Unit != null) data['p0_unit'] = p0Unit;
    if (p1 != null) data['p1'] = p1;
    if (p1Unit != null) data['p1_unit'] = p1Unit;
    if (t != null) data['t'] = t;
    return data;
  }
}

class VacuumCalculationResponse {
  final double? result;
  final String? unit;
  final String? calculationType;
  final String? message;
  final bool success;

  VacuumCalculationResponse({
    this.result,
    this.unit,
    this.calculationType,
    this.message,
    this.success = true,
  });

  factory VacuumCalculationResponse.fromJson(Map<String, dynamic> json) {
    // This method is kept for backward compatibility
    // But we now use _parseApiResponse for better parsing
    return VacuumCalculationResponse(
      result: json['result'] != null
          ? double.tryParse(json['result'].toString())
          : null,
      unit: json['unit']?.toString(),
      calculationType: json['calculation_type']?.toString(),
      message: json['message']?.toString(),
      success: json['success'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'result': result,
      'unit': unit,
      'calculation_type': calculationType,
      'message': message,
      'success': success,
    };
  }

  @override
  String toString() {
    return 'VacuumCalculationResponse(result: $result, unit: $unit, calculationType: $calculationType, message: $message, success: $success)';
  }
}

// Input data model for forms
class CalculationInput {
  double? volume;
  String volumeUnit = VolumeUnits.cubicMeter;
  double? flowRate;
  String flowRateUnit = FlowRateUnits.cubicMeterPerSecond;
  double? initialPressure;
  String initialPressureUnit = PressureUnits.milliBar;
  double? finalPressure;
  String finalPressureUnit = PressureUnits.milliBar;
  double? time;

  bool validateForTimeCalculation() {
    return volume != null &&
        flowRate != null &&
        initialPressure != null &&
        finalPressure != null;
  }

  bool validateForFinalPressureCalculation() {
    return volume != null &&
        flowRate != null &&
        initialPressure != null &&
        time != null;
  }

  bool validateForVolumeCalculation() {
    return flowRate != null &&
        initialPressure != null &&
        finalPressure != null &&
        time != null;
  }

  bool validateForPumpCapacityCalculation() {
    return volume != null &&
        initialPressure != null &&
        finalPressure != null &&
        time != null;
  }

  bool validateForInitialPressureCalculation() {
    return volume != null &&
        flowRate != null &&
        finalPressure != null &&
        time != null;
  }
}
