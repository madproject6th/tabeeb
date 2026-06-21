import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String senderName;
  final String receiverName;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final String chatRoomId;

  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderName,
    required this.receiverName,
    required this.content,
    required this.timestamp,
    required this.isRead,
    required this.chatRoomId,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime parsedTime = DateTime.now();
    if (map['timestamp'] != null) {
      if (map['timestamp'] is Timestamp) {
        parsedTime = (map['timestamp'] as Timestamp).toDate();
      } else if (map['timestamp'] is String) {
        parsedTime = DateTime.tryParse(map['timestamp'] as String) ?? DateTime.now();
      } else if (map['timestamp'] is int) {
        parsedTime = DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int);
      }
    }

    return ChatMessageModel(
      id: docId ?? map['id'] as String? ?? '',
      senderId: map['senderId'] as String? ?? '',
      receiverId: map['receiverId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      receiverName: map['receiverName'] as String? ?? '',
      content: map['content'] as String? ?? '',
      timestamp: parsedTime,
      isRead: map['isRead'] as bool? ?? false,
      chatRoomId: map['chatRoomId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'senderId': senderId,
    'receiverId': receiverId,
    'senderName': senderName,
    'receiverName': receiverName,
    'content': content,
    'timestamp': Timestamp.fromDate(timestamp),
    'isRead': isRead,
    'chatRoomId': chatRoomId,
  };

  ChatMessageModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? senderName,
    String? receiverName,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    String? chatRoomId,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      senderName: senderName ?? this.senderName,
      receiverName: receiverName ?? this.receiverName,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      chatRoomId: chatRoomId ?? this.chatRoomId,
    );
  }
}
