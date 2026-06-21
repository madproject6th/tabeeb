import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_navigation.dart';
import '../../services/appointment_service.dart';
import '../appointments_screen/appointments_screen.dart';
import '../profile_screen/profile_screen.dart';
import '../search_screen/search_screen.dart';
import './widgets/home_consult_now_widget.dart';
import './widgets/home_drawer_widget.dart';
import './widgets/home_featured_doctors_widget.dart';
import './widgets/home_header_widget.dart';
import './widgets/home_specialties_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentNavIndex = 0;
  String _searchQuery = '';
  String _selectedSpecialty = 'All';

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
  }

  void _onSpecialtySelected(String specialty) {
    setState(() => _selectedSpecialty = specialty);
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _onNavTapFromDrawer(int index) {
    if (index == 2) AppointmentService().clearUnreadCount();
    setState(() => _currentNavIndex = index);
  }

  void _onDoctorTap(String doctorId, {String? type}) {
    Navigator.pushNamed(
      context,
      AppRoutes.doctorProfileScreen,
      arguments: {
        'doctorId': doctorId,
        if (type != null) 'appointmentType': type,
      },
    );
  }

  Widget _buildHomeBody() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Header with search & upcoming banner
        SliverToBoxAdapter(
          child: HomeHeaderWidget(
            onMenuTap: _openDrawer,
            onSearchChanged: _onSearchChanged,
          ),
        ),

        // Quick Actions Row
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _QuickActionsRow(onDoctorTap: _onDoctorTap),
          ),
        ),

        // Consult Now (horizontal doctor list)
        SliverToBoxAdapter(
          child: HomeConsultNowWidget(
            onDoctorTap: (id, {type}) => _onDoctorTap(id, type: 'online'),
          ),
        ),

        // Specialties
        SliverToBoxAdapter(
          child: HomeSpecialtiesWidget(
            selectedSpecialty: _selectedSpecialty,
            onSpecialtySelected: _onSpecialtySelected,
          ),
        ),

        // Featured Doctors
        SliverToBoxAdapter(
          child: HomeFeaturedDoctorsWidget(
            searchQuery: _searchQuery,
            selectedSpecialty: _selectedSpecialty,
            onDoctorTap: (id, {String? type}) => _onDoctorTap(id, type: type),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildBody() {
    switch (_currentNavIndex) {
      case 0:
        return _buildHomeBody();
      case 1:
        return SearchScreen(onMenuTap: _openDrawer);
      case 2:
        return AppointmentsScreen(onMenuTap: _openDrawer);
      case 3:
        return ProfileScreen(onMenuTap: _openDrawer);
      default:
        return const Center(child: Text('Coming Soon'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: HomeDrawerWidget(onNavTap: _onNavTapFromDrawer),
      body: _buildBody(),
      bottomNavigationBar: AppNavigation(
        currentIndex: _currentNavIndex,
        onDestinationSelected: (index) {
          if (index == 2) AppointmentService().clearUnreadCount();
          setState(() => _currentNavIndex = index);
        },
      ),
    );
  }
}

// ── Quick Actions Row ──
class _QuickActionsRow extends StatelessWidget {
  final Function(String, {String? type}) onDoctorTap;

  const _QuickActionsRow({required this.onDoctorTap});

  @override
  Widget build(BuildContext context) {
    final actions = [
      {
        'icon': Icons.videocam_rounded,
        'label': 'Video\nConsult',
        'color': const Color(0xFF0077B6),
        'bg': const Color(0xFFE0F2FE),
        'route': AppRoutes.doctorProfileScreen,
      },
      {
        'icon': Icons.local_hospital_rounded,
        'label': 'Book\nClinic',
        'color': const Color(0xFF7C3AED),
        'bg': const Color(0xFFEDE9FE),
        'route': AppRoutes.homeScreen,
      },
      {
        'icon': Icons.chat_bubble_rounded,
        'label': 'Chat\nDoctor',
        'color': const Color(0xFF059669),
        'bg': const Color(0xFFF0FDF4),
        'route': AppRoutes.chatRoomsScreen,
      },
    ];

    return Row(
      children: actions.map((action) {
        final color = action['color'] as Color;
        final bg = action['bg'] as Color;
        final route = action['route'] as String?;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              if (route != null) {
                Navigator.pushNamed(context, route);
              }
            },
            child: Container(
              margin: EdgeInsets.only(
                right: action != actions.last ? 10 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.12)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(action['icon'] as IconData, color: color, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    action['label'] as String,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: color,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
