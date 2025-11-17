// lib/utils/calculator_page.dart
import 'package:flutter/material.dart';
import 'package:mechanicalengineering/features/boiling_point_calculator/boiling_point_calculator_screen.dart';
import 'package:mechanicalengineering/features/vacuum_evacuation/vacuum_evacuation_calculator_widget.dart';

// --------------------
// Replacement Color Constants
// --------------------
const Color _scaffoldBackground = Color(0xFFF7F9FA); // Very light gray
const Color _textPrimary = Color(0xFF212121); // Dark Gray
const Color _textSecondary = Color(0xFF616161); // Medium Gray
const Color _textMuted = Color(0xFFBDBDBD); // Light Gray
const Color _snackbarBackground = Colors.white;

// Modern Accent Colors (More vibrant)
const Color _redAccent = Color(0xFFFF5252); // Vibrant red
const Color _purpleAccent = Color(0xFF7C4DFF); // Vibrant purple
const Color _blueAccent = Color(0xFF448AFF); // Vibrant blue

// Modern READY Badge Colors
const Color _readyText = Color(0xFF00C853); // Vibrant green
const Color _readyBackground = Color(0xFFE8F5E9);
const Color _readyBorder = Color(0xFFB9F6CA);

/// --------------------
/// Calculator Page Root
/// --------------------
class CalculatorPage extends StatelessWidget {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBackground,
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 24),

          // Calculator Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _calculatorItems.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio:
                  0.95, // FIX: Reduced from 1.2 to give more vertical space
            ),
            itemBuilder: (context, index) {
              final item = _calculatorItems[index];
              return _CalculatorCard(
                title: item.title,
                subtitle: item.subtitle,
                icon: item.icon,
                accentColor: item.accentColor,
                onTap: item.onTap != null
                    ? () => item.onTap!(context)
                    : () => _showComingSoonSnackbar(context, item.title),
                isComingSoon: item.isComingSoon,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: _textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'ENGINEERING CALCULATORS',
              style: TextStyle(
                color: _textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Professional\nCalculation Tools',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Advanced calculators for engineering professionals',
          style: TextStyle(
            color: _textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  void _showComingSoonSnackbar(BuildContext context, String calculatorName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$calculatorName - Coming Soon!'),
        duration: const Duration(seconds: 2),
        backgroundColor: _snackbarBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// --------------------
/// Calculator Item Model
/// --------------------
class _CalculatorItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool isComingSoon;
  final void Function(BuildContext context)? onTap;

  const _CalculatorItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.isComingSoon = false,
    this.onTap,
  });
}

/// --------------------
/// Available Calculators
/// --------------------
final List<_CalculatorItem> _calculatorItems = [
  _CalculatorItem(
    title: 'Boiling Point',
    subtitle: 'Calculate at different pressures',
    icon: Icons.thermostat_rounded,
    accentColor: _redAccent,
    onTap: (context) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const BoilingPointCalculatorScreen(),
        ),
      );
    },
  ),

  _CalculatorItem(
    title: 'Vacuum Evacuation',
    subtitle: 'Time to reach target vacuum',
    icon: Icons.timer_rounded,
    accentColor: _purpleAccent,
    onTap: (context) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const VacuumEvacuationCalculatorWidget(),
        ),
      );
    },
  ),

  // _CalculatorItem(
  //   title: 'Flow Rate',
  //   subtitle: 'Pipe friction & flow rate',
  //   icon: Icons.waves_rounded,
  //   accentColor: _blueAccent,
  //   isComingSoon: true,
  // ),
];

/// --------------------
/// Calculator Card Widget - Ultra Modern Design (Fixed Overflow)
/// --------------------
class _CalculatorCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;
  final bool isComingSoon;

  const _CalculatorCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
    this.isComingSoon = false,
  });

  @override
  State<_CalculatorCard> createState() => _CalculatorCardState();
}

class _CalculatorCardState extends State<_CalculatorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.isComingSoon
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.isComingSoon ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered && !widget.isComingSoon
                  ? widget.accentColor.withValues(alpha: 0.3)
                  : Colors.grey.shade100,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered && !widget.isComingSoon
                    ? widget.accentColor.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: _isHovered ? 20 : 12,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          transform: _isHovered && !widget.isComingSoon
              ? Matrix4.translationValues(0, -4, 0)
              : Matrix4.identity(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Gradient Background Accent
                Positioned(
                  top: -20,
                  right: -20,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          widget.accentColor.withValues(alpha: 0.08),
                          widget.accentColor.withValues(alpha: 0.02),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // Content - FIX: Added Flexible layout
                Padding(
                  padding: const EdgeInsets.all(16.0), // Reduced from 20.0
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // NOTE: Removed mainAxisSize.min to allow Spacer to work
                    children: [
                      // Modern Icon with gradient background
                      Container(
                        padding: const EdgeInsets.all(12), // Reduced from 14
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.accentColor.withValues(alpha: 0.15),
                              widget.accentColor.withValues(alpha: 0.08),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          widget.icon,
                          color: widget.accentColor,
                          size: 26, // Reduced from 28
                        ),
                      ),

                      const SizedBox(height: 12), // Reduced from 16
                      // Title
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 16, // Reduced from 17
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4), // Reduced from 6
                      // Subtitle
                      Flexible(
                        // FIX: Made subtitle flexible
                        child: Text(
                          widget.subtitle,
                          style: const TextStyle(
                            color: _textSecondary,
                            fontSize: 12, // Reduced from 13
                            fontWeight: FontWeight.w400,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const Spacer(), // Use Spacer to push the final row to the bottom
                      // Bottom section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (widget.isComingSoon)
                            // Coming Soon Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Coming Soon',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            )
                          else
                            // READY Badge (Aligned with Arrow)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _readyBackground,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _readyBorder,
                                  width: 1,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Dot Indicator
                                  Padding(
                                    padding: EdgeInsets.only(right: 5.0),
                                    child: Icon(
                                      Icons.circle,
                                      color: _readyText,
                                      size: 5,
                                    ),
                                  ),
                                  Text(
                                    'READY',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: _readyText,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (!widget.isComingSoon)
                            // Arrow Icon
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: widget.accentColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: widget.accentColor,
                                size: 16,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
