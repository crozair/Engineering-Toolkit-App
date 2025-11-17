// lib/components/altimeter_tools/location_service.dart

import 'package:geolocator/geolocator.dart';
// REMOVED: import 'package:http/http.dart' as http;

/// A service class responsible for handling location permissions and
/// fetching coordinates.
class LocationService {
  /// Requests necessary permissions and fetches the user's current location.
  ///
  /// Returns a [Position] object containing latitude, longitude, etc.
  /// Throws an [Exception] if location services are disabled or permissions are denied.
  static Future<Position> fetchLocation() async {
    // 1. Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Location services are disabled.");
    }

    // 2. Check and request permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Location permission denied.");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        "Location permission permanently denied. Please enable it in device settings.",
      );
    }

    // 3. Define location settings
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
    );

    // 4. Get current position with optional timeout
    return await Geolocator.getCurrentPosition(
      locationSettings: locationSettings,
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        throw Exception("Location request timed out.");
      },
    );
  }

  // Removed: sendLocationToServer() and fetchAndSendLocation()
}
