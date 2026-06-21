import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';


class HealthTip {
  final String title;
  final String shortTip;
  final String details;
  final IconData icon;

  const HealthTip({
    required this.title,
    required this.shortTip,
    required this.details,
    required this.icon,
  });
}

class HomeConsultNowWidget extends StatefulWidget {
  final Function(String, {String? type}) onDoctorTap;
  const HomeConsultNowWidget({super.key, required this.onDoctorTap});

  @override
  State<HomeConsultNowWidget> createState() => _HomeConsultNowWidgetState();
}

class _HomeConsultNowWidgetState extends State<HomeConsultNowWidget> {
  int _currentTipIndex = 0;
  final Map<int, bool> _savedTips = {};
  late SharedPreferences _prefs;
  bool _isPrefsInitialized = false;

  final List<HealthTip> _tips = const [
    HealthTip(
      title: 'Importance of Hydration',
      shortTip: 'Drink 8 glasses of\nwater daily for health',
      icon: Icons.water_drop_rounded,
      details: 'Drinking at least 8 glasses of water daily is essential for your body to function properly. It helps with:\n\n'
          '• Maintaining energy levels\n'
          '• Improving brain function\n'
          '• Regulating body temperature\n'
          '• Aiding digestion and detoxification\n\n'
          'Stay hydrated to keep your skin glowing and your immune system strong!',
    ),
    HealthTip(
      title: 'The Power of Sound Sleep',
      shortTip: 'Sleep 7-8 hours\ntonight for sharp mind',
      icon: Icons.bedtime_rounded,
      details: 'Quality sleep is just as important as diet and exercise. It allows your body and mind to recharge, leaving you refreshed and alert when you wake up. Healthy sleep helps with:\n\n'
          '• Boosting immune health\n'
          '• Enhancing focus and concentration\n'
          '• Reducing stress and improving mood\n'
          '• Supporting heart and muscle recovery',
    ),
    HealthTip(
      title: 'Daily Active Stretching',
      shortTip: 'Stretch for 5-10 mins\nto boost flexibility',
      icon: Icons.accessibility_new_rounded,
      details: 'Daily stretching helps keep your muscles strong, healthy, and flexible. Stretching helps with:\n\n'
          '• Improving posture\n'
          '• Reducing muscle tension and soreness\n'
          '• Enhancing blood circulation\n'
          '• Preventing joint stiffness and injury\n\n'
          'Take a 5-minute break every hour to stretch your neck, back, and shoulders!',
    ),
    HealthTip(
      title: 'The Power of Green Diet',
      shortTip: 'Include colorful\nvegetables in your meal',
      icon: Icons.restaurant_menu_rounded,
      details: 'Eating a diet rich in vegetables and fruits can lower blood pressure, reduce the risk of heart disease and stroke, prevent some types of cancer, and lower risk of eye and digestive problems. It aids with:\n\n'
          '• Boosting natural metabolism\n'
          '• Feeding healthy gut microbiome\n'
          '• Strengthening cellular defense\n'
          '• Keeping you feel full and satisfied longer',
    ),
    HealthTip(
      title: 'Daily Walking Habit',
      shortTip: 'Walk 10,000 steps\ntoday to boost heart',
      icon: Icons.directions_walk_rounded,
      details: 'A simple brisk walk for 30 minutes every day can improve your physical and mental health. Walking regularly helps with:\n\n'
          '• Supporting cardiovascular fitness\n'
          '• Building bone strength and burning fat\n'
          '• Promoting positive endorphins and reducing anxiety\n'
          '• Enhancing deep lung capacity',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Rotate tip dynamically based on the day of the month
    _currentTipIndex = DateTime.now().day % _tips.length;
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _isPrefsInitialized = true;

    // Load saved tips list
    final List<String>? savedList = _prefs.getStringList('saved_tips');
    if (savedList != null) {
      for (final idStr in savedList) {
        final id = int.tryParse(idStr);
        if (id != null) {
          _savedTips[id] = true;
        }
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _toggleSaveTip(int index) async {
    if (!_isPrefsInitialized) return;

    setState(() {
      final isSaved = _savedTips[index] ?? false;
      _savedTips[index] = !isSaved;
    });

    final List<String> savedList = _savedTips.entries
        .where((e) => e.value)
        .map((e) => e.key.toString())
        .toList();

    await _prefs.setStringList('saved_tips', savedList);

    final bool isNowSaved = _savedTips[index] ?? false;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isNowSaved ? 'Tip bookmarked successfully! 📥' : 'Tip removed from bookmarks.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          backgroundColor: isNowSaved ? const Color(0xFF2D9E6B) : const Color(0xFF475569),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _cycleTip() {
    setState(() {
      _currentTipIndex = (_currentTipIndex + 1) % _tips.length;
    });
  }

  void _shareTip(HealthTip tip) {
    final text = '🌟 Healthy Tip of the Day from Tabeeb 🌟\n\n'
        '📌 Title: ${tip.title}\n'
        '💡 Advice: ${tip.shortTip.replaceAll('\n', ' ')}\n\n'
        '📘 Details:\n${tip.details}\n\n'
        'Download Tabeeb to stay healthy! 🌱';
        
    Clipboard.setData(ClipboardData(text: text));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.share_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              'Tip copied to clipboard! Share it with friends. 🌟',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0077B6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showTipDetail(BuildContext context, HealthTip tip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final isSaved = _savedTips[_currentTipIndex] ?? false;

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Top Icon, Saved Bookmark and Close Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0077B6).withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(tip.icon, color: const Color(0xFF0077B6), size: 28),
                    ),
                    Row(
                      children: [
                        // Bookmark Toggle Button inside Bottom Sheet
                        IconButton(
                          onPressed: () async {
                            await _toggleSaveTip(_currentTipIndex);
                            setSheetState(() {});
                          },
                          icon: Icon(
                            isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                            color: const Color(0xFF0077B6),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 20),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Space for a clean look
                const SizedBox(height: 8),
                
                // Title
                Text(
                  tip.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Expanded details scrollable content
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.35),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Text(
                      tip.details,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        height: 1.6,
                        color: const Color(0xFF475569),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                
                // Premium Full-Width Share Button Row
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0077B6),
                          foregroundColor: Colors.white,
                          shadowColor: const Color(0x330077B6),
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () => _shareTip(tip),
                        icon: const Icon(Icons.share_rounded, size: 20),
                        label: Text(
                          'Share this Tip',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTip = _tips[_currentTipIndex];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00B4D8), Color(0xFF0077B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0077B6).withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Background Decorative Circles (ambient glow bubbles)
            Positioned(
              right: -30,
              top: -50,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -60,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              right: 15,
              bottom: 10,
              child: Icon(
                Icons.lightbulb_outline_rounded,
                color: Colors.white.withOpacity(0.12),
                size: 130,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'TIP OF THE DAY',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _cycleTip,
                        icon: const Icon(
                          Icons.sync_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Next Tip',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    currentTip.shortTip,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => _showTipDetail(context, currentTip),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        'Read More',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF0077B6),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
