// altimeter_page.dart

import 'package:flutter/material.dart';
import 'altimeter_controller.dart';

class AltimeterPage extends StatefulWidget {
  const AltimeterPage({super.key});

  @override
  State<AltimeterPage> createState() => _AltimeterPageState();
}

class _AltimeterPageState extends State<AltimeterPage> {
  late final AltimeterController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AltimeterController();
    // Listen for errors to show snackbar
    _controller.addListener(_handleControllerChange);
    // Automatically fetch data on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.requestLocationAndFetchData();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleControllerChange() {
    if (_controller.errorMessage != null && mounted) {
      _showErrorSnackBar(context, _controller.errorMessage!);
      _controller.clearError();
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Helper method to build Dropdown items with screenshot styling
  List<DropdownMenuItem<String>> _buildDropdownItems(List<String> units) {
    return units
        .map(
          (unit) => DropdownMenuItem(
            value: unit,
            child: Text(
              unit,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        )
        .toList();
  }

  // Widget to build a single unit dropdown matching screenshot
  Widget _buildUnitDropdown({
    required String currentValue,
    required List<String> units,
    required Function(String?) onChanged,
  }) {
    return Container(
      width: 100, // Fixed width for all dropdowns
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          items: _buildDropdownItems(units),
          onChanged: onChanged,
          icon: const Icon(
            Icons.arrow_drop_down,
            color: Colors.black54,
            size: 20,
          ),
          isDense: true,
          isExpanded: true, // Make dropdown fill the container width
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  // Widget to build a single data card matching screenshot
  Widget _buildDataCard({
    required String title,
    required String value,
    required String unit,
    required List<String> units,
    required Function(String?) onUnitChanged,
    required IconData icon,
  }) {
    // Display dashes if value is "0.00" (no data loaded yet)
    final displayValue = value == "0.00" ? "- - -" : value;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFB3D4F5), // Light blue from screenshot
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  displayValue,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: displayValue == "- - -"
                        ? const Color(0xFF94B8E0)
                        : Colors.black87,
                    letterSpacing: displayValue == "- - -" ? 4 : 0,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(
                width: 16,
              ), // Add spacing between value and dropdown
              _buildUnitDropdown(
                currentValue: unit,
                units: units,
                onChanged: onUnitChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget to hold the content, matching the main card in the screenshot
  Widget _buildAltimeterWidgetCard(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      shadowColor: Colors.black.withValues(alpha: 0.1),
      margin: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Elevation Reader with icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.landscape,
                    size: 28,
                    color: Color(0xFF2196F3),
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Current Height from Sealevel',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 1. ELEVATION CARD
            _buildDataCard(
              title: 'Current Elevation',
              value: _controller.displayedElevation.toStringAsFixed(2),
              unit: _controller.elevationUnit,
              units: AltimeterController.kElevationUnits,
              onUnitChanged: _controller.setElevationUnit,
              icon: Icons.terrain,
            ),

            // 2. VACUUM UNIT CARD
            _buildDataCard(
              title: 'Vacuum Unit',
              value: _controller.displayedVacuum.toStringAsFixed(2),
              unit: _controller.vacuumUnit,
              units: AltimeterController.kVacuumUnits,
              onUnitChanged: _controller.setVacuumUnit,
              icon: Icons.air,
            ),

            // 3. PRESSURE CARD
            _buildDataCard(
              title: 'Atmospheric Pressure',
              value: _controller.displayedPressure.toStringAsFixed(2),
              unit: _controller.pressureUnit,
              units: AltimeterController.kPressureUnits,
              onUnitChanged: _controller.setPressureUnit,
              icon: Icons.speed,
            ),

            const SizedBox(height: 24),
            _buildLocationInfo(),
            const SizedBox(height: 16),
            _buildRefreshButton(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Altimeter',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.white,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAltimeterWidgetCard(context),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLocationInfo() {
    // Check if locationData is null
    final bool hasLocation = _controller.locationData != null;

    final String lat = hasLocation
        ? _controller.latitude.toStringAsFixed(6)
        : 'N/A';

    final String lon = hasLocation
        ? _controller.longitude.toStringAsFixed(6)
        : 'N/A';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB3D4F5), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_on, size: 18, color: Color(0xFF2196F3)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Lat: $lat, Lon: $lon',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF37474F),
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshButton() {
    final bool isLoading = _controller.loading;
    final String buttonText = isLoading ? 'FETCHING DATA...' : 'REFRESH';

    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () {
                _controller.requestLocationAndFetchData();
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          disabledBackgroundColor: const Color(0xFF90CAF9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            else
              const Icon(Icons.my_location, size: 22, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              buttonText,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                letterSpacing: 1,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
