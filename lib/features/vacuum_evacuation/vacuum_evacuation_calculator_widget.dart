import 'package:flutter/material.dart';
import 'vacuum_api_service.dart';
import 'units.dart';

class VacuumEvacuationCalculatorWidget extends StatefulWidget {
  const VacuumEvacuationCalculatorWidget({super.key});

  @override
  VacuumEvacuationCalculatorWidgetState createState() =>
      VacuumEvacuationCalculatorWidgetState();
}

class VacuumEvacuationCalculatorWidgetState
    extends State<VacuumEvacuationCalculatorWidget> {
  final CalculationInput _input = CalculationInput();
  bool _isLoading = false;
  String _errorMessage = '';
  String? _calculatedField;

  // Text editing controllers for all fields
  final TextEditingController _volumeController = TextEditingController();
  final TextEditingController _flowRateController = TextEditingController();
  final TextEditingController _initialPressureController =
      TextEditingController();
  final TextEditingController _finalPressureController =
      TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  // Store original values for unit conversion
  double? _originalVolume;
  double? _originalFlowRate;
  double? _originalInitialPressure;
  double? _originalFinalPressure;
  double? _originalTime;

  // Time unit for display (API always uses seconds)
  String _timeUnit = 's';

  @override
  void initState() {
    super.initState();
    _initializeDefaults();
  }

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    _volumeController.dispose();
    _flowRateController.dispose();
    _initialPressureController.dispose();
    _finalPressureController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _initializeDefaults() {
    _input.volumeUnit = VolumeUnits.cubicMeter;
    _input.flowRateUnit = FlowRateUnits.cubicMeterPerSecond;
    _input.initialPressureUnit = PressureUnits.milliBar;
    _input.finalPressureUnit = PressureUnits.milliBar;

    // Set initial controller values
    _initialPressureController.text = '1000'; // Atmospheric pressure default
    _originalInitialPressure = 1000.0;

    _logUI('UI Initialized with defaults');
    _logUI('Initial Pressure: 1000 mbar (atmospheric)');
  }

  void _updateInputFromControllers() {
    setState(() {
      _input.volume = _parseNumber(_volumeController.text);
      _input.flowRate = _parseNumber(_flowRateController.text);
      _input.initialPressure = _parseNumber(_initialPressureController.text);
      _input.finalPressure = _parseNumber(_finalPressureController.text);
      _input.time = _parseNumber(_timeController.text);
    });

    _logUI('=== UI INPUT UPDATED ===');
    _logUI('Volume: ${_input.volume} ${_input.volumeUnit}');
    _logUI('Flow Rate: ${_input.flowRate} ${_input.flowRateUnit}');
    _logUI(
      'Initial Pressure: ${_input.initialPressure} ${_input.initialPressureUnit}',
    );
    _logUI(
      'Final Pressure: ${_input.finalPressure} ${_input.finalPressureUnit}',
    );
    _logUI('Time: ${_input.time} seconds');
  }

  double? _parseNumber(String value) {
    if (value.isEmpty) return null;
    return double.tryParse(value);
  }

  // Unit conversion methods
  void _convertVolume(String newUnit) {
    if (_input.volume != null && _originalVolume != null) {
      final convertedValue = VolumeUnits.convert(
        _originalVolume!,
        _input.volumeUnit,
        newUnit,
      );
      _volumeController.text = convertedValue.toStringAsFixed(4);
      _input.volume = convertedValue;
      _logUI(
        'Volume converted: $_originalVolume ${_input.volumeUnit} -> $convertedValue $newUnit',
      );
    }
    _input.volumeUnit = newUnit;
  }

  void _convertFlowRate(String newUnit) {
    if (_input.flowRate != null && _originalFlowRate != null) {
      final convertedValue = FlowRateUnits.convert(
        _originalFlowRate!,
        _input.flowRateUnit,
        newUnit,
      );
      _flowRateController.text = convertedValue.toStringAsFixed(4);
      _input.flowRate = convertedValue;
      _logUI(
        'Flow Rate converted: $_originalFlowRate ${_input.flowRateUnit} -> $convertedValue $newUnit',
      );
    }
    _input.flowRateUnit = newUnit;
  }

  void _convertInitialPressure(String newUnit) {
    if (_input.initialPressure != null && _originalInitialPressure != null) {
      final convertedValue = PressureUnits.convert(
        _originalInitialPressure!,
        _input.initialPressureUnit,
        newUnit,
      );
      _initialPressureController.text = convertedValue.toStringAsFixed(4);
      _input.initialPressure = convertedValue;
      _logUI(
        'Initial Pressure converted: $_originalInitialPressure ${_input.initialPressureUnit} -> $convertedValue $newUnit',
      );
    }
    _input.initialPressureUnit = newUnit;
  }

  void _convertFinalPressure(String newUnit) {
    if (_input.finalPressure != null && _originalFinalPressure != null) {
      final convertedValue = PressureUnits.convert(
        _originalFinalPressure!,
        _input.finalPressureUnit,
        newUnit,
      );
      _finalPressureController.text = convertedValue.toStringAsFixed(4);
      _input.finalPressure = convertedValue;
      _logUI(
        'Final Pressure converted: $_originalFinalPressure ${_input.finalPressureUnit} -> $convertedValue $newUnit',
      );
    }
    _input.finalPressureUnit = newUnit;
  }

  void _convertTime(String newUnit) {
    if (_input.time != null && _originalTime != null) {
      final convertedValue = TimeUnits.convert(_originalTime!, 's', newUnit);
      _timeController.text = convertedValue.toStringAsFixed(4);
      _input.time = convertedValue;
      _logUI('Time converted: $_originalTime s -> $convertedValue $newUnit');
    }
    _timeUnit = newUnit;
  }

  Future<void> _calculate() async {
    _updateInputFromControllers();

    final String? fieldToCalculate = _getEmptyField();

    if (fieldToCalculate == null) {
      setState(() {
        _errorMessage =
            'All fields are filled! Please leave one field empty to calculate.';
      });
      return;
    }

    if (!_validateInputs(fieldToCalculate)) return;

    _logUI('=== CALCULATION STARTED ===');
    _logUI('Calculating field: $fieldToCalculate');
    _logUI('Sending data to API service...');

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _calculatedField = fieldToCalculate;
    });

    try {
      VacuumCalculationResponse? result;

      switch (fieldToCalculate) {
        case 'volume':
          _logUI('Calling calculateVolume API');
          result = await VacuumEvacuationService.calculateVolume(
            q: _input.flowRate!,
            qUnit: _input.flowRateUnit,
            p0: _input.initialPressure!,
            p0Unit: _input.initialPressureUnit,
            p1: _input.finalPressure!,
            p1Unit: _input.finalPressureUnit,
            t: _input.time!,
          );
          break;
        case 'flow_rate':
          _logUI('Calling calculatePumpCapacity API');
          result = await VacuumEvacuationService.calculatePumpCapacity(
            v: _input.volume!,
            vUnit: _input.volumeUnit,
            p0: _input.initialPressure!,
            p0Unit: _input.initialPressureUnit,
            p1: _input.finalPressure!,
            p1Unit: _input.finalPressureUnit,
            t: _input.time!,
          );
          break;
        case 'initial_pressure':
          _logUI('Calling calculateInitialPressure API');
          result = await VacuumEvacuationService.calculateInitialPressure(
            v: _input.volume!,
            vUnit: _input.volumeUnit,
            q: _input.flowRate!,
            qUnit: _input.flowRateUnit,
            p1: _input.finalPressure!,
            p1Unit: _input.finalPressureUnit,
            t: _input.time!,
          );
          break;
        case 'final_pressure':
          _logUI('Calling calculateFinalPressure API');
          result = await VacuumEvacuationService.calculateFinalPressure(
            v: _input.volume!,
            vUnit: _input.volumeUnit,
            q: _input.flowRate!,
            qUnit: _input.flowRateUnit,
            p0: _input.initialPressure!,
            p0Unit: _input.initialPressureUnit,
            t: _input.time!,
          );
          break;
        case 'time':
          _logUI('Calling calculateTime API');
          result = await VacuumEvacuationService.calculateTime(
            v: _input.volume!,
            vUnit: _input.volumeUnit,
            q: _input.flowRate!,
            qUnit: _input.flowRateUnit,
            p0: _input.initialPressure!,
            p0Unit: _input.initialPressureUnit,
            p1: _input.finalPressure!,
            p1Unit: _input.finalPressureUnit,
          );
          break;
      }

      if (result != null && result.result != null) {
        _logUI('✅ API call completed successfully');
        _logUI('Result: ${result.result} ${result.unit}');

        // Update the calculated field with the result
        _updateCalculatedField(fieldToCalculate, result.result!, result.unit);
      } else {
        throw HttpException('No result received from API');
      }
    } on HttpException catch (e) {
      _logUI('❌ API Error: ${e.message}');
      setState(() {
        _errorMessage = 'Error: ${e.message}';
      });
    } catch (e) {
      _logUI('❌ Unexpected Error: $e');
      setState(() {
        _errorMessage = 'Unexpected error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
        _calculatedField = null;
      });
      _logUI('=== CALCULATION COMPLETED ===');
    }
  }

  String? _getEmptyField() {
    int emptyFields = 0;
    String? emptyField;

    if (_input.volume == null) {
      emptyFields++;
      emptyField = 'volume';
    }
    if (_input.flowRate == null) {
      emptyFields++;
      emptyField = 'flow_rate';
    }
    if (_input.initialPressure == null) {
      emptyFields++;
      emptyField = 'initial_pressure';
    }
    if (_input.finalPressure == null) {
      emptyFields++;
      emptyField = 'final_pressure';
    }
    if (_input.time == null) {
      emptyFields++;
      emptyField = 'time';
    }

    _logUI('Empty fields count: $emptyFields');

    if (emptyFields == 0) {
      return null; // All fields filled
    } else if (emptyFields == 1) {
      return emptyField; // Exactly one field empty - perfect for calculation
    } else {
      return ''; // Multiple fields empty
    }
  }

  void _updateCalculatedField(
    String fieldName,
    double result,
    String? resultUnit,
  ) {
    _logUI(
      'Updating calculated field: $fieldName with value: $result $resultUnit',
    );

    setState(() {
      switch (fieldName) {
        case 'volume':
          // Store original value for unit conversion
          _originalVolume = result;
          // Convert to current UI unit if needed
          if (resultUnit != null && resultUnit != _input.volumeUnit) {
            result = VolumeUnits.convert(result, resultUnit, _input.volumeUnit);
            _logUI(
              'Volume converted from $resultUnit to ${_input.volumeUnit}: $result',
            );
          }
          _volumeController.text = result.toStringAsFixed(4);
          _input.volume = result;
          _logUI('Volume set to: ${_volumeController.text}');
          break;
        case 'flow_rate':
          _originalFlowRate = result;
          if (resultUnit != null && resultUnit != _input.flowRateUnit) {
            result = FlowRateUnits.convert(
              result,
              resultUnit,
              _input.flowRateUnit,
            );
            _logUI(
              'Flow Rate converted from $resultUnit to ${_input.flowRateUnit}: $result',
            );
          }
          _flowRateController.text = result.toStringAsFixed(4);
          _input.flowRate = result;
          _logUI('Flow Rate set to: ${_flowRateController.text}');
          break;
        case 'initial_pressure':
          _originalInitialPressure = result;
          if (resultUnit != null && resultUnit != _input.initialPressureUnit) {
            result = PressureUnits.convert(
              result,
              resultUnit,
              _input.initialPressureUnit,
            );
            _logUI(
              'Initial Pressure converted from $resultUnit to ${_input.initialPressureUnit}: $result',
            );
          }
          _initialPressureController.text = result.toStringAsFixed(4);
          _input.initialPressure = result;
          _logUI('Initial Pressure set to: ${_initialPressureController.text}');
          break;
        case 'final_pressure':
          _originalFinalPressure = result;
          if (resultUnit != null && resultUnit != _input.finalPressureUnit) {
            result = PressureUnits.convert(
              result,
              resultUnit,
              _input.finalPressureUnit,
            );
            _logUI(
              'Final Pressure converted from $resultUnit to ${_input.finalPressureUnit}: $result',
            );
          }
          _finalPressureController.text = result.toStringAsFixed(4);
          _input.finalPressure = result;
          _logUI('Final Pressure set to: ${_finalPressureController.text}');
          break;
        case 'time':
          _originalTime = result;
          // API always returns time in seconds, convert to current UI unit
          if (_timeUnit != 's') {
            result = TimeUnits.convert(result, 's', _timeUnit);
            _logUI('Time converted from s to $_timeUnit: $result');
          }
          _timeController.text = result.toStringAsFixed(4);
          _input.time = result;
          _logUI('Time set to: ${_timeController.text}');
          break;
      }
    });
  }

  bool _validateInputs(String fieldToCalculate) {
    int filledFields = 0;
    if (_input.volume != null) filledFields++;
    if (_input.flowRate != null) filledFields++;
    if (_input.initialPressure != null) filledFields++;
    if (_input.finalPressure != null) filledFields++;
    if (_input.time != null) filledFields++;

    _logUI('=== INPUT VALIDATION ===');
    _logUI('Filled fields count: $filledFields');
    _logUI(
      'Volume: ${_input.volume} (${_input.volume != null ? "filled" : "empty"})',
    );
    _logUI(
      'Flow Rate: ${_input.flowRate} (${_input.flowRate != null ? "filled" : "empty"})',
    );
    _logUI(
      'Initial Pressure: ${_input.initialPressure} (${_input.initialPressure != null ? "filled" : "empty"})',
    );
    _logUI(
      'Final Pressure: ${_input.finalPressure} (${_input.finalPressure != null ? "filled" : "empty"})',
    );
    _logUI(
      'Time: ${_input.time} (${_input.time != null ? "filled" : "empty"})',
    );

    if (filledFields != 4) {
      _logUI(
        '❌ Validation failed: Need exactly 4 fields filled, got $filledFields',
      );
      if (filledFields < 4) {
        setState(() {
          _errorMessage =
              'Please fill exactly 4 fields and leave one empty to calculate.';
        });
      } else {
        setState(() {
          _errorMessage =
              'All fields are filled! Please leave one field empty to calculate.';
        });
      }
      return false;
    }

    _logUI('✅ Validation passed: Calculating $fieldToCalculate');
    return true;
  }

  void _clearAll() {
    _logUI('=== CLEARING ALL FIELDS ===');
    setState(() {
      _volumeController.clear();
      _flowRateController.clear();
      _initialPressureController.text = '1000';
      _finalPressureController.clear();
      _timeController.clear();

      _input.volume = null;
      _input.flowRate = null;
      _input.initialPressure = 1000.0;
      _input.finalPressure = null;
      _input.time = null;
      _errorMessage = '';
      _calculatedField = null;

      // Reset original values
      _originalVolume = null;
      _originalFlowRate = null;
      _originalInitialPressure = 1000.0;
      _originalFinalPressure = null;
      _originalTime = null;
    });
    _logUI('All fields cleared, Initial Pressure reset to 1000 mbar');
  }

  void _fillSampleData() {
    _logUI('=== FILLING SAMPLE DATA ===');
    setState(() {
      _volumeController.text = '1.0';
      _flowRateController.text = '0.1';
      _initialPressureController.text = '1000';
      _finalPressureController.text = '100';
      _timeController.clear();

      _input.volume = 1.0;
      _input.flowRate = 0.1;
      _input.initialPressure = 1000.0;
      _input.finalPressure = 100.0;
      _input.time = null;

      // Set original values
      _originalVolume = 1.0;
      _originalFlowRate = 0.1;
      _originalInitialPressure = 1000.0;
      _originalFinalPressure = 100.0;
      _originalTime = null;
    });
    _logUI(
      'Sample data filled: Volume=1.0 m³, Flow Rate=0.1 m³/s, Initial Pressure=1000 mbar, Final Pressure=100 mbar, Time=empty',
    );
  }

  void _logUI(String message) {
    final timestamp = DateTime.now().toString().split('.').first;
    debugPrint('[$timestamp] UI_DEBUG: $message');
  }

  void _onFieldChanged(String fieldName, String value) {
    _logUI('Field changed: $fieldName = "$value"');

    // Update original value when user manually enters a value
    final parsedValue = _parseNumber(value);
    if (parsedValue != null) {
      switch (fieldName) {
        case 'volume':
          _originalVolume = parsedValue;
          break;
        case 'flow_rate':
          _originalFlowRate = parsedValue;
          break;
        case 'initial_pressure':
          _originalInitialPressure = parsedValue;
          break;
        case 'final_pressure':
          _originalFinalPressure = parsedValue;
          break;
        case 'time':
          _originalTime = parsedValue;
          break;
      }
    }

    _updateInputFromControllers();

    // Clear error when user starts typing
    if (_errorMessage.isNotEmpty) {
      setState(() {
        _errorMessage = '';
      });
    }
  }

  void _onUnitChanged(String fieldName, String newUnit) {
    _logUI('Unit changed: $fieldName = $newUnit');

    // Convert the value when unit changes
    switch (fieldName) {
      case 'volume':
        _convertVolume(newUnit);
        break;
      case 'flow_rate':
        _convertFlowRate(newUnit);
        break;
      case 'initial_pressure':
        _convertInitialPressure(newUnit);
        break;
      case 'final_pressure':
        _convertFinalPressure(newUnit);
        break;
      case 'time':
        _convertTime(newUnit);
        break;
    }

    _updateInputFromControllers();
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required List<String> units,
    required String selectedUnit,
    required Function(String?) onUnitChanged,
    required String fieldName,
    String? hintText,
  }) {
    final bool isCalculated = _calculatedField == fieldName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),

        // Input row
        Row(
          children: [
            // Text field
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hintText ?? 'Enter value',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[400]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.blue[800]!),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  filled: isCalculated,
                  fillColor: isCalculated
                      ? Colors.green[50]!
                      : Colors.transparent,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) => _onFieldChanged(fieldName, value),
                style: TextStyle(
                  color: isCalculated ? Colors.green[800] : Colors.black,
                  fontWeight: isCalculated
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Unit dropdown
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[400]!),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedUnit,
                      isExpanded: true,
                      items: units.map((String unit) {
                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(
                            unit,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        _onUnitChanged(fieldName, value!);
                        onUnitChanged(value);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoText(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.grey[600],
        fontSize: 12,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildTipCard() {
    return Card(
      color: Colors.blue[50],
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.blue[100]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.orange[700], size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Tip: Fill exactly 4 fields and leave one empty, then click "Calculate" to compute the missing value. Values will automatically convert when changing units.',
                style: TextStyle(color: Colors.blue[800], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorSection() {
    if (_errorMessage.isNotEmpty) {
      _logUI('Displaying error: $_errorMessage');
      return Card(
        color: Colors.red[50],
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.red[200]!),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(Icons.error, color: Colors.red[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _errorMessage,
                  style: TextStyle(color: Colors.red[800]),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    _logUI('=== UI BUILD ===');
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Vacuum Evacuation',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue[800],
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _clearAll,
            tooltip: 'Clear All',
          ),
          IconButton(
            icon: const Icon(Icons.science, color: Colors.white),
            onPressed: _fillSampleData,
            tooltip: 'Fill Sample Data',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Input Parameters',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            const SizedBox(height: 16),

            // Input Fields Card
            Expanded(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ListView(
                    children: [
                      // Chamber Volume
                      _buildInputField(
                        label: 'Chamber Volume (V)',
                        controller: _volumeController,
                        units: VolumeUnits.all,
                        selectedUnit: _input.volumeUnit,
                        onUnitChanged: (value) =>
                            setState(() => _input.volumeUnit = value!),
                        fieldName: 'volume',
                        hintText: 'Enter volume',
                      ),
                      const SizedBox(height: 16),

                      // Pump Flow Rate
                      _buildInputField(
                        label: 'Flow Rate (q)',
                        controller: _flowRateController,
                        units: FlowRateUnits.all,
                        selectedUnit: _input.flowRateUnit,
                        onUnitChanged: (value) =>
                            setState(() => _input.flowRateUnit = value!),
                        fieldName: 'flow_rate',
                        hintText: 'Enter flow rate',
                      ),
                      const SizedBox(height: 16),

                      // Start Pressure
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInputField(
                            label: 'Start Pressure (P₀)',
                            controller: _initialPressureController,
                            units: PressureUnits.all,
                            selectedUnit: _input.initialPressureUnit,
                            onUnitChanged: (value) => setState(
                              () => _input.initialPressureUnit = value!,
                            ),
                            fieldName: 'initial_pressure',
                            hintText: 'Atmospheric pressure',
                          ),
                          const SizedBox(height: 8),
                          _buildInfoText(
                            'Atmospheric pressure (typically 1000 mbar, 760 mmHg, 14.7 psi)',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Target Vacuum
                      _buildInputField(
                        label: 'Target Vacuum (P₁)',
                        controller: _finalPressureController,
                        units: PressureUnits.all,
                        selectedUnit: _input.finalPressureUnit,
                        onUnitChanged: (value) =>
                            setState(() => _input.finalPressureUnit = value!),
                        fieldName: 'final_pressure',
                        hintText: 'Enter target vacuum',
                      ),
                      const SizedBox(height: 16),

                      // Evacuation Time
                      _buildInputField(
                        label: 'Evacuation Time (t)',
                        controller: _timeController,
                        units: TimeUnits.all,
                        selectedUnit: _timeUnit,
                        onUnitChanged: (value) => setState(() {
                          if (value != null) {
                            _timeUnit = value;
                            _onUnitChanged('time', value);
                          }
                        }),
                        fieldName: 'time',
                        hintText: 'Enter time',
                      ),
                      const SizedBox(height: 24),

                      // Tip Section
                      _buildTipCard(),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: _isLoading
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.calculate),
                label: Text(
                  _isLoading ? 'CALCULATING...' : 'CALCULATE',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Error Section
            _buildErrorSection(),
          ],
        ),
      ),
    );
  }
}
