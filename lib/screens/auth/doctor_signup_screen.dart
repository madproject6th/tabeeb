import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/app_navigator.dart';
import '../../routes/app_routes.dart';

class DoctorSignupScreen extends StatefulWidget {
  const DoctorSignupScreen({super.key});

  @override
  State<DoctorSignupScreen> createState() => _DoctorSignupScreenState();
}

class _DoctorSignupScreenState extends State<DoctorSignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  
  // Basic Auth
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // Professional Details
  final _specializationController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _experienceController = TextEditingController();
  final _feeOnlineController = TextEditingController();
  final _feeInPersonController = TextEditingController();

  bool _obscurePass = true;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _specializationController.dispose();
    _hospitalController.dispose();
    _experienceController.dispose();
    _feeOnlineController.dispose();
    _feeInPersonController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onSignupPressed() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final uid = userCredential.user!.uid;
      await userCredential.user?.updateDisplayName(_nameController.text.trim());

      // 1. Create entry in 'users' collection for role-based login
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': 'doctor',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 2. Create entry in 'doctors' collection for public profile
      await FirebaseFirestore.instance.collection('doctors').doc(uid).set({
        'id': uid,
        'name': 'Dr. ${_nameController.text.trim()}',
        'specialization': _specializationController.text.trim(),
        'hospital': _hospitalController.text.trim(),
        'experienceYears': int.tryParse(_experienceController.text.trim()) ?? 0,
        'onlineFee': int.tryParse(_feeOnlineController.text.trim()) ?? 0,
        'inPersonFee': int.tryParse(_feeInPersonController.text.trim()) ?? 0,
        'rating': 5.0,
        'reviewCount': 0,
        'about': 'Professional medical specialist.',
        'imageUrl': '',
        'availableSlots': ['09:00 AM', '10:00 AM', '11:00 AM', '02:00 PM', '03:00 PM'],
        'isAvailableOnline': true,
        'education': 'MBBS, Specialization',
      });

      if (!mounted) return;
      setState(() => _isLoading = false);

      _showSuccessSnack();
      AppNavigator.pushNamedAndRemoveUntil(context, AppRoutes.loginScreen);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }
  }

  void _showSuccessSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Doctor profile created successfully!', style: GoogleFonts.plusJakartaSans(color: Colors.white)),
        backgroundColor: const Color(0xFF2D9E6B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A1628), Color(0xFF0D2B4E)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 32),
                    _buildForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text('Doctor Registration', style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 8),
        Text('Join our network of medical professionals', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: Colors.white60)),
      ],
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Account Details'),
            _buildField(controller: _nameController, hint: 'Full Name', icon: Icons.person_outline),
            _buildField(controller: _emailController, hint: 'Email', icon: Icons.email_outlined, type: TextInputType.emailAddress),
            _buildField(controller: _passwordController, hint: 'Password', icon: Icons.lock_outline, obscure: _obscurePass),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Professional Profile'),
            _buildField(controller: _specializationController, hint: 'Specialization (e.g. Cardiologist)', icon: Icons.medical_services_outlined),
            _buildField(controller: _hospitalController, hint: 'Hospital / Clinic Name', icon: Icons.local_hospital_outlined),
            _buildField(controller: _experienceController, hint: 'Years of Experience', icon: Icons.work_outline, type: TextInputType.number),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Consultation Fees (PKR)'),
            Row(
              children: [
                Expanded(child: _buildField(controller: _feeOnlineController, hint: 'Online Fee', icon: Icons.video_call_outlined, type: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(controller: _feeInPersonController, hint: 'In-Person Fee', icon: Icons.home_repair_service_outlined, type: TextInputType.number)),
              ],
            ),
            
            const SizedBox(height: 32),
            _buildSubmitButton(),
            const SizedBox(height: 20),
            _buildLoginLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 4),
    child: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF00B4D8), letterSpacing: 1)),
  );

  Widget _buildField({required TextEditingController controller, required String hint, required IconData icon, bool obscure = false, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller, obscureText: obscure, keyboardType: type,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: Colors.white24),
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          filled: true, fillColor: Colors.white.withValues(alpha: 0.03),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white10)),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity, height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _onSignupPressed,
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0077B6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : Text('Register as Doctor', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: RichText(
          text: TextSpan(
            text: 'Already have an account? ',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
            children: [TextSpan(text: 'Login', style: TextStyle(color: const Color(0xFF00B4D8), fontWeight: FontWeight.bold))],
          ),
        ),
      ),
    );
  }
}
