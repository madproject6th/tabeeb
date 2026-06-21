import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/appointment_model.dart';

class AppointmentDetailsSheet extends StatelessWidget {
  final AppointmentModel appt;
  const AppointmentDetailsSheet({super.key, required this.appt});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Appointment Details', 
            style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 24),
          _Row(label: 'Doctor', value: appt.doctor.name),
          _Row(label: 'Date', value: appt.date),
          _Row(label: 'Time', value: appt.time),
          _Row(label: 'Type', value: appt.type == 'online' ? 'Online Consultation' : 'In-Person Visit'),
          _Row(label: 'Status', value: appt.status.toUpperCase(), isStatus: true),
          _Row(label: 'Payment', value: 'PKR ${appt.fee}', isPrice: true),
          
          const Divider(height: 32, color: Color(0xFFF1F5F9)),
          
          Text(
            'Symptoms / Concern', 
            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Text(
              appt.symptoms.isNotEmpty ? appt.symptoms : 'No symptoms described.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14, 
                color: Colors.grey[700], 
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0077B6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                'Close', 
                style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label; 
  final String value;
  final bool isPrice;
  final bool isStatus;

  const _Row({
    required this.label, 
    required this.value, 
    this.isPrice = false,
    this.isStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    Color valueColor = const Color(0xFF1E293B);
    if (isPrice) valueColor = const Color(0xFF0077B6);
    if (isStatus) {
      if (value.toLowerCase() == 'upcoming') valueColor = const Color(0xFFD97706);
      if (value.toLowerCase() == 'completed') valueColor = const Color(0xFF059669);
      if (value.toLowerCase() == 'cancelled') valueColor = const Color(0xFFDC2626);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label, 
            style: GoogleFonts.plusJakartaSans(fontSize: 14, color: Colors.grey[500], fontWeight: FontWeight.w600),
          ),
          Text(
            value, 
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14, 
              fontWeight: (isPrice || isStatus) ? FontWeight.w800 : FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
