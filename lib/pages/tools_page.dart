import 'package:flutter/material.dart';
import 'package:mechanicalengineering/features/altimeter_tools/altimeter_page.dart';
import 'package:mechanicalengineering/features/barometric_leg_tools/barometric_calculator_ui.dart';
import 'package:mechanicalengineering/features/pressure_unit/pressureunitconverterui.dart';
import 'package:mechanicalengineering/features/vacuum_tools/vaccumunitpage.dart';

// --------------------
// Replacement Color Constants
// --------------------
const Color _scaffoldBackground = Color(0xFFF7F9FA); // Very light gray
const Color _textPrimary = Color(0xFF212121); // Dark Gray
const Color _textSecondary = Color(0xFF616161); // Medium Gray
const Color _textMuted = Color(0xFFBDBDBD); // Light Gray

// Modern Accent Colors (More vibrant)
const Color _redAccent = Color(0xFFFF5252);
const Color _purpleAccent = Color(0xFF7C4DFF);
const Color _blueAccent = Color(0xFF448AFF);
const Color _orangeAccent = Color(0xFFFF9800);

// Modern READY Badge Colors
const Color _readyText = Color(0xFF00C853); // Vibrant green
const Color _readyBackground = Color(0xFFE8F5E9);
const Color _readyBorder = Color(0xFFB9F6CA);

/// --------------------
/// Tools Page Root - Modern Minimal View
/// --------------------
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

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

          // Tool Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _toolItems.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio:
                  0.95, // FIX: Reduced from 1.2 to give more vertical space
            ),
            itemBuilder: (context, index) {
              final item = _toolItems[index];
              return _ToolCard(
                title: item.title,
                subtitle: item.subtitle,
                icon: item.icon,
                accentColor: item.accentColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => item.page),
                  );
                },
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
              'ENGINEERING TOOLS',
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
          'Professional\nEngineering Toolkit',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Advanced tools and converters for engineering professionals',
          style: TextStyle(
            color: _textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

/// --------------------
/// Tool Item Model
/// --------------------
class _ToolItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget page;

  const _ToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.page,
  });
}

/// --------------------
/// Available Tools
/// --------------------
final List<_ToolItem> _toolItems = [
  _ToolItem(
    title: 'Altimeter',
    subtitle: 'Elevation & Atmospheric Pressure',
    icon: Icons.terrain_rounded,
    accentColor: _blueAccent,
    page: const AltimeterPage(),
  ),
  _ToolItem(
    title: 'Vacuum Converter',
    subtitle: 'Vacuum Pressure Units',
    icon: Icons.compress_rounded,
    accentColor: _redAccent,
    page: const VacuumUnitPage(),
  ),
  _ToolItem(
    title: 'Pressure Converter',
    subtitle: 'Engineering Pressure Units',
    icon: Icons.speed_rounded,
    accentColor: _purpleAccent,
    page: const PressureUnitPage(),
  ),
  _ToolItem(
    title: 'Barometric Leg',
    subtitle: 'Fluid Column Height Calculator',
    icon: Icons.water_damage_rounded,
    accentColor: _orangeAccent,
    page: const BarometricCalculator(),
  ),
];

/// --------------------
/// Tool Card Widget - Ultra Modern Design (Fixed Overflow)
/// --------------------
class _ToolCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _ToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<_ToolCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? widget.accentColor.withValues(alpha: 0.3)
                  : Colors.grey.shade100,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? widget.accentColor.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: _isHovered ? 20 : 12,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          transform: _isHovered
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
                    mainAxisSize:
                        MainAxisSize.min, // FIX: Use minimum space needed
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
                      // Subtitle - FIX: Made flexible
                      Flexible(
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

                      const SizedBox(
                        height: 12,
                      ), // Spacing before bottom section
                      // Bottom section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Modern READY badge with dot indicator
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _readyBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _readyBorder, width: 1),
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

                          // Arrow icon
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: widget.accentColor.withValues(alpha: 0.12),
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
