// boiling_point_api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io'; // Import for SocketException/ClientException
import 'package:flutter/foundation.dart' show debugPrint;

/// Service class to interact with the Boiling Point Calculator API.
class BoilingPointApiService {
  // API Configuration
  static const String _baseUrl = 'https://api.crozair.com';
  static const String _apiPath = '/boiling-point-calculator/';
  static const String _apiUrl = '$_baseUrl$_apiPath';
  static const String _apiKey = 'crozair-secret-2025';

  /// Calculates the new boiling temperature (T2) given P2.
  ///
  /// Requires P1 (Reference Pressure), T1 (Reference Temp),
  /// Hvap (Heat of Vaporization), and P2 (New Pressure).
  Future<Map<String, dynamic>> calculateT2({
    required double p1,
    required double t1,
    required double hvap,
    required double p2,
  }) async {
    final Map<String, dynamic> body = {
      "P1": p1,
      "T1": t1,
      "Hvap": hvap,
      "P2": p2,
    };
    debugPrint('T2 Request Body: $body');
    return _postCalculation(body);
  }

  /// Calculates the new pressure (P2) given T2.
  ///
  /// Requires P1 (Reference Pressure), T1 (Reference Temp),
  /// Hvap (Heat of Vaporization), and T2 (New Temperature).
  Future<Map<String, dynamic>> calculateP2({
    required double p1,
    required double t1,
    required double hvap,
    required double t2,
  }) async {
    final Map<String, dynamic> body = {
      "P1": p1,
      "T1": t1,
      "Hvap": hvap,
      "T2": t2,
    };
    debugPrint('P2 Request Body: $body');
    return _postCalculation(body);
  }

  /// Internal method to handle the POST request to the API.
  Future<Map<String, dynamic>> _postCalculation(
    Map<String, dynamic> body,
  ) async {
    try {
      final uri = Uri.parse(_apiUrl);

      debugPrint('API URL: $_apiUrl');
      debugPrint('Requesting calculation...');
      debugPrint(
        'Using API Key: ${_apiKey.substring(0, 8)}...',
      ); // Log partial key for security

      final response = await http.post(
        uri,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-KEY': _apiKey, // Added API key header
        },
        body: jsonEncode(body),
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Headers: ${response.headers}');

      if (response.statusCode == 200) {
        // Successful response
        debugPrint('Response Body (Success): ${response.body}');
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // Check if the API returned an error in the response body
        if (responseData.containsKey('error')) {
          return {
            "error": "API Error: ${responseData['error']}",
            "details": responseData['details'] ?? 'No additional details',
          };
        }

        return responseData;
      } else if (response.statusCode == 401) {
        // Unauthorized - API key issue
        debugPrint('Response Body (401 Unauthorized): ${response.body}');
        return {
          "error": "Authentication Failed: Invalid API Key",
          "details": "Status code: 401 Unauthorized",
        };
      } else if (response.statusCode == 403) {
        // Forbidden - API key rejected
        debugPrint('Response Body (403 Forbidden): ${response.body}');
        return {
          "error": "Access Denied: API Key Rejected",
          "details": "Status code: 403 Forbidden",
        };
      } else if (response.statusCode == 400) {
        // Bad Request - invalid parameters
        debugPrint('Response Body (400 Bad Request): ${response.body}');
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        return {
          "error":
              "Invalid Request: ${errorData['error'] ?? 'Check your input parameters'}",
          "details": errorData['details'] ?? response.body,
        };
      } else if (response.statusCode >= 500) {
        // Server errors
        debugPrint(
          'Response Body (Server Error ${response.statusCode}): ${response.body}',
        );
        return {
          "error": "Server Error: Please try again later",
          "details": "Status code: ${response.statusCode}",
        };
      } else {
        // Handle other non-200 status codes
        debugPrint(
          'Response Body (Error ${response.statusCode}): ${response.body}',
        );
        return {
          "error": "API failed. Status code: ${response.statusCode}",
          "details": response.body.isNotEmpty
              ? response.body
              : 'No response body',
        };
      }
    } on SocketException catch (e) {
      // Handle network connectivity issues or server being unreachable
      debugPrint('*** EXCEPTION: Network error (SocketException) ***');
      debugPrint('SocketException details: $e');
      return {
        "error": "Network Error: Could not connect to the server at $_baseUrl.",
        "details":
            "Check your internet connection and the server status. Error: $e",
      };
    } on http.ClientException catch (e) {
      // Handle HTTP client-side errors (e.g., malformed URL, connection errors)
      debugPrint('*** EXCEPTION: Client error (http.ClientException) ***');
      debugPrint('ClientException details: $e');
      return {
        "error": "Connection Error: A network issue occurred.",
        "details": "Details: ${e.message}",
      };
    } on FormatException catch (e) {
      // Handle errors if the server returns invalid JSON
      debugPrint('*** EXCEPTION: JSON format error (FormatException) ***');
      debugPrint('FormatException details: $e');
      return {
        "error": "Data Error: Received invalid response from the server.",
        "details": "The server returned malformed data. Error: $e",
      };
    } catch (e) {
      // Catch any other unexpected exception
      debugPrint('*** EXCEPTION: Unknown error ***');
      debugPrint('Error details: $e');
      debugPrint('Error type: ${e.runtimeType}');
      return {
        "error": "An unexpected error occurred during API call.",
        "details": "Error: ${e.toString()}",
      };
    }
  }

  // Optional: Method to validate API connection (for testing)
  Future<bool> testConnection() async {
    try {
      final testBody = {
        "P1": 101325, // Standard atmospheric pressure
        "T1": 100, // Water boiling point at standard pressure
        "Hvap": 40660, // Heat of vaporization for water
        "P2": 70000, // Lower pressure
      };

      final result = await _postCalculation(testBody);
      return !result.containsKey('error');
    } catch (e) {
      debugPrint('Connection test failed: $e');
      return false;
    }
  }
}
