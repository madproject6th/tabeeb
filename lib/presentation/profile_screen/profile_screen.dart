import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../services/theme_service.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_image_widget.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  const ProfileScreen({super.key, this.onMenuTap});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _firebaseUser;
  bool _pushNotifications = false;
  bool _emailReminders = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _firebaseUser = FirebaseAuth.instance.currentUser;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final uid = _firebaseUser?.uid ?? 'guest';
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotifications = prefs.getBool('notifications_enabled_$uid') ?? false;
      _emailReminders = prefs.getBool('email_reminders_$uid') ?? false;
    });
  }

  String get _displayName => _firebaseUser?.displayName ?? 'User';
  String get _displayEmail => _firebaseUser?.email ?? 'No email linked';
  String get _initials => _displayName.isNotEmpty ? _displayName[0].toUpperCase() : 'U';

  Future<void> _pickAndSaveImage(ImageSource source) async {
    if (_firebaseUser == null) return;
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source, imageQuality: 35, maxWidth: 400, maxHeight: 400);
      if (image == null) return;

      setState(() => _isUploading = true);
      final bytes = await image.readAsBytes();
      final String base64Image = base64Encode(bytes);
      
      await FirebaseFirestore.instance.collection('users').doc(_firebaseUser!.uid).update({'imageUrl': base64Image});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture updated!'), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update image: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 24),
            Text('Change Profile Photo', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            _buildPickerTile(Icons.camera_alt_rounded, 'Take a Photo', () => _pickAndSaveImage(ImageSource.camera)),
            _buildPickerTile(Icons.photo_library_rounded, 'Choose from Gallery', () => _pickAndSaveImage(ImageSource.gallery)),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerTile(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF0077B6), size: 20)),
      title: Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: () { Navigator.pop(context); onTap(); },
    );
  }

  void _showChangePasswordDialog() {
    final TextEditingController currentPassController = TextEditingController();
    final TextEditingController newPassController = TextEditingController();
    final TextEditingController confirmPassController = TextEditingController();
    bool isLoading = false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Change Password', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPassController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Current Password'),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: newPassController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'New Password', hintText: 'Min 6 characters'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v.length < 6) return 'At least 6 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: confirmPassController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Confirm New Password'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v != newPassController.text) return 'Passwords do not match';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: isLoading ? null : () async {
                if (!formKey.currentState!.validate()) return;
                final currentPass = currentPassController.text.trim();
                final newPass = newPassController.text.trim();
                setDialogState(() => isLoading = true);
                try {
                  AuthCredential credential = EmailAuthProvider.credential(email: _firebaseUser!.email!, password: currentPass);
                  await _firebaseUser?.reauthenticateWithCredential(credential);
                  await _firebaseUser?.updatePassword(newPass);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated successfully!'), backgroundColor: Colors.green));
                  }
                } on FirebaseAuthException catch (e) {
                  String msg = 'Failed to update password';
                  if (e.code == 'wrong-password') msg = 'Incorrect current password';
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
                } finally {
                  if (context.mounted) setDialogState(() => isLoading = false);
                }
              },
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0077B6)),
              child: isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpSupportSheet() {
    final TextEditingController ticketController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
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
                  'How do I book an appointment?',
                  'Choose a doctor from the home screen, select "Online Consultation" or "Clinic Visit", choose your preferred date & time slot, fill in patient information, and tap confirm!',
                ),
                _buildPremiumFaqTile(
                  'How can I cancel or reschedule?',
                  'You can cancel or reschedule any appointment up to 2 hours before the session. Simply navigate to the "Appointments" tab and tap the cancel/reschedule option.',
                ),
                _buildPremiumFaqTile(
                  'What is the refund policy?',
                  'If you cancel an appointment outside the 2-hour window or if a doctor misses a consultation, a 100% refund is automatically processed to your account within 24 hours.',
                ),
                _buildPremiumFaqTile(
                  'How do I join a video consultation?',
                  'At the scheduled session time, navigate to the Chat screen, enter the active doctor room, and tap the Video Camera icon at the top right of the composer.',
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
                  () => _copyToClipboard('zainn3291@gmail.com', 'Support email copied! ✉️'),
                ),
                const SizedBox(height: 8),
                _buildInteractiveContactRow(
                  Icons.phone_rounded,
                  '+92 316 7269697',
                  'Tap to copy phone number',
                  () => _copyToClipboard('+92 316 7269697', 'Support phone number copied! 📞'),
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
                  key: formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: ticketController,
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
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setSheetState(() => isSubmitting = true);
                                  // Simulate network latency
                                  await Future.delayed(const Duration(milliseconds: 1200));
                                  if (mounted) {
                                    setSheetState(() => isSubmitting = false);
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
                          child: isSubmitting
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
        ),
      ),
    );
  }

  void _showPrivacyPolicySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
                      child: const Icon(Icons.shield_outlined, color: Color(0xFF0077B6), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Privacy Policy',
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
            
            // Scrollable Content
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildPolicySection(
                      '1. Information We Collect',
                      'We collect personal details such as your full name, email address, phone number, and profile picture to maintain your active account. We also securely collect medical appointment logs and consultation descriptors that you provide in booking panels to facilitate care.',
                    ),
                    _buildPolicySection(
                      '2. How We Use Your Data',
                      'Your data is exclusively utilized to connect you with your chosen medical professionals, confirm and log appointments, and manage notification reminders. Under no circumstances do we share clinical records or personal metrics with advertising boards.',
                    ),
                    _buildPolicySection(
                      '3. Medical Record Security',
                      'Any health records, diagnostic files, and private descriptions are fully protected with industry-standard cryptographic keys. Only the doctors you book appointments with can view details within the bounds of consultation limits.',
                    ),
                    _buildPolicySection(
                      '4. Data Deletion Rights',
                      'You retain absolute authority over your medical history. You can request deletion of account logs, diagnostic attachments, and past logs by sending a direct ticket to support at any time.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      final fullText = 'TABEEB PRIVACY POLICY\n\n'
                          '1. Information We Collect\nWe collect personal details such as your full name, email address, phone number, and profile picture to maintain your active account.\n\n'
                          '2. How We Use Your Data\nYour data is exclusively utilized to connect you with your chosen medical professionals, confirm and log appointments.\n\n'
                          '3. Medical Record Security\nAny health records, diagnostic files, and private descriptions are fully protected with industry-standard cryptographic keys.\n\n'
                          '4. Data Deletion Rights\nYou retain absolute authority over your medical history.';
                      _copyToClipboard(fullText, 'Privacy policy text copied! 📄');
                    },
                    icon: const Icon(Icons.copy_all_rounded, color: Color(0xFF64748B), size: 18),
                    label: Text(
                      'Copy Policy',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF475569),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0077B6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'I Agree & Close',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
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

  Widget _buildPolicySection(String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: const Color(0xFF475569),
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text, String message) {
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

  @override
  Widget build(BuildContext context) {
    final uid = _firebaseUser?.uid ?? '';
    final themeService = ThemeService();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, userSnapshot) {
          final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
          final String? imageUrl = userData?['imageUrl'];
          return StreamBuilder<List<AppointmentModel>>(
            stream: AppointmentService().getAppointmentsStream(uid),
            builder: (context, snapshot) {
              final appointments = snapshot.data ?? [];
              final upcoming = appointments.where((a) => a.status == 'upcoming' || a.status == 'accepted').length;
              final completed = appointments.where((a) => a.status == 'completed').length;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(imageUrl),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                      child: Row(
                        children: [
                          _buildStatCard(Icons.calendar_today_rounded, '${appointments.length}', 'Total Visits', const Color(0xFFE0F2FE), const Color(0xFF0077B6), onTap: () {}),
                          const SizedBox(width: 12),
                          _buildStatCard(Icons.wb_sunny_rounded, '$upcoming', 'Upcoming', const Color(0xFFD1F5E5), const Color(0xFF2D9E6B), onTap: () {}),
                          const SizedBox(width: 12),
                          _buildStatCard(Icons.check_circle_rounded, '$completed', 'Completed', const Color(0xFFF5F3FF), const Color(0xFF7C3AED), onTap: () {}),
                        ],
                      ),
                    ),

                    _buildSectionTitle('Account Information'),
                    _buildContainer([
                      _buildProfileRow(Icons.person_outline_rounded, 'Full Name', userData?['name'] ?? _displayName),
                    ], onTap: () {}),
                    _buildContainer([
                      _buildProfileRow(Icons.mail_outline_rounded, 'Email', userData?['email'] ?? _displayEmail, iconColor: const Color(0xFF0077B6)),
                    ], onTap: () {}),

                    _buildSectionTitle('Preferences'),
                    _buildContainer([
                      ListenableBuilder(
                        listenable: themeService,
                        builder: (context, _) {
                          return _buildToggleRow(
                            Icons.dark_mode_outlined, 
                            'Dark Mode', 
                            'Switch to dark theme', 
                            themeService.isDarkMode, 
                            (v) => themeService.toggleTheme(v)
                          );
                        },
                      ),
                    ]),

                    _buildSectionTitle('Notifications'),
                    _buildContainer([
                      _buildToggleRow(Icons.notifications_none_rounded, 'Push Notifications', 'Appointment reminders & updates', _pushNotifications, (v) => _updateSetting('notifications_enabled', v)),
                    ]),
                    _buildContainer([
                      _buildToggleRow(Icons.mail_outline_rounded, 'Email Reminders', 'Get reminders 24 hrs before', _emailReminders, (v) => _updateSetting('email_reminders', v)),
                    ]),

                    _buildSectionTitle('Account'),
                    _buildContainer([
                      _buildActionRow(Icons.lock_outline_rounded, 'Change Password', onTap: _showChangePasswordDialog),
                    ]),
                    _buildContainer([
                      _buildActionRow(Icons.help_outline_rounded, 'Help & Support', onTap: _showHelpSupportSheet),
                    ]),
                    _buildContainer([
                      _buildActionRow(Icons.shield_outlined, 'Privacy Policy', onTap: _showPrivacyPolicySheet),
                    ]),

                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity, height: 54,
                        child: OutlinedButton(
                          onPressed: _showLogoutDialog,
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFDC2626), width: 1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.logout_rounded, color: Color(0xFFDC2626), size: 18), const SizedBox(width: 8), Text('Log Out', style: GoogleFonts.plusJakartaSans(color: const Color(0xFFDC2626), fontSize: 16, fontWeight: FontWeight.w700))]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(child: Text('Tabeeb v1.0.0', style: GoogleFonts.plusJakartaSans(color: Colors.grey[400], fontSize: 13, fontWeight: FontWeight.w500))),
                    const SizedBox(height: 100),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader(String? imageUrl) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF00B4D8), Color(0xFF0077B6)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.vertical(bottom: Radius.circular(32))),
      child: Row(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: _isUploading ? null : _showImageOptions,
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                  child: ClipOval(child: CustomImageWidget(imageUrl: imageUrl, fit: BoxFit.cover, width: 80, height: 80, placeholder: Center(child: Text(_initials, style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white))))),
                ),
              ),
              if (_isUploading) Positioned.fill(child: Container(decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle), child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))),
              Positioned(bottom: 0, right: 0, child: GestureDetector(onTap: _isUploading ? null : _showImageOptions, child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.camera_alt_rounded, size: 14, color: Color(0xFF0077B6))))),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_displayName, style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white), overflow: TextOverflow.ellipsis), Text(_displayEmail, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)])),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String value, String label, Color bg, Color iconColor, {VoidCallback? onTap}) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A1628),
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 16), child: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF64748B))));

  Widget _buildContainer(List<Widget> children, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value, {Color? iconColor}) {
    return Padding(padding: const EdgeInsets.all(16), child: Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: iconColor ?? const Color(0xFF0077B6), size: 20)), const SizedBox(width: 16), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w600)), const SizedBox(height: 2), Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color))])]));
  }

  Widget _buildToggleRow(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(padding: const EdgeInsets.all(16), child: Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF0077B6), size: 20)), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color)), const SizedBox(height: 2), Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500))])), Switch(value: value, onChanged: onChanged, activeThumbColor: const Color(0xFF0077B6))]));
  }

  Widget _buildActionRow(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF0077B6), size: 20)), 
      title: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20), 
      onTap: onTap, 
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _showLogoutDialog() {
    showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Log Out'), content: const Text('Are you sure you want to log out?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), TextButton(onPressed: () async { await FirebaseAuth.instance.signOut(); if (mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.loginScreen, (r) => false); }, child: const Text('Log Out', style: TextStyle(color: Colors.red)))]));
  }

  Future<void> _updateSetting(String key, bool value) async {
    final uid = _firebaseUser?.uid ?? 'guest';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${key}_$uid', value);
    _loadSettings();
  }
}
