import 'package:flutter/material.dart';

// Screens
import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/patient_signup_screen.dart';
import '../screens/auth/doctor_signup_screen.dart';

// Presentation
import '../presentation/onboarding_screen/onboarding_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/home_screen/doctor_details_screen.dart';
import '../presentation/booking_screen/booking_screen.dart';
import '../presentation/booking_screen/patient_info_screen.dart';
import '../presentation/doctor/doctor_main_screen.dart';
import '../presentation/chat/chat_rooms_screen.dart';
import '../presentation/chat/chat_detail_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String loginScreen = '/login-screen';
  static const String patientSignupScreen = '/patient-signup-screen';
  static const String doctorSignupScreen = '/doctor-signup-screen';
  static const String onboardingScreen = '/onboarding-screen';
  static const String homeScreen = '/home-screen';
  static const String doctorProfileScreen = '/doctor-profile-screen';
  static const String bookingScreen = '/booking-screen';
  static const String patientInfoScreen = '/patient-info-screen';
  static const String doctorMainScreen = '/doctor-main-screen';
  static const String chatRoomsScreen = '/chat-rooms-screen';
  static const String chatDetailScreen = '/chat-detail-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    loginScreen: (context) => const LoginScreen(),
    patientSignupScreen: (context) => const PatientSignupScreen(),
    doctorSignupScreen: (context) => const DoctorSignupScreen(),
    onboardingScreen: (context) => const OnboardingScreen(),
    homeScreen: (context) => const HomeScreen(),
    doctorProfileScreen: (context) => const DoctorDetailsScreen(),
    bookingScreen: (context) => const BookingScreen(),
    patientInfoScreen: (context) => const PatientInfoScreen(),
    doctorMainScreen: (context) => const DoctorMainScreen(),
    chatRoomsScreen: (context) => const ChatRoomsScreen(),
    chatDetailScreen: (context) => const ChatDetailScreen(),
  };
}
