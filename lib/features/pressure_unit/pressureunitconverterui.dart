import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mechanicalengineering/theme/app_theme.dart';
import 'conversion_api_model.dart';

class PressureUnitPage extends StatefulWidget {
  const PressureUnitPage({super.key});

  @override
  State<PressureUnitPage> createState() => _PressureUnitPageState();
}

class _PressureUnitPageState extends State<PressureUnitPage> {
  final PressureConverterService _converterService = PressureConverterService();
  final TextEditingController _fromValueController = TextEditingController();
  final TextEditingController _toValueController = TextEditingController();

  String? _fromUnit = 'torr';
  String? _toUnit = 'mbar';
  bool _isLoading = false;
  bool _isFromInputFocused = false;
  bool _isToInputFocused = false;

  static const List<String> allUnits = [
    "pa",
    "pascal",
    "kilopascal",
    "kpa",
    "bar",
    "psi",
    "ksi",
    "atm",
    "epa",
    "ppa",
    "tpa",
    "gpa",
    "mpa",
    "hpa",
    "dapa",
    "dpa",
    "cpa",
    "mpa_small",
    "µpa",
    "npa",
    "ppa_small",
    "fpa",
    "apa",
    "newton_per_m2",
    "newton_per_cm2",
    "newton_per_mm2",
    "kilonewton_per_m2",
    "millibar",
    "mbar",
    "microbar",
    "dyne_per_cm2",
    "kgf_per_m2",
    "kgf_per_cm2",
    "kgf_per_mm2",
    "gf_per_cm2",
    "ton_short_per_sqft",
    "ton_short_per_sqin",
    "ton_long_per_sqft",
    "ton_long_per_sqin",
    "kip_per_sqin",
    "psf",
    "psi_small",
    "poundal_per_sqft",
    "torr",
    "cmhg",
    "mmhg",
    "inhg",
    "cmh2o",
    "mmh2o",
    "inhaq",
    "ftaq",
    "at",
  ];

  static const Map<String, String> displayUnitMap = {
    "pa": "Pa",
    "pascal": "Pascal",
    "kilopascal": "kPa",
    "kpa": "kPa",
    "bar": "bar",
    "atm": "atm",
    "torr": "Torr",
    "mbar": "mbar",
    "psi": "psi",
    "psf": "psf",
    "inhg": "inHg",
    "mmhg": "mmHg",
    "cmhg": "cmHg",
    "mmh2o": "mmH₂O",
    "cmh2o": "cmH₂O",
    "at": "at",
    "kgf_per_cm2": "kgf/cm²",
    "newton_per_m2": "N/m²",
    "millibar": "mbar",
    "mpa": "MPa",
    "gpa": "GPa",
    "hpa": "hPa",
    "tpa": "TPa",
    "ppa": "PPa",
    "epa": "EPa",
    "dpa": "dPa",
    "cpa": "cPa",
    "dapa": "daPa",
    "mpa_small": "mPa",
    "µpa": "µPa",
    "npa": "nPa",
    "ppa_small": "pPa",
    "fpa": "fPa",
    "apa": "aPa",
    "ksi": "ksi",
    "kip_per_sqin": "kip/in²",
    "ton_short_per_sqft": "ton(short)/ft²",
    "ton_short_per_sqin": "ton(short)/in²",
    "ton_long_per_sqft": "ton(long)/ft²",
    "ton_long_per_sqin": "ton(long)/in²",
    "inhaq": "inH₂O",
    "ftaq": "ftH₂O",
    "newton_per_cm2": "N/cm²",
    "newton_per_mm2": "N/mm²",
    "kilonewton_per_m2": "kN/m²",
    "microbar": "µbar",
    "dyne_per_cm2": "dyne/cm²",
    "kgf_per_m2": "kgf/m²",
    "kgf_per_mm2": "kgf/mm²",
    "gf_per_cm2": "gf/cm²",
    "psi_small": "psi",
    "poundal_per_sqft": "poundal/ft²",
  };

  String displayUnit(String unit) => displayUnitMap[unit] ?? unit;

  Future<void> _convertUnits() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final input = double.tryParse(
      _fromValueController.text.replaceAll(',', '.'),
    );

    if (input == null) {
      setState(() {
        _toValueController.clear();
      });
      return;
    }

    if (_fromUnit == _toUnit) {
      setState(() {
        _toValueController.text = input.toString();
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _converterService.convertPressure(
        value: input,
        unit: _fromUnit!,
        toUnit: _toUnit!,
      );

      double? convertedValue;
      if (response.containsKey('result')) {
        convertedValue = (response['result'] as num).toDouble();
      } else if (response.containsKey('converted_value')) {
        convertedValue = (response['converted_value'] as num).toDouble();
      }

      if (convertedValue == null) {
        _showError('Conversion failed. Check API response.');
        setState(() {
          _toValueController.clear();
        });
      } else {
        setState(() {
          _toValueController.text = formatResult(convertedValue!);
        });
      }
    } catch (e) {
      _showError('Error during API call: ${e.toString()}');
      setState(() {
        _toValueController.clear();
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _convertFromToUnit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final input = double.tryParse(_toValueController.text.replaceAll(',', '.'));

    if (input == null) {
      setState(() {
        _fromValueController.clear();
      });
      return;
    }

    if (_fromUnit == _toUnit) {
      setState(() {
        _fromValueController.text = input.toString();
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _converterService.convertPressure(
        value: input,
        unit: _toUnit!,
        toUnit: _fromUnit!,
      );

      double? convertedValue;
      if (response.containsKey('result')) {
        convertedValue = (response['result'] as num).toDouble();
      } else if (response.containsKey('converted_value')) {
        convertedValue = (response['converted_value'] as num).toDouble();
      }

      if (convertedValue == null) {
        _showError('Conversion failed. Check API response.');
        setState(() {
          _fromValueController.clear();
        });
      } else {
        setState(() {
          _fromValueController.text = formatResult(convertedValue!);
        });
      }
    } catch (e) {
      _showError('Error during API call: ${e.toString()}');
      setState(() {
        _fromValueController.clear();
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;

      final tempController = _fromValueController.text;
      _fromValueController.text = _toValueController.text;
      _toValueController.text = tempController;
    });
  }

  static String formatResult(double result) {
    if (result == 0) return '0.0';
    if (result.abs() < 0.0001) {
      return result.toStringAsExponential(6);
    } else if (result.abs() < 1) {
      return result
          .toStringAsFixed(6)
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '.0');
    } else if (result.abs() < 10) {
      return result
          .toStringAsFixed(4)
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '.0');
    } else if (result.abs() < 100) {
      return result
          .toStringAsFixed(3)
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '.0');
    } else {
      return result
          .toStringAsFixed(2)
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '.0');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _fromValueController.dispose();
    _toValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textOnPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pressure Unit Converter',
          style: TextStyle(
            color: AppTheme.textOnPrimaryColor,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        centerTitle: true,
        // shape: const RoundedRectangleBorder(
        //   borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        // ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Main Card
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(25), // 10% opacity
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildUnitSelectionRow(),
                    const SizedBox(height: 32),
                    _buildCalculateButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.speed,
            size: 32,
            color: AppTheme.textOnPrimaryColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            'Pressure Unit Conversion',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimaryColor,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitSelectionRow() {
    return Column(
      children: [
        // From Unit Row
        _buildUnitRow(
          _fromUnit,
          'From Unit',
          (val) => setState(() => _fromUnit = val),
          _fromValueController,
          isFromUnit: true,
        ),

        // Swap Button
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: InkWell(
            onTap: _swapUnits,
            borderRadius: BorderRadius.circular(25),
            child: Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withAlpha(102), // 40% opacity
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.swap_vert_rounded,
                color: AppTheme.textOnPrimaryColor,
                size: 28,
              ),
            ),
          ),
        ),

        // To Unit Row
        _buildUnitRow(
          _toUnit,
          'To Unit',
          (val) => setState(() => _toUnit = val),
          _toValueController,
          isFromUnit: false,
        ),
      ],
    );
  }

  Widget _buildUnitRow(
    String? unit,
    String label,
    ValueChanged<String?> onChanged,
    TextEditingController controller, {
    bool isFromUnit = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ),
        Row(
          children: [
            // Value Input Field
            Expanded(
              flex: 3,
              child: FocusScope(
                child: Focus(
                  onFocusChange: (hasFocus) {
                    setState(() {
                      if (isFromUnit) {
                        _isFromInputFocused = hasFocus;
                      } else {
                        _isToInputFocused = hasFocus;
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            (isFromUnit
                                ? _isFromInputFocused
                                : _isToInputFocused)
                            ? AppTheme.primaryColor
                            : AppTheme.dividerColor,
                        width:
                            (isFromUnit
                                ? _isFromInputFocused
                                : _isToInputFocused)
                            ? 2.5
                            : 2,
                      ),
                      boxShadow:
                          (isFromUnit ? _isFromInputFocused : _isToInputFocused)
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryColor.withAlpha(
                                  25,
                                ), // 10% opacity
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : [],
                    ),
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      textAlign: TextAlign.left,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^-?[0-9]*\.?[0-9]*'),
                        ),
                      ],
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimaryColor,
                        letterSpacing: -0.5,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textTertiaryColor,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        border: InputBorder.none,
                        suffixIcon: controller.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: AppTheme.textTertiaryColor,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    controller.clear();
                                    if (isFromUnit) {
                                      _toValueController.clear();
                                    } else {
                                      _fromValueController.clear();
                                    }
                                  });
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) {
                        setState(() {});
                        if (val.isNotEmpty && !_isLoading) {
                          if (isFromUnit) {
                            _convertUnits();
                          } else {
                            _convertFromToUnit();
                          }
                        } else {
                          if (isFromUnit) {
                            _toValueController.clear();
                          } else {
                            _fromValueController.clear();
                          }
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Unit Dropdown
            Expanded(
              flex: 2,
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.dividerColor, width: 2),
                ),
                child: DropdownButton<String>(
                  value: unit,
                  isExpanded: true,
                  underline: const SizedBox(),
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: AppTheme.textPrimaryColor,
                  ),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryColor,
                  ),
                  onChanged: onChanged,
                  items: allUnits
                      .map(
                        (u) => DropdownMenuItem(
                          value: u,
                          child: Text(
                            displayUnit(u),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimaryColor,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalculateButton() {
    final bool isEnabled =
        (_fromValueController.text.isNotEmpty ||
            _toValueController.text.isNotEmpty) &&
        !_isLoading;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isEnabled
            ? LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  AppTheme.textTertiaryColor.withAlpha(127), // 50% opacity
                  AppTheme.textTertiaryColor.withAlpha(76), // 30% opacity
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withAlpha(102), // 40% opacity
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: ElevatedButton(
        onPressed: isEnabled ? _convertUnits : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: AppTheme.textOnPrimaryColor,
                  strokeWidth: 3,
                ),
              )
            : AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  color: isEnabled
                      ? AppTheme.textOnPrimaryColor
                      : AppTheme.textOnPrimaryColor.withAlpha(
                          178,
                        ), // 70% opacity
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
                child: const Text('CALCULATE'),
              ),
      ),
    );
  }
}
