import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/doctor_model.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_image_widget.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DoctorModel? _doctor;
  String _selectedSlot = '';
  int _selectedDateIndex = 0;
  String _appointmentType = 'online';
  bool _isConfirming = false;
  
  late List<DateTime> _generatedDates;

  @override
  void initState() {
    super.initState();
    _generatedDates = List.generate(7, (index) => DateTime.now().add(Duration(days: index)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_doctor == null) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final doctorId = args?['doctorId'] as String? ?? '';
      
      if (doctorId.isNotEmpty) {
        FirebaseFirestore.instance.collection('doctors').doc(doctorId).get().then((doc) {
          if (doc.exists && mounted) {
            final docData = DoctorModel.fromMap(doc.data() as Map<String, dynamic>);
            setState(() {
              _doctor = docData;
              if (!docData.isAvailableOnline && docData.isAvailableInPerson) {
                _appointmentType = 'inperson';
              } else {
                _appointmentType = 'online';
              }
            });
          }
        });
      }
    }
  }

  String _getDayName(DateTime date) {
    if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(DateTime.now())) {
      return 'Today';
    }
    return DateFormat('E').format(date);
  }

  void _confirmBooking() async {
    if (_selectedSlot.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a time slot')));
      return;
    }
    
    final selectedDate = _generatedDates[_selectedDateIndex];
    
    Navigator.pushNamed(
      context, 
      AppRoutes.patientInfoScreen,
      arguments: {
        'doctor': _doctor!,
        'date': DateFormat('d MMM yyyy').format(selectedDate),
        'time': _selectedSlot,
        'type': _appointmentType,
        'fee': _appointmentType == 'online' ? _doctor!.onlineFee : _doctor!.inPersonFee,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_doctor == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    final selectedDate = _generatedDates[_selectedDateIndex];
    final fullDayName = DateFormat('EEEE').format(selectedDate);
    final dayTiming = _doctor!.schedule[fullDayName] ?? 'Closed';
    final daySlots = _doctor!.slots[fullDayName] ?? [];
    final isDayClosed = dayTiming.toLowerCase() == 'closed' || daySlots.isEmpty;
    final currentFee = _appointmentType == 'online' ? _doctor!.onlineFee : _doctor!.inPersonFee;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B), size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Book Appointment', 
          style: GoogleFonts.plusJakartaSans(color: const Color(0xFF0F172A), fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Doctor Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CustomImageWidget(imageUrl: _doctor!.imageUrl, width: 70, height: 70, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_doctor!.name, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0D1B2A))),
                        Text(_doctor!.specialization, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF0077B6), fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(child: Text(_doctor!.hospital, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.grey))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text('${_doctor!.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text('${_doctor!.experienceYears} yrs exp', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            Text('Appointment Type', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_doctor!.isAvailableOnline)
                  _buildTypeCard(
                    icon: Icons.videocam_rounded,
                    title: 'Online',
                    subtitle: 'Video Consultation',
                    price: 'PKR ${_doctor!.onlineFee}',
                    isSelected: _appointmentType == 'online',
                    onTap: () => setState(() => _appointmentType = 'online'),
                  ),
                if (_doctor!.isAvailableOnline && _doctor!.isAvailableInPerson) const SizedBox(width: 16),
                if (_doctor!.isAvailableInPerson)
                  _buildTypeCard(
                    icon: Icons.local_hospital_rounded,
                    title: 'In-Person',
                    subtitle: 'Clinic Visit',
                    price: 'PKR ${_doctor!.inPersonFee}',
                    isSelected: _appointmentType == 'inperson',
                    onTap: () => setState(() => _appointmentType = 'inperson'),
                  ),
              ],
            ),

            const SizedBox(height: 32),
            Text('Select Date', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: List.generate(_generatedDates.length, (index) => _buildDateCard(index)),
              ),
            ),

            const SizedBox(height: 24),
            // Daily Timing
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: (isDayClosed ? Colors.red : const Color(0xFF0077B6)).withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(isDayClosed ? Icons.event_busy_rounded : Icons.access_time_filled_rounded, 
                      color: isDayClosed ? Colors.red : const Color(0xFF0077B6), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$fullDayName Timing', 
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(dayTiming, 
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18, 
                            fontWeight: FontWeight.w800, 
                            color: isDayClosed ? Colors.red : const Color(0xFF0A1628)
                          )),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            if (!isDayClosed) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Select Time Slot', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('${daySlots.length} available', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF059669), fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.8,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: daySlots.length,
                itemBuilder: (context, index) {
                  final slot = daySlots[index];
                  final isSelected = _selectedSlot == slot;

                  return GestureDetector(
                    onTap: () => setState(() => _selectedSlot = slot),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF0077B6) : const Color(0xFFE2E8F0),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.access_time_rounded, 
                            size: 16, color: isSelected ? const Color(0xFF0077B6) : Colors.grey),
                          const SizedBox(width: 8),
                          Text(slot, style: GoogleFonts.plusJakartaSans(
                            fontSize: 14, 
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? const Color(0xFF0077B6) : const Color(0xFF0A1628),
                          )),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ] else 
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(daySlots.isEmpty ? 'No slots available for this day.' : 'Doctor is not available on this day.',
                    style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: FilledButton(
            onPressed: (_isConfirming || isDayClosed || _selectedSlot.isEmpty) ? null : _confirmBooking,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0077B6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isConfirming 
              ? const CircularProgressIndicator(color: Colors.white)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Book Appointment — PKR $currentFee',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard({required IconData icon, required String title, required String subtitle, required String price, required bool isSelected, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? const Color(0xFF0077B6) : const Color(0xFFE2E8F0), width: isSelected ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: const Color(0xFF0077B6), size: 20),
                  ),
                  if (isSelected) const Icon(Icons.check_circle_rounded, color: Color(0xFF0077B6), size: 20),
                ],
              ),
              const SizedBox(height: 16),
              Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 15)),
              Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              Text(price, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16, color: const Color(0xFF0077B6))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateCard(int index) {
    final date = _generatedDates[index];
    final isSelected = _selectedDateIndex == index;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedDateIndex = index;
        _selectedSlot = ''; // Reset slot when date changes
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 76,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0077B6) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [if (isSelected) BoxShadow(color: const Color(0xFF0077B6).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
          border: Border.all(color: isSelected ? const Color(0xFF0077B6) : const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(_getDayName(date), style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? Colors.white70 : Colors.grey)),
            const SizedBox(height: 6),
            Text(DateFormat('d').format(date), style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : const Color(0xFF0A1628))),
            const SizedBox(height: 2),
            Text(DateFormat('MMM').format(date), style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? Colors.white70 : Colors.grey)),
          ],
        ),
      ),
    );
  }
}
