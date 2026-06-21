import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/app_navigator.dart';
import '../../routes/app_routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _bgController;
  late AnimationController _contentController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  static const _pages = [
    _OnboardingData(
      icon: Icons.search_rounded,
      accentColor: Color(0xFF0077B6),
      gradientColors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
      title: 'Find Your Doctor',
      subtitle:
          'Hundreds of verified specialists across Pakistan — cardiologists, dermatologists, gynecologists and more.',
      tag: 'Trusted Specialists',
    ),
    _OnboardingData(
      icon: Icons.video_call_rounded,
      accentColor: Color(0xFF7C3AED),
      gradientColors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
      title: 'Consult Online',
      subtitle:
          'Get expert medical advice from the comfort of your home. Video and chat consultations available 24/7.',
      tag: 'Available 24/7',
    ),
    _OnboardingData(
      icon: Icons.calendar_month_rounded,
      accentColor: Color(0xFF059669),
      gradientColors: [Color(0xFF059669), Color(0xFF10B981)],
      title: 'Book Appointment',
      subtitle:
          'Schedule in-person or online visits in seconds. Get reminders and manage all your bookings in one place.',
      tag: 'Instant Booking',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnim = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOutCubic,
    ));

    _contentController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _bgController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _contentController.reset();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
      _contentController.forward();
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    AppNavigator.pushReplacementNamed(context, AppRoutes.loginScreen);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width >= 600;
    final isDesktop = size.width >= 900;

    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) {
          setState(() => _currentPage = i);
          _contentController.reset();
          _contentController.forward();
        },
        itemCount: _pages.length,
        itemBuilder: (context, index) {
          final page = _pages[index];
          return isDesktop
              ? _DesktopLayout(
                  page: page,
                  bgController: _bgController,
                  fadeAnim: _fadeAnim,
                  slideAnim: _slideAnim,
                  currentPage: _currentPage,
                  totalPages: _pages.length,
                  onNext: _nextPage,
                  onSkip: _goToLogin,
                  isLast: _currentPage == _pages.length - 1,
                )
              : isTablet
                  ? _TabletLayout(
                      page: page,
                      bgController: _bgController,
                      fadeAnim: _fadeAnim,
                      slideAnim: _slideAnim,
                      currentPage: _currentPage,
                      totalPages: _pages.length,
                      onNext: _nextPage,
                      onSkip: _goToLogin,
                      isLast: _currentPage == _pages.length - 1,
                    )
                  : _MobileLayout(
                      page: page,
                      bgController: _bgController,
                      fadeAnim: _fadeAnim,
                      slideAnim: _slideAnim,
                      currentPage: _currentPage,
                      totalPages: _pages.length,
                      onNext: _nextPage,
                      onSkip: _goToLogin,
                      isLast: _currentPage == _pages.length - 1,
                    );
        },
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final Color accentColor;
  final List<Color> gradientColors;
  final String title;
  final String subtitle;
  final String tag;

  const _OnboardingData({
    required this.icon,
    required this.accentColor,
    required this.gradientColors,
    required this.title,
    required this.subtitle,
    required this.tag,
  });
}

class _AnimatedBackground extends StatelessWidget {
  final _OnboardingData page;
  final AnimationController controller;

  const _AnimatedBackground({required this.page, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: page.gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              top: -60 + (t * 30),
              right: -40 + (t * 20),
              child: _Orb(size: 220, opacity: 0.12, color: Colors.white),
            ),
            Positioned(
              bottom: -80 + (t * 20),
              left: -50,
              child: _Orb(size: 260, opacity: 0.08, color: Colors.white),
            ),
            Positioned(
              top: 200 + (math.sin(t * math.pi) * 15),
              left: -30,
              child: _Orb(size: 140, opacity: 0.07, color: Colors.white),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.06,
                child: CustomPaint(painter: _DotGridPainter()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final double opacity;
  final Color color;
  const _Orb({required this.size, required this.opacity, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _IllustrationCircle extends StatelessWidget {
  final _OnboardingData page;
  final double size;

  const _IllustrationCircle({required this.page, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.15),
      ),
      child: Center(
        child: Container(
          width: size * 0.72,
          height: size * 0.72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          child: Center(
            child: Container(
              width: size * 0.5,
              height: size * 0.5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: Icon(
                page.icon,
                size: size * 0.28,
                color: page.accentColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  final String tag;
  const _TagBadge({required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            tag,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _PageIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _NextButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isLast;

  const _NextButton({required this.onTap, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isLast ? 'Get Started' : 'Next',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0D1B2A),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: Color(0xFF0D1B2A),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SkipButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        'Skip',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: 0.75),
        ),
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  final _OnboardingData page;
  final AnimationController bgController;
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final bool isLast;

  const _MobileLayout({
    required this.page,
    required this.bgController,
    required this.fadeAnim,
    required this.slideAnim,
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
    required this.onSkip,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: _AnimatedBackground(page: page, controller: bgController),
        ),
        SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8, top: 4),
                  child: isLast ? const SizedBox(height: 40) : _SkipButton(onTap: onSkip),
                ),
              ),
              Expanded(
                flex: 5,
                child: Center(
                  child: FadeTransition(opacity: fadeAnim, child: _IllustrationCircle(page: page, size: 220)),
                ),
              ),
              Expanded(
                flex: 6,
                child: FadeTransition(
                  opacity: fadeAnim,
                  child: SlideTransition(
                    position: slideAnim,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TagBadge(tag: page.tag),
                          const SizedBox(height: 24),
                          Text(page.title, style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white, height: 1.2)),
                          const SizedBox(height: 16),
                          Text(page.subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w400, color: Colors.white.withValues(alpha: 0.85), height: 1.65)),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _PageIndicator(current: currentPage, total: totalPages),
                              _NextButton(onTap: onNext, isLast: isLast),
                            ],
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabletLayout extends StatelessWidget {
  final _OnboardingData page;
  final AnimationController bgController;
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final bool isLast;

  const _TabletLayout({
    required this.page,
    required this.bgController,
    required this.fadeAnim,
    required this.slideAnim,
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
    required this.onSkip,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: _AnimatedBackground(page: page, controller: bgController)),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(Icons.local_hospital, color: Colors.white, size: 18)),
                        const SizedBox(width: 10),
                        Text('Tabeeb', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                      ],
                    ),
                    if (!isLast) _SkipButton(onTap: onSkip),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Row(
                    children: [
                      Expanded(child: FadeTransition(opacity: fadeAnim, child: Center(child: _IllustrationCircle(page: page, size: 280)))),
                      const SizedBox(width: 40),
                      Expanded(
                        child: FadeTransition(
                          opacity: fadeAnim,
                          child: SlideTransition(
                            position: slideAnim,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _TagBadge(tag: page.tag),
                                const SizedBox(height: 24),
                                Text(page.title, style: GoogleFonts.plusJakartaSans(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white, height: 1.2)),
                                const SizedBox(height: 20),
                                Text(page.subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white.withValues(alpha: 0.85), height: 1.7)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 28),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_PageIndicator(current: currentPage, total: totalPages), _NextButton(onTap: onNext, isLast: isLast)]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  final _OnboardingData page;
  final AnimationController bgController;
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final bool isLast;

  const _DesktopLayout({
    required this.page,
    required this.bgController,
    required this.fadeAnim,
    required this.slideAnim,
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
    required this.onSkip,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        Positioned.fill(child: _AnimatedBackground(page: page, controller: bgController)),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(Icons.local_hospital, color: Colors.white, size: 20)),
                        const SizedBox(width: 12),
                        Text('Tabeeb', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                      ],
                    ),
                    if (!isLast) _SkipButton(onTap: onSkip),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 64),
                      child: Row(
                        children: [
                          Expanded(child: FadeTransition(opacity: fadeAnim, child: Center(child: _IllustrationCircle(page: page, size: math.min(size.height * 0.55, 360))))),
                          const SizedBox(width: 64),
                          Expanded(
                            child: FadeTransition(
                              opacity: fadeAnim,
                              child: SlideTransition(
                                position: slideAnim,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _TagBadge(tag: page.tag),
                                    const SizedBox(height: 28),
                                    Text(page.title, style: GoogleFonts.plusJakartaSans(fontSize: 52, fontWeight: FontWeight.w800, color: Colors.white, height: 1.15)),
                                    const SizedBox(height: 24),
                                    Text(page.subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.white.withValues(alpha: 0.85), height: 1.75)),
                                    const SizedBox(height: 48),
                                    Row(children: [_PageIndicator(current: currentPage, total: totalPages), const SizedBox(width: 32), _NextButton(onTap: onNext, isLast: isLast)]),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(padding: const EdgeInsets.only(bottom: 24), child: Text('${currentPage + 1} of $totalPages', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white.withValues(alpha: 0.5)))),
            ],
          ),
        ),
      ],
    );
  }
}
