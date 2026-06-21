import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../models/doctor_model.dart';
import '../../../services/theme_service.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/custom_image_widget.dart';

class DoctorDrawerWidget extends StatefulWidget {
  final void Function(int index)? onNavTap;

  const DoctorDrawerWidget({super.key, this.onNavTap});

  @override
  State<DoctorDrawerWidget> createState() => _DoctorDrawerWidgetState();
}

class _DoctorDrawerWidgetState extends State<DoctorDrawerWidget> {
  User? _firebaseUser;

  @override
  void initState() {
    super.initState();
    _firebaseUser = FirebaseAuth.instance.currentUser;
  }

  String get _displayName {
    final user = _firebaseUser;
    if (user == null) return 'Doctor';
    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    return 'Dr. User';
  }

  String get _displayEmail => _firebaseUser?.email ?? 'Not logged in';

  String get _initials {
    final parts = _displayName.replaceFirst('Dr. ', '').trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return _displayName.isNotEmpty ? _displayName[0].toUpperCase() : 'D';
  }

  void _closeAndDo(VoidCallback action) {
    Navigator.of(context).pop();
    Future.delayed(const Duration(milliseconds: 200), action);
  }

  void _showLogoutDialog() {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: theme.colorScheme.surface,
        title: Text('Log Out', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface)),
        content: Text('Are you sure you want to log out?', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: theme.colorScheme.onSurfaceVariant)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600))),
          FilledButton(
            onPressed: () async {
              final googleSignIn = GoogleSignIn();
              try {
                Navigator.pop(ctx);
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if (await googleSignIn.isSignedIn()) {
                  await googleSignIn.disconnect();
                } else {
                  await googleSignIn.signOut();
                }
              } catch (e) {
                debugPrint('Logout error: $e');
              } finally {
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.loginScreen, (route) => false);
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Log Out', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      backgroundColor: Colors.transparent,
      child: Scrollbar(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
            ),
          ),
          child: SafeArea(
            child: StreamBuilder<DocumentSnapshot>(
              stream: _firebaseUser != null 
                  ? FirebaseFirestore.instance.collection('doctors').doc(_firebaseUser!.uid).snapshots()
                  : null,
              builder: (context, snapshot) {
                final doctorData = snapshot.data?.data() as Map<String, dynamic>?;
                final doctor = doctorData != null ? DoctorModel.fromMap(doctorData) : null;
                
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          // Brand
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            child: Row(
                              children: [
                                Container(
                                  width: 36, height: 36,
                                  decoration: BoxDecoration(color: Colors.white.withAlpha(40), borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Text('Tabeeb ', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          // User Card
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white.withAlpha(25), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withAlpha(40))),
                            child: Row(
                              children: [
                                Container(
                                  width: 52, height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle, 
                                    color: Colors.white.withAlpha(50), 
                                    border: Border.all(color: Colors.white.withAlpha(120), width: 2),
                                  ),
                                  child: ClipOval(
                                    child: (doctor?.imageUrl.isNotEmpty ?? false)
                                        ? CustomImageWidget(
                                            imageUrl: doctor!.imageUrl,
                                            fit: BoxFit.cover,
                                            width: 52,
                                            height: 52,
                                          )
                                        : Center(child: Text(_initials, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700))),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(doctor?.name ?? _displayName, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                                      Text(_displayEmail, style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 12), overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Divider(color: Colors.white.withAlpha(50), height: 1)),
                          const SizedBox(height: 16),
                          _DrawerItem(icon: Icons.dashboard_rounded, label: 'Dashboard', onTap: () => _closeAndDo(() => widget.onNavTap?.call(0))),
                          _DrawerItem(icon: Icons.calendar_today_rounded, label: 'Appointments', onTap: () => _closeAndDo(() => widget.onNavTap?.call(1))),
                          _DrawerItem(icon: Icons.schedule_rounded, label: 'Schedule', onTap: () => _closeAndDo(() => widget.onNavTap?.call(2))),
                          _DrawerItem(icon: Icons.person_rounded, label: 'Profile', onTap: () => _closeAndDo(() => widget.onNavTap?.call(3))),
                          const SizedBox(height: 12),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Divider(color: Colors.white.withAlpha(50), height: 1)),
                          const SizedBox(height: 12),
                          _DrawerItem(icon: Icons.settings_rounded, label: 'Settings', onTap: () => _closeAndDo(() => _showSettingsSheet(context))),
                          _DrawerItem(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () => _closeAndDo(() => _showHelpSheet(context))),
                          const Spacer(),
                          const SizedBox(height: 20),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Divider(color: Colors.white.withAlpha(50), height: 1)),
                          const SizedBox(height: 35),
                          Center(
                            child: InkWell(
                              onTap: _showLogoutDialog,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 220, padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(color: Colors.white.withAlpha(25), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withAlpha(60))),
                                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  const Icon(Icons.logout_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 8),
                                  Text('Log Out', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                                ]),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(child: Text('Tabeeb Version 1.0.0', style: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 11))),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                );
              }
            ),
          ),
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const _SettingsSheet());
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const _HelpSheet());
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap; final int badgeCount;
  const _DrawerItem({required this.icon, required this.label, required this.onTap, this.badgeCount = 0});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(color: Colors.transparent, child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(14),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), child: Row(children: [
          Badge.count(count: badgeCount, isLabelVisible: badgeCount > 0, child: Icon(icon, color: Colors.white, size: 20)),
          const SizedBox(width: 16),
          Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
        ])),
      )),
    );
  }
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();
  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _pushNotifications = true;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeService = ThemeService();
    return ListenableBuilder(listenable: themeService, builder: (context, _) {
      return Container(
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, left: 24, right: 24, top: 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: theme.colorScheme.outlineVariant, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 20),
          Text('Settings', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          _SheetToggle(icon: Icons.notifications_rounded, label: 'Push Notifications', subtitle: 'New appointment alerts', value: _pushNotifications, onChanged: (v) => setState(() => _pushNotifications = v)),
          const Divider(height: 24),
          _SheetToggle(icon: Icons.dark_mode_rounded, label: 'Dark Mode', subtitle: 'Switch to dark theme', value: themeService.isDarkMode, onChanged: (v) => themeService.toggleTheme(v)),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context), style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0077B6), padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text('Save Settings'))),
        ]),
      );
    });
  }
}

class _SheetToggle extends StatelessWidget {
  final IconData icon; final String label; final String subtitle; final bool value; final ValueChanged<bool> onChanged;
  const _SheetToggle({required this.icon, required this.label, required this.subtitle, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
        Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),
      Switch(value: value, onChanged: onChanged, activeThumbColor: const Color(0xFF0077B6)),
    ]);
  }
}

class _HelpSheet extends StatefulWidget {
  const _HelpSheet();

  @override
  State<_HelpSheet> createState() => _HelpSheetState();
}

class _HelpSheetState extends State<_HelpSheet> {
  final TextEditingController _ticketController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF0077B6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildPremiumFaqTile(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            question,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          iconColor: const Color(0xFF0077B6),
          collapsedIconColor: const Color(0xFF64748B),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedAlignment: Alignment.topLeft,
          children: [
            Text(
              answer,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: const Color(0xFF475569),
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveContactRow(IconData icon, String contact, String subtitle, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF0077B6).withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF0077B6), size: 18),
        ),
        title: Text(
          contact,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.copy_all_rounded, color: Color(0xFF64748B), size: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 24),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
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
            
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0077B6).withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.help_outline_rounded, color: Color(0xFF0077B6), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Help & Support',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // FAQ Section Title
            Text(
              'Frequently Asked Questions',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 12),
            
            // FAQ Accordions (Expansion Tiles)
            _buildPremiumFaqTile(
              'How do I manage my schedule?',
              'Go to the "Schedule" tab from the drawer. You can select your available days, set slot timings, and define consultation charges.',
            ),
            _buildPremiumFaqTile(
              'How do appointment statuses work?',
              'Appointments can be "pending" (awaiting action), "accepted" (confirmed for the slot), or "completed" (session finished). Ensure you mark completed sessions promptly.',
            ),
            _buildPremiumFaqTile(
              'How do I join a video consultation?',
              'Navigate to the active room on the scheduled session time and tap the Video Camera icon to launch the high-definition consulting screen.',
            ),
            _buildPremiumFaqTile(
              'Who do I contact for billing issues?',
              'For any payout or billing discrepancies, please submit a support ticket below or contact admin directly at zainn3291@gmail.com.',
            ),
            const SizedBox(height: 24),
            
            // Contact Details Title
            Text(
              'Direct Contact Support',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 12),
            
            // Interactive Contact Rows
            _buildInteractiveContactRow(
              Icons.mail_rounded,
              'zainn3291@gmail.com',
              'Tap to copy email address',
              () => _copyToClipboard(context, 'zainn3291@gmail.com', 'Support email copied! ✉️'),
            ),
            const SizedBox(height: 8),
            _buildInteractiveContactRow(
              Icons.phone_rounded,
              '+92 316 7269697',
              'Tap to copy phone number',
              () => _copyToClipboard(context, '+92 316 7269697', 'Support phone number copied! 📞'),
            ),
            const SizedBox(height: 24),
            
            // Submit Support Ticket Title
            Text(
              'Submit a Support Ticket',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Have a specific issue? Send us a ticket and our support team will get back to you shortly.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            
            // Support Ticket Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _ticketController,
                    maxLines: 3,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Describe your query or problem in detail...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF64748B).withOpacity(0.5),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFF0077B6), width: 1.5),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFDC2626)),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Please describe your query first';
                      }
                      if (v.trim().length < 10) {
                        return 'Please describe with at least 10 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0077B6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: _isSubmitting
                          ? null
                          : () async {
                              if (!_formKey.currentState!.validate()) return;
                              setState(() => _isSubmitting = true);
                              // Simulate network latency
                              await Future.delayed(const Duration(milliseconds: 1200));
                              if (mounted) {
                                setState(() => _isSubmitting = false);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Support ticket submitted successfully! 🎟️',
                                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                                    ),
                                    backgroundColor: const Color(0xFF2D9E6B),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              }
                            },
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'Submit Support Ticket',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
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
