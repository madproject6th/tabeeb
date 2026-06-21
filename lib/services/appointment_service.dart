import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/appointment_model.dart';
import 'notification_service.dart';

class AppointmentService extends ChangeNotifier {
  static final AppointmentService _instance = AppointmentService._internal();
  factory AppointmentService() => _instance;
  
  AppointmentService._internal() {
    _startAppointmentListeners();
  }

  final _db = FirebaseFirestore.instance;
  final String _collection = 'appointments';
  
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  void clearUnreadCount() {
    _unreadCount = 0;
    notifyListeners();
  }

  void _startAppointmentListeners() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) {
        final userDoc = await _db.collection('users').doc(user.uid).get();
        final role = userDoc.data()?['role'] ?? 'patient';

        if (role == 'patient') {
          _listenForPatientNotifications(user.uid);
        } else {
          _listenForDoctorNotifications(user.uid);
        }
      }
    });
  }

  void _listenForPatientNotifications(String userId) {
    _db.collection(_collection)
       .where('userId', isEqualTo: userId)
       .snapshots()
       .listen((snapshot) async {
      
      final prefs = await SharedPreferences.getInstance();
      final notificationsEnabled = prefs.getBool('notifications_enabled_$userId') ?? false;

      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final data = change.doc.data() as Map<String, dynamic>;
          final status = data['status'];
          final doctorName = data['doctor']['name'];

          if (notificationsEnabled) {
            if (status == 'accepted') {
              _unreadCount++;
              notifyListeners();
              await NotificationService().showNotification(
                title: '✅ Appointment Confirmed!',
                body: '$doctorName has accepted your request.',
              );
              _checkAndScheduleReminder(userId, AppointmentModel.fromMap(data));
            } else if (status == 'cancelled') {
              _unreadCount++;
              notifyListeners();
              await NotificationService().showNotification(
                title: '❌ Appointment Cancelled',
                body: 'Your appointment with $doctorName has been cancelled.',
              );
            }
          }
        }
      }
    });
  }

  void _listenForDoctorNotifications(String doctorId) {
    _db.collection(_collection)
       .where('doctor.id', isEqualTo: doctorId)
       .snapshots()
       .listen((snapshot) async {
      
      final prefs = await SharedPreferences.getInstance();
      final notificationsEnabled = prefs.getBool('notifications_enabled_$doctorId') ?? false;

      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          // If it's a new request and not from cache
          if (!snapshot.metadata.isFromCache) {
            if (notificationsEnabled) {
              _unreadCount++;
              notifyListeners();
              final data = change.doc.data() as Map<String, dynamic>;
              await NotificationService().showNotification(
                title: '📅 New Appointment Request',
                body: '${data['patientName']} wants to book a session.',
              );
            }
          }
        }
      }
    });
  }

  Future<void> _checkAndScheduleReminder(String userId, AppointmentModel appt) async {
    final prefs = await SharedPreferences.getInstance();
    final emailRemindersEnabled = prefs.getBool('email_reminders_$userId') ?? false;

    if (emailRemindersEnabled) {
      try {
        // Parse date (Format: d MMM yyyy, e.g. 25 May 2024)
        // Time (Format: HH:mm AM/PM, e.g. 10:00 AM)
        final dateStr = appt.date;
        final timeStr = appt.time;
        
        DateTime apptDateTime = DateFormat('d MMM yyyy h:mm a').parse('$dateStr $timeStr');
        
        // Schedule reminder 24 hours before
        DateTime reminderTime = apptDateTime.subtract(const Duration(hours: 24));
        
        if (reminderTime.isAfter(DateTime.now())) {
          await NotificationService().scheduleNotification(
            id: appt.id.hashCode,
            title: '📧 Email Reminder (Simulated)',
            body: 'Reminder: Your appointment with ${appt.doctor.name} is tomorrow at ${appt.time}.',
            scheduledDate: reminderTime,
          );
        }
      } catch (e) {
        debugPrint('Error scheduling reminder: $e');
      }
    }
  }

  Stream<List<AppointmentModel>> getAppointmentsStream(String userId) {
    return _db.collection(_collection).where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => AppointmentModel.fromMap(doc.data())).toList();
      list.sort((a, b) => b.id.compareTo(a.id));
      return list;
    });
  }

  Future<void> addAppointment(AppointmentModel appointment) async {
    await _db.collection(_collection).doc(appointment.id).set(appointment.toMap());
    _unreadCount++;
    notifyListeners();
    
    // For local immediate feedback
    await NotificationService().showNotification(
      title: '📅 Appointment Request Sent',
      body: 'Your request for ${appointment.doctor.name} has been sent successfully.',
    );
  }

  Future<void> cancelAppointment(String id) async {
    await _db.collection(_collection).doc(id).update({'status': 'cancelled'});
  }

  Future<void> deleteAppointment(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}
