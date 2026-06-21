import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final String patientImageUrl;
  final String doctorImageUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, int> unreadCount; // userId -> unreadCount

  const ChatRoomModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.doctorName,
    required this.patientImageUrl,
    required this.doctorImageUrl,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
  });

  factory ChatRoomModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime parsedTime = DateTime.now();
    if (map['lastMessageTime'] != null) {
      if (map['lastMessageTime'] is Timestamp) {
        parsedTime = (map['lastMessageTime'] as Timestamp).toDate();
      } else if (map['lastMessageTime'] is String) {
        parsedTime = DateTime.tryParse(map['lastMessageTime'] as String) ?? DateTime.now();
      } else if (map['lastMessageTime'] is int) {
        parsedTime = DateTime.fromMillisecondsSinceEpoch(map['lastMessageTime'] as int);
      }
    }

    Map<String, int> parsedUnreads = {};
    if (map['unreadCount'] != null) {
      (map['unreadCount'] as Map<String, dynamic>).forEach((key, value) {
        parsedUnreads[key] = (value ?? 0) as int;
      });
    }

    return ChatRoomModel(
      id: docId ?? map['id'] as String? ?? '',
      patientId: map['patientId'] as String? ?? '',
      doctorId: map['doctorId'] as String? ?? '',
      patientName: map['patientName'] as String? ?? '',
      doctorName: map['doctorName'] as String? ?? '',
      patientImageUrl: map['patientImageUrl'] as String? ?? '',
      doctorImageUrl: map['doctorImageUrl'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      lastMessageTime: parsedTime,
      unreadCount: parsedUnreads,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'patientId': patientId,
    'doctorId': doctorId,
    'patientName': patientName,
    'doctorName': doctorName,
    'patientImageUrl': patientImageUrl,
    'doctorImageUrl': doctorImageUrl,
    'lastMessage': lastMessage,
    'lastMessageTime': Timestamp.fromDate(lastMessageTime),
    'unreadCount': unreadCount,
  };

  ChatRoomModel copyWith({
    String? id,
    String? patientId,
    String? doctorId,
    String? patientName,
    String? doctorName,
    String? patientImageUrl,
    String? doctorImageUrl,
    String? lastMessage,
    DateTime? lastMessageTime,
    Map<String, int>? unreadCount,
  }) {
    return ChatRoomModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
      patientImageUrl: patientImageUrl ?? this.patientImageUrl,
      doctorImageUrl: doctorImageUrl ?? this.doctorImageUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
