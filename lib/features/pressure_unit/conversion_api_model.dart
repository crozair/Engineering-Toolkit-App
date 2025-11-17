import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show debugPrint; // <--- NEW IMPORT

/// Service class to handle the Pressure Converter API interaction.
class PressureConverterService {
  // Base URL for the Pressure converter endpoint.
  // Note: Using http (not https) since it's a local/internal IP.
  static const String _baseUrl = 'https://api.crozair.com';
  static const String _endpoint = '/pressure-convertor/';
  static const String _apiKey = 'crozair-secret-2025';

  /// Converts a pressure value from one unit to another.
  ///
  /// The method expects:
  /// - [value]: The numeric pressure reading (e.g., 760).
  /// - [unit]: The source unit (e.g., "torr").
  /// - [toUnit]: The target unit (e.g., "bar").
  ///
  /// Returns a `Future<Map<String, dynamic>>` containing the API response data, // <--- FIXED (backticks added)
  /// or throws an exception on failure.
  Future<Map<String, dynamic>> convertPressure({
    required double value,
    required String unit,
    required String toUnit,
  }) async {
    final uri = Uri.parse('$_baseUrl$_endpoint');
    debugPrint('URI---> $uri'); // <--- FIXED

    // Body data as specified in the request
    // FIX: Key corrected from "unit" to "from_unit" to match API requirement
    final Map<String, dynamic> requestBody = {
      "value": value,
      "from_unit": unit,
      "to_unit": toUnit,
    };

    try {
      final response = await http.post(
        uri,
        headers: <String, String>{
          // API specification: Content-Type: application/json
          'Content-Type': 'application/json; charset=UTF-8',
          // Optionally, specify Accept header if required by the server
          'Accept': 'application/json',
          'X-API-KEY': _apiKey, // Added API key header
        },
        // Encode the Dart Map into a JSON string
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        // Successful response
        // Decode the JSON string response body into a Dart Map
        final Map<String, dynamic> responseData =
            jsonDecode(response.body) as Map<String, dynamic>;

        // **-- Requested Action: Print the full response data --**
        debugPrint('✅ API Response (Status 200):'); // <--- FIXED
        debugPrint(responseData.toString()); // <--- FIXED
        // **------------------------------------------------------**

        return responseData;
      } else {
        // Handle non-200 status codes (e.g., 400, 500)
        final errorDetail =
            'Status: ${response.statusCode}, Body: ${response.body}';
        debugPrint(
          '❌ API Error Response: $errorDetail',
        ); // Print the error response // <--- FIXED
        throw Exception('Failed to convert pressure. $errorDetail');
      }
    } catch (e) {
      // Handle network errors (e.g., connection refused, timeout)
      debugPrint(
        '🔥 Network Error: $e',
      ); // Print the network error // <--- FIXED
      throw Exception(
        'Failed to connect to the pressure conversion service: $e',
      );
    }
  }
}
