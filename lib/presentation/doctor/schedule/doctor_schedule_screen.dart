import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/doctor_model.dart';

class DoctorScheduleScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  const DoctorScheduleScreen({super.key, this.onMenuTap});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  bool _isSaving = false;
  final String _doctorUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  final List<String> _timingOptions = [
    '08:00 AM - 12:00 PM',
    '09:00 AM - 01:00 PM',
    '09:00 AM - 05:00 PM',
    '10:00 AM - 02:00 PM',
    '10:00 AM - 06:00 PM',
    '02:00 PM - 06:00 PM',
    '04:00 PM - 08:00 PM',
    '05:00 PM - 09:00 PM',
    '06:00 PM - 10:00 PM',
    'Closed',
  ];

  // Map day to a short label for the week indicator
  final Map<String, String> _dayShortLabels = {
    'Monday': 'Mon',
    'Tuesday': 'Tue',
    'Wednesday': 'Wed',
    'Thursday': 'Thu',
    'Friday': 'Fri',
    'Saturday': 'Sat',
    'Sunday': 'Sun',
  };

  Future<void> _manageSlots(
    String day,
    List<String> currentSlots,
    Map<String, List<String>> allSlots,
  ) async {
    final List<String> tempSlots = List<String>.from(currentSlots);
    final addController = TextEditingController();
    TimeOfDay? selectedTime;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0077B6).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.schedule_rounded,
                          color: Color(0xFF0077B6), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Manage $day Slots',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Time Slot',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                                builder: (context, child) => Theme(
                                  data: ThemeData.light().copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: Color(0xFF0077B6),
                                    ),
                                  ),
                                  child: child!,
                                ),
                              );
                              if (time != null) {
                                setSheetState(() {
                                  selectedTime = time;
                                  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
                                  final min = time.minute.toString().padLeft(2, '0');
                                  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
                                  addController.text = '$hour:$min $period';
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time_rounded,
                                      color: Color(0xFF0077B6), size: 18),
                                  const SizedBox(width: 10),
                                  Text(
                                    addController.text.isNotEmpty
                                        ? addController.text
                                        : 'Tap to pick time',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: addController.text.isNotEmpty
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () {
                            if (addController.text.isNotEmpty) {
                              setSheetState(
                                  () => tempSlots.add(addController.text.trim()));
                              addController.clear();
                              selectedTime = null;
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0077B6),
                            padding: const EdgeInsets.all(14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Icon(Icons.add_rounded, size: 22),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Current Slots (${tempSlots.length})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (tempSlots.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0), style: BorderStyle.solid),
                        ),
                        child: Center(
                          child: Text(
                            'No slots added yet',
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF94A3B8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: SingleChildScrollView(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: tempSlots.asMap().entries.map<Widget>((entry) {
                              final idx = entry.key;
                              final slot = entry.value;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.access_time_rounded,
                                        size: 13, color: Color(0xFF0077B6)),
                                    const SizedBox(width: 6),
                                    Text(
                                      slot,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0077B6),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () =>
                                          setSheetState(() => tempSlots.removeAt(idx)),
                                      child: const Icon(Icons.close_rounded,
                                          size: 14, color: Color(0xFF0077B6)),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          final updatedSlots = Map<String, List<String>>.from(allSlots);
                          updatedSlots[day] = tempSlots;
                          _saveSlots(updatedSlots);
                          Navigator.pop(context);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0077B6),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          'Save Changes',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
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
    );
  }

  Future<void> _saveSlots(Map<String, List<String>> slots) async {
    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(_doctorUid)
          .update({'slots': slots});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✓ Schedule saved successfully',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error saving slots: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveSchedule(Map<String, String> schedule) async {
    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(_doctorUid)
          .update({'schedule': schedule});
    } catch (e) {
      debugPrint('Error saving schedule: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_doctorUid.isEmpty) {
      return const Scaffold(body: Center(child: Text('Please login')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
        toolbarHeight: 64,
        title: Text(
          'Weekly Schedule',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: const Color(0xFF0F172A),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Color(0xFF0F172A)),
          onPressed: widget.onMenuTap,
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF0077B6),
                ),
              ),
            ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('doctors')
            .doc(_doctorUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0077B6)),
            );
          }

          final doctor =
              DoctorModel.fromMap(snapshot.data!.data() as Map<String, dynamic>);
          final schedule = doctor.schedule;
          final slots = doctor.slots;

          // Calculate open/closed days
          final openDays = schedule.values.where((v) => v.toLowerCase() != 'closed').length;
          final totalSlots = slots.values.fold(0, (sum, s) => sum + s.length);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Summary Cards ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      _ScheduleSummaryCard(
                        value: '$openDays',
                        label: 'Open Days',
                        icon: Icons.calendar_month_rounded,
                        color: const Color(0xFF0077B6),
                        bg: const Color(0xFFE0F2FE),
                      ),
                      const SizedBox(width: 12),
                      _ScheduleSummaryCard(
                        value: '$totalSlots',
                        label: 'Total Slots',
                        icon: Icons.schedule_rounded,
                        color: const Color(0xFF059669),
                        bg: const Color(0xFFF0FDF4),
                      ),
                      const SizedBox(width: 12),
                      _ScheduleSummaryCard(
                        value: '${7 - openDays}',
                        label: 'Days Off',
                        icon: Icons.weekend_rounded,
                        color: const Color(0xFFD97706),
                        bg: const Color(0xFFFFF7ED),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Day Cards ──
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final day = schedule.keys.elementAt(index);
                      final currentTime = schedule[day]!;
                      final daySlots = slots[day] ?? [];
                      final isClosed = currentTime.toLowerCase() == 'closed';
                      final shortLabel = _dayShortLabels[day] ?? day.substring(0, 3);

                      return _DayCard(
                        day: day,
                        shortLabel: shortLabel,
                        currentTime: currentTime,
                        daySlots: daySlots,
                        isClosed: isClosed,
                        timingOptions: _timingOptions,
                        onTimingChange: (newVal) {
                          final updatedSchedule = Map<String, String>.from(schedule);
                          updatedSchedule[day] = newVal;
                          _saveSchedule(updatedSchedule);
                        },
                        onManageSlots: () => _manageSlots(day, daySlots, slots),
                      );
                    },
                    childCount: schedule.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Schedule Summary Card ──
class _ScheduleSummaryCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;

  const _ScheduleSummaryCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Day Card ──
class _DayCard extends StatelessWidget {
  final String day;
  final String shortLabel;
  final String currentTime;
  final List<String> daySlots;
  final bool isClosed;
  final List<String> timingOptions;
  final ValueChanged<String> onTimingChange;
  final VoidCallback onManageSlots;

  const _DayCard({
    required this.day,
    required this.shortLabel,
    required this.currentTime,
    required this.daySlots,
    required this.isClosed,
    required this.timingOptions,
    required this.onTimingChange,
    required this.onManageSlots,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isClosed ? const Color(0xFFF1F5F9) : const Color(0xFF0077B6).withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header Row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                // Day badge
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isClosed
                        ? const Color(0xFFF1F5F9)
                        : const Color(0xFF0077B6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      shortLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isClosed ? const Color(0xFF94A3B8) : const Color(0xFF0077B6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      if (!isClosed)
                        Text(
                          '${daySlots.length} slot${daySlots.length != 1 ? 's' : ''} available',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF059669),
                          ),
                        )
                      else
                        Text(
                          'Closed',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                    ],
                  ),
                ),
                // Timing Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: timingOptions.contains(currentTime) ? currentTime : null,
                      hint: Text(
                        currentTime,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          color: isClosed
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF0077B6),
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          size: 16, color: Color(0xFF94A3B8)),
                      isDense: true,
                      items: timingOptions.map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(
                            val,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (newVal) {
                        if (newVal != null) onTimingChange(newVal);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (!isClosed) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Divider(height: 1, color: Color(0xFFF1F5F9)),
            ),
            // ── Slots Row ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: daySlots.isEmpty
                        ? Row(
                            children: [
                              Icon(Icons.add_circle_outline_rounded,
                                  size: 14, color: Colors.grey.withValues(alpha: 0.5)),
                              const SizedBox(width: 6),
                              Text(
                                'No time slots added',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: const Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: daySlots.map((s) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2FE),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.access_time_rounded,
                                          size: 12, color: Color(0xFF0077B6)),
                                      const SizedBox(width: 5),
                                      Text(
                                        s,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0077B6),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: onManageSlots,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0077B6).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF0077B6).withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_rounded,
                              color: Color(0xFF0077B6), size: 14),
                          const SizedBox(width: 5),
                          Text(
                            'Edit',
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF0077B6),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
