import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'barometric_calculation.dart';
import 'barometric_result.dart';
import 'barometric_service.dart';
import 'barometric_exceptions.dart';

class BarometricCalculator extends StatefulWidget {
  const BarometricCalculator({super.key});

  @override
  State<BarometricCalculator> createState() => _BarometricCalculatorState();
}

class _BarometricCalculatorState extends State<BarometricCalculator> {
  final BarometricService _service = BarometricService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _pressureController = TextEditingController();
  final TextEditingController _densityController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();

  String _pressureUnit = 'Pa';
  String _heightUnit = 'm';
  String _selectedFluid = 'Water (Pure)';

  BarometricResult? _result;
  bool _isLoading = false;
  bool _isGettingLocation = false;
  String? _errorMessage;

  final Map<String, double> _fluidDensities =
      BarometricService.getCommonFluidDensities();

  final List<String> _pressureUnits = [
    'Pa',
    'kPa',
    'bar',
    'atm',
    'psi',
    'inHg',
    'mmHg',
  ];
  final List<String> _heightUnits = ['m', 'ft', 'cm', 'km', 'mi'];

  @override
  void initState() {
    super.initState();
    _densityController.text = _fluidDensities[_selectedFluid]!.toStringAsFixed(
      1,
    );
    // Remove static pressure and coordinates - we'll get them from user location
    _getUserLocation();
  }

  // Step 1: Get user's current location
  void _getUserLocation() async {
    setState(() {
      _isGettingLocation = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.calculateHeightWithDeviceLocation(
        double.parse(_densityController.text),
      );

      // Step 2 & 3: Got lat-long and pressure from API
      setState(() {
        // Step 4: Show pressure in text box
        _pressureController.text = result.pressure.toStringAsFixed(2);
        _latController.text =
            result.metadata?['input']?['lat']?.toString() ?? '0.0';
        _lonController.text =
            result.metadata?['input']?['lon']?.toString() ?? '0.0';
        _pressureUnit = 'Pa'; // Pressure from API is always in Pa
      });
    } on BarometricException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to get location: $e';
      });
    } finally {
      setState(() {
        _isGettingLocation = false;
      });
    }
  }

  // Step 4 & 5: Calculate height using the fetched pressure
  void _calculateHeight() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _errorMessage = null;
    });

    try {
      double? pressure;
      if (_pressureController.text.isNotEmpty) {
        pressure = BarometricService.convertToPascals(
          double.parse(_pressureController.text),
          _pressureUnit,
        );
      }

      double density = double.parse(_densityController.text);

      final calculation = BarometricCalculation(
        pressure: pressure,
        fluidDensity: density,
        latitude: _latController.text.isNotEmpty
            ? double.parse(_latController.text)
            : null,
        longitude: _lonController.text.isNotEmpty
            ? double.parse(_lonController.text)
            : null,
      );

      // Step 5: Send to barometric API and get response
      final result = await _service.calculateHeight(calculation);

      setState(() {
        _result = result;
      });
    } on BarometricException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _refreshLocation() {
    _getUserLocation();
  }

  void _onFluidChanged(String? fluid) {
    if (fluid != null) {
      setState(() {
        _selectedFluid = fluid;
        _densityController.text = _fluidDensities[fluid]!.toStringAsFixed(1);
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _pressureController.clear();
      _densityController.text = _fluidDensities[_selectedFluid]!
          .toStringAsFixed(1);
      _latController.clear();
      _lonController.clear();
      _result = null;
      _errorMessage = null;
      _pressureUnit = 'Pa';
      _heightUnit = 'm';
    });
    // Get new location after reset
    _getUserLocation();
  }

  double _getDisplayHeight() {
    if (_result == null) return 0.0;
    return _result!.getHeightInUnit(_heightUnit);
  }

  String _getHeightUnitLabel() {
    switch (_heightUnit) {
      case 'ft':
        return 'feet';
      case 'cm':
        return 'centimeters';
      case 'km':
        return 'kilometers';
      case 'mi':
        return 'miles';
      default:
        return 'meters';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Barometric Leg',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        centerTitle: true,
      ),
      body: _isGettingLocation
          ? _buildLoadingScreen()
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildInfoCard(),
                      const SizedBox(height: 20),
                      _buildLocationStatusCard(),
                      const SizedBox(height: 16),
                      _buildPressureInputCard(),
                      const SizedBox(height: 16),
                      _buildFluidPropertiesCard(),
                      const SizedBox(height: 16),
                      if (_errorMessage != null) _buildErrorCard(),
                      if (_errorMessage != null) const SizedBox(height: 16),
                      _buildActionButtons(),
                      const SizedBox(height: 24),
                      if (_result != null) _buildResults(),
                      const SizedBox(height: 16),
                      _buildFormulaReference(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(
            'Getting your location...',
            style: TextStyle(
              fontSize: 18,
              color: Colors.blue[700],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Please allow location permissions',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[600]!, Colors.blue[800]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.calculate, color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Barometric Calculator',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Automatically fetches pressure from your current location',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationStatusCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              _latController.text.isNotEmpty
                  ? Icons.location_on
                  : Icons.location_off,
              color: _latController.text.isNotEmpty
                  ? Colors.green
                  : Colors.orange,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _latController.text.isNotEmpty
                        ? 'Location Acquired'
                        : 'Getting Location...',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _latController.text.isNotEmpty
                          ? Colors.green
                          : Colors.orange,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _latController.text.isNotEmpty
                        ? 'Lat: ${_latController.text}, Lon: ${_lonController.text}'
                        : 'Fetching your current coordinates...',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _refreshLocation,
              icon: const Icon(Icons.refresh),
              color: Colors.blue[700],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPressureInputCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compress, color: Colors.blue[700], size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Pressure Data',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _pressureController,
                    readOnly: true, // Make it read-only since it's auto-filled
                    decoration: InputDecoration(
                      labelText: 'Pressure (Auto-fetched)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      prefixIcon: Icon(
                        Icons.auto_awesome,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _pressureUnit,
                    decoration: InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    items: _pressureUnits.map((unit) {
                      return DropdownMenuItem(
                        value: unit,
                        child: Text(
                          unit,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _pressureUnit = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pressure automatically fetched from your location',
              style: TextStyle(fontSize: 12, color: Colors.green[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFluidPropertiesCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.water_drop, color: Colors.blue[700], size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Fluid Properties',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedFluid,
              decoration: InputDecoration(
                labelText: 'Fluid Type',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                prefixIcon: Icon(Icons.science, color: Colors.blue[700]),
              ),
              items: _fluidDensities.keys.map((fluid) {
                return DropdownMenuItem(value: fluid, child: Text(fluid));
              }).toList(),
              onChanged: _onFluidChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _densityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              decoration: InputDecoration(
                labelText: 'Fluid Density',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
                suffixText: 'kg/m³',
                prefixIcon: Icon(Icons.density_medium, color: Colors.blue[700]),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required';
                }
                final parsed = double.tryParse(value);
                if (parsed == null || parsed <= 0) {
                  return 'Enter positive number';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700], size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red[900], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh),
            label: const Text('Reset'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              side: BorderSide(color: Colors.blue[700]!, width: 2),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _calculateHeight,
            icon: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.calculate),
            label: Text(
              _isLoading ? 'Calculating...' : 'Calculate Height',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.blue[700],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final displayHeight = _getDisplayHeight();

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green[50]!, Colors.green[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[700], size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Barometric Calculation Results',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green[300]!, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Equivalent Fluid Column Height',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    // FIXED: Wrap the Row in a Container with constraints
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width - 100,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                displayHeight.toStringAsFixed(4),
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.green[300]!),
                            ),
                            child: DropdownButton<String>(
                              value: _heightUnit,
                              underline: Container(),
                              isDense: true,
                              items: _heightUnits.map((unit) {
                                return DropdownMenuItem(
                                  value: unit,
                                  child: Text(
                                    unit,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green[800],
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _heightUnit = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '(${_getHeightUnitLabel()})',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: [
                  _buildDetailCard(
                    'Pressure',
                    '${_result!.getPressureInKpa().toStringAsFixed(2)} kPa',
                    Icons.compress,
                  ),
                  _buildDetailCard(
                    'Fluid Density',
                    '${_result!.fluidDensity.toStringAsFixed(1)} kg/m³',
                    Icons.water_drop,
                  ),
                  if (_result!.elevation != null)
                    _buildDetailCard(
                      'Elevation',
                      '${_result!.elevation!.toStringAsFixed(1)} m',
                      Icons.terrain,
                    ),
                  _buildDetailCard(
                    'Location',
                    '${_latController.text}, ${_lonController.text}',
                    Icons.location_on,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blue[50]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: Colors.blue[700]),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaReference() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.functions, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Barometric Formula Reference',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'P = P₀ × (1 - (L × h) / T₀)^(gM/RL)',
                    style: TextStyle(
                      fontFamily: 'Monospace',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Where:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  _buildFormulaVariable('P', 'Pressure at height h (Pa)'),
                  _buildFormulaVariable('P₀', 'Sea level pressure (Pa)'),
                  _buildFormulaVariable('L', 'Temperature lapse rate (K/m)'),
                  _buildFormulaVariable('h', 'Height above sea level (m)'),
                  _buildFormulaVariable('T₀', 'Sea level temperature (K)'),
                  _buildFormulaVariable(
                    'g',
                    'Gravitational acceleration (m/s²)',
                  ),
                  _buildFormulaVariable('M', 'Molar mass of air (kg/mol)'),
                  _buildFormulaVariable(
                    'R',
                    'Universal gas constant (J/(mol·K))',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaVariable(String symbol, String description) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 2),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              symbol,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.blue[900],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            description,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pressureController.dispose();
    _densityController.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }
}
