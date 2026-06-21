import 'doctor_model.dart';

class AppointmentModel {
  final String id;
  final DoctorModel doctor;
  final String date;
  final String time;
  final String type; // 'online' | 'inperson'
  final String status; // 'upcoming' | 'completed' | 'cancelled'
  final int fee;
  final String patientName;
  final String symptoms;
  final String userId;

  const AppointmentModel({
    required this.id,
    required this.doctor,
    required this.date,
    required this.time,
    required this.type,
    required this.status,
    required this.fee,
    required this.patientName,
    required this.symptoms,
    required this.userId,
  });

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] as String,
      doctor: DoctorModel.fromMap(map['doctor'] as Map<String, dynamic>),
      date: map['date'] as String,
      time: map['time'] as String,
      type: map['type'] as String,
      status: map['status'] as String,
      fee: map['fee'] as int,
      patientName: map['patientName'] as String,
      symptoms: map['symptoms'] as String,
      userId: map['userId'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'doctor': doctor.toMap(),
    'date': date,
    'time': time,
    'type': type,
    'status': status,
    'fee': fee,
    'patientName': patientName,
    'symptoms': symptoms,
    'userId': userId,
  };

  AppointmentModel copyWith({
    String? id,
    DoctorModel? doctor,
    String? date,
    String? time,
    String? type,
    String? status,
    int? fee,
    String? patientName,
    String? symptoms,
    String? userId,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      doctor: doctor ?? this.doctor,
      date: date ?? this.date,
      time: time ?? this.time,
      type: type ?? this.type,
      status: status ?? this.status,
      fee: fee ?? this.fee,
      patientName: patientName ?? this.patientName,
      symptoms: symptoms ?? this.symptoms,
      userId: userId ?? this.userId,
    );
  }
}
