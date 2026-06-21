import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../routes/app_navigator.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _splashDuration = Duration(seconds: 6);

  // Main content animation
  late AnimationController _mainController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _taglineFade;
  late Animation<double> _badgesFade;
  late Animation<Offset> _badgesSlide;

  // Pulsing ring on logo
  late AnimationController _pulseController;
  late Animation<double> _pulseScale;
  late Animation<double> _pulseOpacity;

  // Progress bar
  late AnimationController _progressController;
  late Animation<double> _progressValue;

  // Floating particles
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _setupMainAnimations();
    _setupPulse();
    _setupProgress();
    _setupParticles();
    _mainController.forward();
    
    // Check user login status after splash duration
    _initAuth();
  }

  Future<void> _initAuth() async {
    // Wait for the full splash duration (6 seconds) to ensure all animations play
    await Future.delayed(_splashDuration);
    
    if (!mounted) return;

    // Check currentUser first
    User? user = FirebaseAuth.instance.currentUser;
    
    // Fallback: Sometimes it takes an extra moment to restore the session from local storage
    if (user == null) {
      try {
        user = await FirebaseAuth.instance.authStateChanges().first.timeout(
          const Duration(milliseconds: 500),
          onTimeout: () => null,
        );
      } catch (_) {
        user = null;
      }
    }
    
    if (user != null) {
      // User is logged in, check role from Firestore
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        final role = doc.exists ? (doc.data()?['role'] ?? 'patient') : 'patient';
        
        if (!mounted) return;
        if (role == 'doctor') {
          AppNavigator.pushReplacementNamed(context, AppRoutes.doctorMainScreen);
        } else {
          AppNavigator.pushReplacementNamed(context, AppRoutes.homeScreen);
        }
      } catch (e) {
        // If Firestore fails, default to Patient Home
        if (mounted) AppNavigator.pushReplacementNamed(context, AppRoutes.homeScreen);
      }
    } else {
      // User is not logged in, go to Onboarding
      AppNavigator.pushReplacementNamed(context, AppRoutes.onboardingScreen);
    }
  }

  void _setupMainAnimations() {
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    );

    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );
    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.35, 0.65, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.35, 0.65, curve: Curves.easeOut),
      ),
    );
    _taglineFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.55, 0.8, curve: Curves.easeOut),
      ),
    );
    _badgesFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );
    _badgesSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  void _setupPulse() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat();
    _pulseScale = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.5, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  void _setupProgress() {
    _progressController = AnimationController(
      duration: _splashDuration,
      vsync: this,
    )..forward();
    _progressValue = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );
  }

  void _setupParticles() {
    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
  }


  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width >= 600;
    final isDesktop = size.width >= 900;

    // Responsive sizing
    final logoBoxSize = isDesktop ? 110.0 : isTablet ? 96.0 : 82.0;
    final logoIconSize = isDesktop ? 52.0 : isTablet ? 44.0 : 38.0;
    final appNameSize = isDesktop ? 56.0 : isTablet ? 48.0 : 40.0;
    final taglineSize = isDesktop ? 16.0 : isTablet ? 15.0 : 13.0;
    final badgeFontSize = isDesktop ? 13.0 : 12.0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A1628), Color(0xFF0D2B4E), Color(0xFF0A3D6B)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            const Center(child: Text('LOADING TABEEB...', style: TextStyle(color: Colors.white24, fontSize: 10))),
            // Floating particles
            AnimatedBuilder(
              animation: _particleController,
              builder: (_, __) => CustomPaint(
                size: size,
                painter: _ParticlePainter(_particleController.value),
              ),
            ),

            // Glow blobs
            Positioned(
              top: -size.height * 0.12,
              right: -size.width * 0.15,
              child: _GlowBlob(
                diameter: size.width * 0.75,
                color: const Color(0xFF0077B6).withValues(alpha: 0.22),
              ),
            ),
            Positioned(
              bottom: -size.height * 0.15,
              left: -size.width * 0.1,
              child: _GlowBlob(
                diameter: size.width * 0.6,
                color: const Color(0xFF00B4D8).withValues(alpha: 0.14),
              ),
            ),

            // Main content — centered
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo with pulse ring
                  AnimatedBuilder(
                    animation: Listenable.merge(
                        [_pulseController, _mainController]),
                    builder: (_, __) {
                      return FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: SizedBox(
                            width: logoBoxSize * 2,
                            height: logoBoxSize * 2,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Pulse ring
                                Transform.scale(
                                  scale: _pulseScale.value,
                                  child: Container(
                                    width: logoBoxSize,
                                    height: logoBoxSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF00B4D8)
                                            .withValues(
                                            alpha: _pulseOpacity.value),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                                // Logo box
                                Container(
                                  width: logoBoxSize,
                                  height: logoBoxSize,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF0077B6),
                                        Color(0xFF00B4D8),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(
                                        logoBoxSize * 0.28),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0077B6)
                                            .withValues(alpha: 0.5),
                                        blurRadius: 32,
                                        offset: const Offset(0, 12),
                                      ),
                                      BoxShadow(
                                        color: const Color(0xFF00B4D8)
                                            .withValues(alpha: 0.25),
                                        blurRadius: 60,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/app_icon.png',
                                      height: logoIconSize,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 40),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: isDesktop ? 28 : 22),

                  // App name
                  FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Text(
                        'Tabeeb',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: appNameSize,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Tagline
                  FadeTransition(
                    opacity: _taglineFade,
                    child: Text(
                      'Your Trusted Health Partner',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: taglineSize,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.55),
                        letterSpacing: 1.8,
                      ),
                    ),
                  ),

                  SizedBox(height: isDesktop ? 36 : 28),

                  // Feature badges
                  FadeTransition(
                    opacity: _badgesFade,
                    child: SlideTransition(
                      position: _badgesSlide,
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          _FeatureBadge(
                            icon: Icons.verified_user_rounded,
                            label: 'Verified Doctors',
                            fontSize: badgeFontSize,
                          ),
                          _FeatureBadge(
                            icon: Icons.video_call_rounded,
                            label: 'Online Consult',
                            fontSize: badgeFontSize,
                          ),
                          _FeatureBadge(
                            icon: Icons.schedule_rounded,
                            label: 'Book Instantly',
                            fontSize: badgeFontSize,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom progress bar + version
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? size.width * 0.35 : isTablet ? size.width * 0.2 : 40,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated progress bar
                      AnimatedBuilder(
                        animation: _progressValue,
                        builder: (_, __) => ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _progressValue.value,
                            backgroundColor:
                            Colors.white.withValues(alpha: 0.1),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF00B4D8),
                            ),
                            minHeight: 3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'v1.0.0',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.3),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Feature Badge ────────────────────────────────────────────
class _FeatureBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final double fontSize;

  const _FeatureBadge({
    required this.icon,
    required this.label,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF00B4D8), size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: fontSize,
              color: Colors.white.withValues(alpha: 0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Glow Blob ────────────────────────────────────────────────
class _GlowBlob extends StatelessWidget {
  final double diameter;
  final Color color;
  const _GlowBlob({required this.diameter, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

// ── Floating Particles Painter ───────────────────────────────
class _ParticlePainter extends CustomPainter {
  final double progress;
  static final List<_Particle> _particles = List.generate(18, (i) {
    final rng = math.Random(i * 13);
    return _Particle(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      radius: rng.nextDouble() * 2.5 + 0.8,
      speed: rng.nextDouble() * 0.12 + 0.04,
      phase: rng.nextDouble(),
    );
  });

  const _ParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in _particles) {
      final t = (progress + p.phase) % 1.0;
      final y = (p.y - t * p.speed) % 1.0;
      final opacity = (math.sin(t * math.pi) * 0.5).clamp(0.0, 0.5);
      paint.color = const Color(0xFF00B4D8).withValues(alpha: opacity);
      canvas.drawCircle(
        Offset(p.x * size.width, y * size.height),
        p.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}

class _Particle {
  final double x, y, radius, speed, phase;
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
  });
}
