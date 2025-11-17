// boiling_point_calculator_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

// Import the service and data files
import 'boiling_point_api_service.dart';
import 'substance_data.dart';
// Import the theme file
import 'package:mechanicalengineering/theme/app_theme.dart';

class BoilingPointCalculatorScreen extends StatefulWidget {
  const BoilingPointCalculatorScreen({super.key});

  @override
  State<BoilingPointCalculatorScreen> createState() =>
      _BoilingPointCalculatorScreenState();
}

class _BoilingPointCalculatorScreenState
    extends State<BoilingPointCalculatorScreen> {
  // State variables for substance data
  List<Substance> _allSubstances = [];
  Substance? _selectedSubstance;

  // Input Controllers for API Body
  final _p1Controller = TextEditingController();
  final _t1Controller = TextEditingController();
  final _hvapController = TextEditingController();
  final _p2Controller = TextEditingController();
  final _t2Controller = TextEditingController();

  // Custom Input Controllers (for when 'Other' is being saved)
  final _customNameController = TextEditingController();
  final _customT1Controller = TextEditingController();
  final _customP1Controller = TextEditingController();
  final _customHvapController = TextEditingController();

  final _apiService = BoilingPointApiService();

  // Track if we're currently calculating to prevent loops
  bool _isCalculating = false;

  @override
  void initState() {
    super.initState();
    _loadCustomSubstances();
  }

  @override
  void dispose() {
    _p1Controller.dispose();
    _t1Controller.dispose();
    _hvapController.dispose();
    _p2Controller.dispose();
    _t2Controller.dispose();
    _customNameController.dispose();
    _customT1Controller.dispose();
    _customP1Controller.dispose();
    _customHvapController.dispose();
    super.dispose();
  }

  // --- SharedPreferences Logic ---

  Future<void> _loadCustomSubstances() async {
    final prefs = await SharedPreferences.getInstance();
    final customData = prefs.getStringList('customSubstances') ?? [];
    List<Substance> customList = [];

    for (var item in customData) {
      try {
        customList.add(Substance.fromJson(jsonDecode(item)));
      } catch (e) {
        debugPrint('Error decoding custom substance: $e');
      }
    }

    setState(() {
      _allSubstances = [
        ...customList,
        ...predefinedSubstances,
        customSubstancePlaceholder,
      ];

      _selectedSubstance = _allSubstances.first;
      _updateInputFields(_selectedSubstance!);
    });
  }

  Future<void> _saveCustomSubstance(Substance newSubstance) async {
    final prefs = await SharedPreferences.getInstance();
    final currentList = prefs.getStringList('customSubstances') ?? [];

    final newSubstanceJson = jsonEncode(newSubstance.toJson());

    if (!currentList.contains(newSubstanceJson)) {
      currentList.insert(0, newSubstanceJson);
      await prefs.setStringList('customSubstances', currentList);
      _loadCustomSubstances();

      setState(() {
        _selectedSubstance = newSubstance;
        _updateInputFields(newSubstance);
      });
    }
  }

  // --- UI Update Logic ---

  void _updateInputFields(Substance substance) {
    if (substance.name != customSubstancePlaceholder.name) {
      _p1Controller.text = substance.p1.toString();
      _t1Controller.text = substance.t1.toString();
      _hvapController.text = substance.hvap.toString();
    } else {
      _p1Controller.clear();
      _t1Controller.clear();
      _hvapController.clear();
    }

    // Clear P2/T2 fields
    _clearP2T2Fields();
  }

  // --- Clear P2 and T2 fields only ---
  void _clearP2T2Fields() {
    _p2Controller.clear();
    _t2Controller.clear();
  }

  // --- Clear ALL fields ---
  void _clearAllFields() {
    _p1Controller.clear();
    _t1Controller.clear();
    _hvapController.clear();
    _p2Controller.clear();
    _t2Controller.clear();
  }

  // --- Input validation for numeric/decimal only ---
  String? _validateNumericInput(String? value) {
    if (value == null || value.isEmpty) return null;

    // Allow numbers with optional decimal point
    final numericRegex = RegExp(r'^\d*\.?\d*$');
    if (!numericRegex.hasMatch(value)) {
      return 'Enter numbers only';
    }

    // Check if it's a valid double
    final parsedValue = double.tryParse(value);
    if (parsedValue == null) {
      return 'Invalid number';
    }

    return null;
  }

  // --- API Call Logic ---

  Future<void> _calculateBoilingPoint() async {
    if (_isCalculating) return;

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Validate all inputs first
    final p1Error = _validateNumericInput(_p1Controller.text);
    final t1Error = _validateNumericInput(_t1Controller.text);
    final hvapError = _validateNumericInput(_hvapController.text);
    final p2Error = _validateNumericInput(_p2Controller.text);
    final t2Error = _validateNumericInput(_t2Controller.text);

    if (p1Error != null ||
        t1Error != null ||
        hvapError != null ||
        p2Error != null ||
        t2Error != null) {
      _showSnackBar('Please enter valid numbers in all fields.');
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    // Safely parse inputs
    final p1 = double.tryParse(_p1Controller.text);
    final t1 = double.tryParse(_t1Controller.text);
    final hvap = double.tryParse(_hvapController.text);
    final p2 = double.tryParse(_p2Controller.text);
    final t2 = double.tryParse(_t2Controller.text);

    // Validate required fields
    if (p1 == null || t1 == null || hvap == null) {
      _showSnackBar('P1, T1, and Hvap are required.');
      setState(() {
        _isCalculating = false;
      });
      return;
    }

    if (p1 <= 0 || t1 <= 0 || hvap <= 0) {
      _showSnackBar('P1, T1, and Hvap must be positive numbers.');
      setState(() {
        _isCalculating = false;
      });
      return;
    }

    // Determine which calculation to perform
    final p2HasText = _p2Controller.text.isNotEmpty;
    final t2HasText = _t2Controller.text.isNotEmpty;

    if (p2HasText && t2HasText) {
      _showSnackBar('Please enter either P2 OR T2, but not both.');
      setState(() {
        _isCalculating = false;
      });
      return;
    }

    if (!p2HasText && !t2HasText) {
      _showSnackBar('Please enter either P2 or T2 to calculate.');
      setState(() {
        _isCalculating = false;
      });
      return;
    }

    Map<String, dynamic> apiResult;

    try {
      if (p2HasText && !t2HasText) {
        // Calculate T2 (P2 is provided by user)
        apiResult = await _apiService.calculateT2(
          p1: p1,
          t1: t1,
          hvap: hvap,
          p2: p2!,
        );
      } else if (t2HasText && !p2HasText) {
        // Calculate P2 (T2 is provided by user)
        apiResult = await _apiService.calculateP2(
          p1: p1,
          t1: t1,
          hvap: hvap,
          t2: t2!,
        );
      } else {
        _showSnackBar('Invalid input combination.');
        setState(() {
          _isCalculating = false;
        });
        return;
      }

      // Check for API error
      if (apiResult.containsKey('error')) {
        _showSnackBar('Calculation Failed: ${apiResult['error']}');
        setState(() {
          _isCalculating = false;
        });
        return;
      }

      // Parse and display the result
      double? safeParseApiResult(dynamic value) {
        if (value is int) return value.toDouble();
        if (value is double) return value;
        return null;
      }

      // Update the appropriate field
      if (p2HasText && apiResult.containsKey('T2')) {
        final calculatedT2 = safeParseApiResult(apiResult['T2']);
        if (calculatedT2 != null) {
          _t2Controller.text = calculatedT2.toStringAsFixed(2);
          _showSnackBar('T2 calculated: ${calculatedT2.toStringAsFixed(2)} °C');
        }
      } else if (t2HasText && apiResult.containsKey('P2')) {
        final calculatedP2 = safeParseApiResult(apiResult['P2']);
        if (calculatedP2 != null) {
          _p2Controller.text = calculatedP2.toStringAsFixed(2);
          _showSnackBar(
            'P2 calculated: ${calculatedP2.toStringAsFixed(2)} kPa',
          );
        }
      }
    } catch (e) {
      _showSnackBar('Calculation Failed: $e');
    } finally {
      setState(() {
        _isCalculating = false;
      });
    }
  }

  // --- Show SnackBar for messages ---
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        backgroundColor:
            message.startsWith('T2 calculated') ||
                message.startsWith('P2 calculated')
            ? AppTheme.successColor
            : message.startsWith('Error') ||
                  message.startsWith('Calculation Failed')
            ? AppTheme.errorColor
            : AppTheme.infoColor,
      ),
    );
  }

  // --- Clear All Button Handler ---
  void _onClearAllPressed() {
    FocusScope.of(context).unfocus();
    _clearAllFields();
  }

  // Dialog to handle saving a custom substance
  Future<void> _showSaveCustomDialog(BuildContext context) async {
    _customNameController.text = _selectedSubstance!.name.startsWith('Other')
        ? ''
        : _selectedSubstance!.name;
    _customT1Controller.text = _t1Controller.text;
    _customP1Controller.text = _p1Controller.text;
    _customHvapController.text = _hvapController.text;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Save Custom Substance Parameters'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text(
                  'Saving these parameters will add a new option to your dropdown.',
                  style: TextStyle(color: AppTheme.textSecondaryColor),
                ),
                _buildCustomTextField(
                  _customNameController,
                  'Substance Name',
                  isName: true,
                ),
                _buildCustomTextField(_customT1Controller, 'Reference T1 (°C)'),
                _buildCustomTextField(
                  _customP1Controller,
                  'Reference P1 (kPa)',
                ),
                _buildCustomTextField(_customHvapController, 'Hvap (kJ/mol)'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () {
                final name = _customNameController.text.trim();
                final t1 = double.tryParse(_customT1Controller.text);
                final p1 = double.tryParse(_customP1Controller.text);
                final hvap = double.tryParse(_customHvapController.text);

                if (name.isNotEmpty &&
                    t1 != null &&
                    p1 != null &&
                    hvap != null &&
                    t1 > 0 &&
                    p1 > 0 &&
                    hvap > 0) {
                  final newSubstance = Substance(
                    name: name,
                    t1: t1,
                    p1: p1,
                    hvap: hvap,
                    isCustom: true,
                  );
                  _saveCustomSubstance(newSubstance);
                  Navigator.of(context).pop();
                  _showSnackBar('Custom substance "$name" saved successfully!');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.errorColor,
                      content: const Text(
                        'Please enter valid, positive values for all fields and a name.',
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCustomTextField(
    TextEditingController controller,
    String label, {
    bool isName = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        keyboardType: isName
            ? TextInputType.text
            : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  // Parameter input builder with numeric validation
  Widget _buildParameterInput(
    TextEditingController controller,
    String label,
    bool canBeEmpty,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        enabled: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: _validateNumericInput,
        decoration: InputDecoration(
          labelText: label,
          hintText: canBeEmpty
              ? 'Enter to calculate the other value'
              : 'Required',
          fillColor: AppTheme.surfaceColor,
          filled: true,
          errorStyle: const TextStyle(fontSize: 12),
        ),
        style: AppTheme.textTheme.bodyLarge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Boiling Point Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildSubstanceDropdown(),
            const SizedBox(height: 16),

            // Core parameters
            _buildParameterInput(
              _p1Controller,
              'P1 (Reference Pressure - kPa)',
              false,
            ),
            _buildParameterInput(
              _t1Controller,
              'T1 (Reference Temp - °C)',
              false,
            ),

            const SizedBox(height: 16),

            // Tip for P2/T2 input
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.infoColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.infoColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.infoColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Enter either P2 OR T2 to calculate the missing value',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.infoColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // P2 and T2 fields
            _buildParameterInput(
              _p2Controller,
              'P2 (New Pressure - kPa)',
              true,
            ),
            _buildParameterInput(_t2Controller, 'T2 (New Temp - °C)', true),

            // Hvap field
            const SizedBox(height: 16),
            _buildParameterInput(
              _hvapController,
              'Hvap (Heat of Vaporization - kJ/mol)',
              false,
            ),
            const SizedBox(height: 24),

            // BUTTONS: Clear All and Calculate
            Row(
              children: [
                // Clear All Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _onClearAllPressed,
                    icon: const Icon(Icons.delete_sweep),
                    label: const Text('CLEAR ALL'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(12),
                      side: BorderSide(color: AppTheme.errorColor),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Calculate Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _calculateBoilingPoint,
                    icon: const Icon(Icons.calculate),
                    label: const Text('CALCULATE'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubstanceDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Substance:',
          style: AppTheme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        DropdownButtonFormField<Substance>(
          decoration: InputDecoration(
            border: Theme.of(context).inputDecorationTheme.border,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            fillColor: AppTheme.surfaceColor,
            filled: true,
          ),
          initialValue: _selectedSubstance,
          isExpanded: true,
          items: _allSubstances.map((Substance substance) {
            return DropdownMenuItem<Substance>(
              value: substance,
              child: Text(
                substance.isCustom
                    ? '⭐ ${substance.name} (Custom)'
                    : substance.name,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.textTheme.bodyMedium,
              ),
            );
          }).toList(),
          onChanged: (Substance? newValue) {
            setState(() {
              _selectedSubstance = newValue;
              if (newValue != null) {
                _updateInputFields(newValue);
              }
            });
          },
        ),
        if (_selectedSubstance != null &&
            (_selectedSubstance!.name == customSubstancePlaceholder.name ||
                _selectedSubstance!.isCustom))
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: TextButton.icon(
              onPressed: () => _showSaveCustomDialog(context),
              icon: const Icon(Icons.save),
              label: const Text('Save these parameters as a Custom Substance'),
            ),
          ),
      ],
    );
  }
}
