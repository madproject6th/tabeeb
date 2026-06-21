import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeSpecialtiesWidget extends StatelessWidget {
  final String selectedSpecialty;
  final Function(String) onSpecialtySelected;

  const HomeSpecialtiesWidget({
    super.key,
    required this.selectedSpecialty,
    required this.onSpecialtySelected,
  });

  @override
  Widget build(BuildContext context) {
    final specialties = [
      {'name': 'All',           'icon': Icons.grid_view_rounded,        'color': const Color(0xFF0077B6)},
      {'name': 'Cardiologist',  'icon': Icons.favorite_rounded,         'color': const Color(0xFFDC2626)},
      {'name': 'Dermatologist', 'icon': Icons.eco_rounded,              'color': const Color(0xFF059669)},
      {'name': 'ENT Specialist','icon': Icons.hearing_rounded,          'color': const Color(0xFF7C3AED)},
      {'name': 'Pediatrician',  'icon': Icons.child_care_rounded,       'color': const Color(0xFFD97706)},
      {'name': 'Neurologist',   'icon': Icons.psychology_rounded,       'color': const Color(0xFF0891B2)},
      {'name': 'Orthopedic',    'icon': Icons.accessibility_new_rounded,'color': const Color(0xFFDB2777)},
      {'name': 'Dentist',       'icon': Icons.medical_services_rounded, 'color': const Color(0xFF16A34A)},
      {'name': 'Psychiatrist',  'icon': Icons.self_improvement_rounded, 'color': const Color(0xFF9333EA)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Specializations',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Text(
                '${specialties.length - 1} categories',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0077B6),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 108,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: specialties.length,
            itemBuilder: (context, index) {
              final s = specialties[index];
              final isSelected = s['name'] == selectedSpecialty;
              final color = s['color'] as Color;

              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: GestureDetector(
                  onTap: () => onSpecialtySelected(s['name'] as String),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? LinearGradient(
                                  colors: [color, color.withValues(alpha: 0.75)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: isSelected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: isSelected ? 0.3 : 0.06),
                              blurRadius: isSelected ? 14 : 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: isSelected
                                ? color
                                : const Color(0xFFE2E8F0),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          s['icon'] as IconData,
                          size: 26,
                          color: isSelected ? Colors.white : color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 68,
                        child: Text(
                          s['name'] as String,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? color : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
