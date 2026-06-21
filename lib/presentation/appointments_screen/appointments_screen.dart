import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../routes/app_routes.dart';
import '../../widgets/status_badge_widget.dart';

class AppointmentsScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  const AppointmentsScreen({super.key, this.onMenuTap});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _appointmentService = AppointmentService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cancelAppointment(String apptId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Cancel Appointment?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to cancel this appointment? This action cannot be undone.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Keep It',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              'Cancel Appointment',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _appointmentService.cancelAppointment(apptId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Appointment cancelled.',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _openChat(AppointmentModel appt) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final chatRoomId = '${currentUser.uid}_${appt.doctor.id}';

    if (mounted) {
      Navigator.pushNamed(
        context,
        AppRoutes.chatDetailScreen,
        arguments: {
          'chatRoomId': chatRoomId,
          'recipientId': appt.doctor.id,
          'recipientName': appt.doctor.name,
          'recipientImageUrl': appt.doctor.imageUrl,
          'patientId': currentUser.uid,
          'doctorId': appt.doctor.id,
          'patientName': currentUser.displayName ?? 'Patient',
          'doctorName': appt.doctor.name,
          'patientImageUrl': '',
          'doctorImageUrl': appt.doctor.imageUrl,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
        toolbarHeight: 64,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B), size: 26),
          onPressed: widget.onMenuTap,
        ),
        title: Text(
          'My Appointments',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
      ),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: _appointmentService.getAppointmentsStream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0077B6)));
          }

          final appointments = snapshot.data ?? [];
          final upcoming = appointments.where((a) => a.status == 'upcoming').toList();
          final active = appointments.where((a) => a.status == 'accepted').toList();
          final history = appointments
              .where((a) => a.status == 'completed' || a.status == 'cancelled')
              .toList();

          return Column(
            children: [
              // ── Stats Row ──
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    _StatPill(
                      count: upcoming.length,
                      label: 'Pending',
                      color: const Color(0xFFD97706),
                      bg: const Color(0xFFFFF7ED),
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      count: active.length,
                      label: 'Accepted',
                      color: const Color(0xFF0077B6),
                      bg: const Color(0xFFE0F2FE),
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      count: appointments.where((a) => a.status == 'completed').length,
                      label: 'Completed',
                      color: const Color(0xFF059669),
                      bg: const Color(0xFFF0FDF4),
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      count: appointments.where((a) => a.status == 'cancelled').length,
                      label: 'Cancelled',
                      color: const Color(0xFFDC2626),
                      bg: const Color(0xFFFEF2F2),
                    ),
                  ],
                ),
              ),

              // ── Tab Bar ──
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: false,
                    tabAlignment: TabAlignment.fill,
                    indicator: BoxDecoration(
                      color: const Color(0xFF0077B6),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0077B6).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF64748B),
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    dividerColor: Colors.transparent,
                    padding: const EdgeInsets.all(3),
                    tabs: [
                      Tab(child: Text('Upcoming (${upcoming.length})')),
                      Tab(child: Text('Active (${active.length})')),
                      const Tab(child: Text('History')),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildList(upcoming, 'upcoming'),
                    _buildList(active, 'accepted'),
                    _buildList(history, 'history'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(List<AppointmentModel> list, String type) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.calendar_today_outlined, size: 32, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 16),
            Text(
              'No appointments here',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              type == 'upcoming'
                  ? 'Book a consultation to get started'
                  : type == 'accepted'
                      ? 'Accepted consultations appear here'
                      : 'Completed visits will show here',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
            if (type == 'upcoming') ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.homeScreen),
                icon: const Icon(Icons.search_rounded, size: 18),
                label: Text(
                  'Find Doctors',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0077B6),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final appt = list[i];
        return _AppointmentCard(
          appt: appt,
          type: type,
          onCancel: () => _cancelAppointment(appt.id),
          onChat: () => _openChat(appt),
          onRebook: () => Navigator.pushNamed(
            context,
            AppRoutes.bookingScreen,
            arguments: {'doctorId': appt.doctor.id},
          ),
          onViewDoctor: () => Navigator.pushNamed(
            context,
            AppRoutes.doctorProfileScreen,
            arguments: {'doctorId': appt.doctor.id},
          ),
        );
      },
    );
  }
}

// ── Stat Pill ──
class _StatPill extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color bg;

  const _StatPill({
    required this.count,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: color.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Appointment Card ──
class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appt;
  final String type;
  final VoidCallback onCancel;
  final VoidCallback onChat;
  final VoidCallback onRebook;
  final VoidCallback onViewDoctor;

  const _AppointmentCard({
    required this.appt,
    required this.type,
    required this.onCancel,
    required this.onChat,
    required this.onRebook,
    required this.onViewDoctor,
  });

  @override
  Widget build(BuildContext context) {
    final isUpcoming = appt.status == 'upcoming';
    final isAccepted = appt.status == 'accepted';
    final isCompleted = appt.status == 'completed';
    final isCancelled = appt.status == 'cancelled';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Top header ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Doctor avatar with gradient
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isAccepted
                          ? [const Color(0xFF0077B6), const Color(0xFF00B4D8)]
                          : isCompleted
                              ? [const Color(0xFF059669), const Color(0xFF34D399)]
                              : isCancelled
                                  ? [const Color(0xFFDC2626), const Color(0xFFEF4444)]
                                  : [const Color(0xFFD97706), const Color(0xFFF59E0B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appt.doctor.name,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: const Color(0xFF0F172A),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appt.doctor.specialization,
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF0077B6),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusBadgeWidget(status: appt.status, compact: true),
              ],
            ),
          ),

          // ── Info Row ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _InfoChip(
                    icon: Icons.calendar_today_rounded,
                    label: appt.date,
                    color: const Color(0xFF0077B6),
                  ),
                  const SizedBox(width: 12),
                  _InfoChip(
                    icon: Icons.access_time_rounded,
                    label: appt.time,
                    color: const Color(0xFF059669),
                  ),
                  const SizedBox(width: 12),
                  _InfoChip(
                    icon: appt.type == 'online'
                        ? Icons.videocam_rounded
                        : Icons.local_hospital_rounded,
                    label: appt.type == 'online' ? 'Online' : 'Clinic',
                    color: const Color(0xFFD97706),
                  ),
                  const Spacer(),
                  Text(
                    'PKR ${appt.fee}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF4F46E5),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          const SizedBox(height: 12),

          // ── Actions ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                if (isUpcoming) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFDC2626)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onViewDoctor,
                      icon: const Icon(Icons.person_rounded, size: 16),
                      label: const Text("Doctor's Profile"),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0077B6),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ),
                ] else if (isAccepted) ...[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onChat,
                      icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                      label: const Text('Consult Now'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0077B6),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ),
                ] else if (isCancelled) ...[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onRebook,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Rebook'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ),
                ] else if (isCompleted) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onViewDoctor,
                      icon: const Icon(Icons.person_search_rounded, size: 16),
                      label: const Text('Book Again'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0077B6),
                        side: const BorderSide(color: Color(0xFF0077B6)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onChat,
                      icon: const Icon(Icons.chat_rounded, size: 16),
                      label: const Text('Message'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}
