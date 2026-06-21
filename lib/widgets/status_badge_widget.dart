import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppointmentStatus {
  available,
  booked,
  confirmed,
  completed,
  cancelled,
  online,
  inPerson,
}

class StatusBadgeWidget extends StatelessWidget {
  final dynamic status; // Supports String or AppointmentStatus
  final bool compact;

  const StatusBadgeWidget({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final AppointmentStatus enumStatus = _getEnumStatus(status);
    final config = _getConfig(enumStatus);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: config.dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            config.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: config.textColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  AppointmentStatus _getEnumStatus(dynamic status) {
    if (status is AppointmentStatus) return status;
    if (status is String) {
      switch (status.toLowerCase()) {
        case 'upcoming': return AppointmentStatus.booked;
        case 'accepted': return AppointmentStatus.confirmed;
        case 'completed': return AppointmentStatus.completed;
        case 'cancelled': return AppointmentStatus.cancelled;
        case 'online': return AppointmentStatus.online;
        case 'inperson': return AppointmentStatus.inPerson;
        case 'available': return AppointmentStatus.available;
      }
    }
    return AppointmentStatus.available;
  }

  _BadgeConfig _getConfig(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.available:
        return _BadgeConfig(
          label: 'Available',
          backgroundColor: const Color(0xFFD1F5E5),
          textColor: const Color(0xFF1A6B44),
          dotColor: const Color(0xFF2D9E6B),
        );
      case AppointmentStatus.booked:
        return _BadgeConfig(
          label: 'Pending',
          backgroundColor: const Color(0xFFFEF3C7),
          textColor: const Color(0xFF92400E),
          dotColor: const Color(0xFFD97706),
        );
      case AppointmentStatus.confirmed:
        return _BadgeConfig(
          label: 'Accepted',
          backgroundColor: const Color(0xFFD0EEFF),
          textColor: const Color(0xFF003A5C),
          dotColor: const Color(0xFF0077B6),
        );
      case AppointmentStatus.completed:
        return _BadgeConfig(
          label: 'Completed',
          backgroundColor: const Color(0xFFF0FDF4),
          textColor: const Color(0xFF166534),
          dotColor: const Color(0xFF22C55E),
        );
      case AppointmentStatus.cancelled:
        return _BadgeConfig(
          label: 'Cancelled',
          backgroundColor: const Color(0xFFFFE4E4),
          textColor: const Color(0xFF7F1D1D),
          dotColor: const Color(0xFFDC2626),
        );
      case AppointmentStatus.online:
        return _BadgeConfig(
          label: 'Online',
          backgroundColor: const Color(0xFFD0EEFF),
          textColor: const Color(0xFF003A5C),
          dotColor: const Color(0xFF0077B6),
        );
      case AppointmentStatus.inPerson:
        return _BadgeConfig(
          label: 'In-Person',
          backgroundColor: const Color(0xFFF0E8FF),
          textColor: const Color(0xFF4C1D95),
          dotColor: const Color(0xFF7C3AED),
        );
    }
  }
}

class _BadgeConfig {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color dotColor;

  _BadgeConfig({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.dotColor,
  });
}
