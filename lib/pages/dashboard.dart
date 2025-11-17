// lib/components/dashboard/dashboard.dart
import 'package:flutter/material.dart';
import 'dart:async'; // Required for Timer

// --- Internal Color Definitions for Light Theme (Modern Looks) ---
class _DashboardColors {
  // General Background/Text Colors
  static const Color dashboardBackground = Colors.white;
  static const Color textPrimary = Color(0xFF212121); // Dark text
  static const Color textSecondary = Color(0xFF757575); // Muted text
  static const Color textMuted = Color(0xFFBDBDBD); // Lightest text/divider
}
// --------------------------------------------------------

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Data for the carousel
  static const List<String> _imageUrls = [
    'https://crozair.com/wp-content/uploads/2019/02/slide1.jpg', // Placeholder Image 1
    'https://crozair.com/wp-content/uploads/2019/02/slide2.jpg', // Placeholder Image 2
    'https://crozair.com/wp-content/uploads/2019/02/slide3.jpg', // Placeholder Image 3
  ];

  // State variables for the carousel
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;
  double _currentPageOffset = 0.0;

  // --- PROGRESS STATE ---
  Timer? _timer;
  int _progressCounter = 0;
  static const int _progressSteps = 100; // 10 seconds / 0.1 second = 100 steps

  // Calculated property for linear progress (0.0 to 1.0)
  double get _progressValue => _progressCounter / _progressSteps;
  // --------------------------

  @override
  void initState() {
    super.initState();
    // Listen to page changes for scroll position
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPageOffset = _pageController.page!;
        });
      }
    });

    // Initialize auto-play and progress timer
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();

    // Timer ticks 10 times per second (100ms interval)
    _timer = Timer.periodic(const Duration(milliseconds: 100), (Timer timer) {
      if (_pageController.hasClients) {
        setState(() {
          _progressCounter++;

          if (_progressCounter >= _progressSteps) {
            // 10 seconds elapsed: move to next slide
            _progressCounter = 0;
            int nextPage = (_currentPage + 1) % _imageUrls.length;

            _pageController.animateToPage(
              nextPage,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _DashboardColors.dashboardBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0),
                child: _buildHeader(),
              ),

              const SizedBox(height: 16),

              // Carousel with Capsule Progress Indicator
              _buildModernImageCarousel(),

              const SizedBox(height: 32),

              // Other Dashboard Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Other Dashboard Widgets',
                  style: TextStyle(
                    color: _DashboardColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 100),
              Center(
                child: Text(
                  'Add your charts and cards here.',
                  style: TextStyle(color: _DashboardColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Modern Image Carousel with Capsule Progress Indicator
  Widget _buildModernImageCarousel() {
    const double carouselHeight = 160;
    const double capsuleWidth = 32.0;
    const double capsuleHeight = 4.0;
    const double dotSize = 6.0;

    return Column(
      children: [
        // Carousel
        SizedBox(
          height: carouselHeight,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _imageUrls.length,
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
                _progressCounter = 0;
                _startAutoPlay();
              });
            },
            itemBuilder: (context, index) {
              // Scale animation
              final difference = (index - _currentPageOffset).abs();
              const double maxScale = 1.0;
              const double minScale = 0.85;
              final scale = maxScale - difference * (maxScale - minScale);
              final clampedScale = scale.clamp(minScale, maxScale);

              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  return Center(
                    child: Transform.scale(
                      scale: clampedScale,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Container(
                            height: carouselHeight,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromARGB(50, 0, 0, 0),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Image.network(
                              _imageUrls[index],
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (
                                    BuildContext context,
                                    Widget child,
                                    ImageChunkEvent? loadingProgress,
                                  ) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                            : null,
                                      ),
                                    );
                                  },
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                    child: Text(
                                      'Image $index Failed to Load',
                                      style: TextStyle(
                                        color: _DashboardColors.textMuted,
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Capsule Progress Indicators
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _imageUrls.asMap().entries.map((entry) {
            bool isActive = _currentPage == entry.key;

            if (isActive) {
              // Active indicator: Capsule with progress fill
              return Container(
                width: capsuleWidth,
                height: capsuleHeight,
                margin: const EdgeInsets.symmetric(horizontal: 3.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(capsuleHeight / 2),
                  color: _DashboardColors.textPrimary.withValues(alpha: 0.2),
                ),
                child: Stack(
                  children: [
                    // Progress fill
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      curve: Curves.linear,
                      width: capsuleWidth * _progressValue,
                      height: capsuleHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(capsuleHeight / 2),
                        color: _DashboardColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            } else {
              // Inactive indicator: Small dot
              return Container(
                width: dotSize,
                height: dotSize,
                margin: const EdgeInsets.symmetric(horizontal: 3.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _DashboardColors.textPrimary.withValues(alpha: 0.3),
                ),
              );
            }
          }).toList(),
        ),
      ],
    );
  }

  // Header Widget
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
                color: _DashboardColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'ENGINEERING DASHBOARD',
              style: TextStyle(
                color: _DashboardColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Engineering\nControl Center',
          style: TextStyle(
            color: _DashboardColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Monitor and manage your engineering tools',
          style: TextStyle(
            color: _DashboardColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
