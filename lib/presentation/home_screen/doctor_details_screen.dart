import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/doctor_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_image_widget.dart';

class DoctorDetailsScreen extends StatefulWidget {
  const DoctorDetailsScreen({super.key});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  String _selectedType = 'online';

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final doctorId = args?['doctorId'] as String? ?? '';
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B), size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('doctors').doc(doctorId).get(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();
            final doctor = DoctorModel.fromMap(snapshot.data!.data() as Map<String, dynamic>);
            return Text(
              doctor.name,
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            );
          }
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF0077B6), size: 24),
            onPressed: () async {
              final currentUser = FirebaseAuth.instance.currentUser;
              if (currentUser == null) return;

              final docSnap = await FirebaseFirestore.instance.collection('doctors').doc(doctorId).get();
              if (!docSnap.exists) return;
              final doctor = DoctorModel.fromMap(docSnap.data() as Map<String, dynamic>);

              final patientSnap = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
              final patientName = patientSnap.data()?['name'] ?? currentUser.displayName ?? 'Patient';

              final chatRoomId = '${currentUser.uid}_${doctor.id}';

              if (mounted) {
                Navigator.pushNamed(
                  context,
                  AppRoutes.chatDetailScreen,
                  arguments: {
                    'chatRoomId': chatRoomId,
                    'recipientId': doctor.id,
                    'recipientName': doctor.name,
                    'recipientImageUrl': doctor.imageUrl,
                    'patientId': currentUser.uid,
                    'doctorId': doctor.id,
                    'patientName': patientName,
                    'doctorName': doctor.name,
                    'patientImageUrl': '',
                    'doctorImageUrl': doctor.imageUrl,
                  },
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('doctors').doc(doctorId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final doctorData = snapshot.data?.data() as Map<String, dynamic>?;
          if (doctorData == null) return const Center(child: Text('Doctor not found'));
          
          final doctor = DoctorModel.fromMap(doctorData);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0077B6).withValues(alpha: 0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFFDDEDF5),
                        width: 4,
                      ),
                    ),
                    child: ClipOval(
                      child: CustomImageWidget(
                        imageUrl: doctor.imageUrl,
                        width: 142, height: 142,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  doctor.name, 
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28, 
                    fontWeight: FontWeight.w800, 
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  doctor.specialization, 
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18, 
                    color: const Color(0xFF0077B6), 
                    fontWeight: FontWeight.w800,
                  ),
                ),
                
                const SizedBox(height: 28),
                _buildInfoRow(Icons.local_hospital_rounded, doctor.hospital),
                const SizedBox(height: 12),
                _buildInfoRow(Icons.work_history_rounded, '${doctor.experienceYears} Years Experience'),

                const SizedBox(height: 32),
                Text(
                  'About', 
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20, 
                    fontWeight: FontWeight.w800, 
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  doctor.about.isNotEmpty ? doctor.about : 'No additional information provided.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15, 
                    color: const Color(0xFF5A7A8C), 
                    height: 1.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 32),

                Row(
                  children: [
                    _buildPricingCard(
                      icon: Icons.videocam_rounded,
                      label: 'Online',
                      price: 'PKR ${doctor.onlineFee}',
                      isSelected: _selectedType == 'online',
                      onTap: () => setState(() => _selectedType = 'online'),
                    ),
                    const SizedBox(width: 16),
                    _buildPricingCard(
                      icon: Icons.home_rounded,
                      label: 'In-Person',
                      price: 'PKR ${doctor.inPersonFee}',
                      isSelected: _selectedType == 'inperson',
                      onTap: () => setState(() => _selectedType = 'inperson'),
                    ),
                  ],
                ),
                const SizedBox(height: 120),
              ],
            ),
          );
        },
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFDDEDF5), width: 1.5)),
          boxShadow: [
            BoxShadow(
              color: Color(0x080077B6),
              blurRadius: 10,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: () => Navigator.pushNamed(
              context, 
              AppRoutes.bookingScreen, 
              arguments: {'doctorId': doctorId, 'appointmentType': _selectedType}
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0077B6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text(
              'Book Appointment', 
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16, 
                fontWeight: FontWeight.w800, 
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDDEDF5),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white, 
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFDDEDF5),
                width: 1,
              ),
            ),
            child: Icon(icon, color: const Color(0xFF0077B6), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text, 
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14, 
                color: const Color(0xFF0D1B2A), 
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard({
    required IconData icon, 
    required String label, 
    required String price, 
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF0F7FF) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: isSelected 
                    ? const Color(0xFF0077B6).withValues(alpha: 0.08) 
                    : const Color(0xFF0077B6).withValues(alpha: 0.02),
                blurRadius: isSelected ? 16 : 8,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: isSelected ? const Color(0xFF0077B6) : const Color(0xFFDDEDF5),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0077B6) : const Color(0xFFF0F7FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon, 
                  color: isSelected ? Colors.white : const Color(0xFF0077B6), 
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label, 
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, 
                  fontWeight: FontWeight.w800, 
                  color: isSelected ? const Color(0xFF0077B6) : const Color(0xFF5A7A8C),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                price, 
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15, 
                  fontWeight: FontWeight.w800, 
                  color: const Color(0xFF0D1B2A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
