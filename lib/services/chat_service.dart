import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_message_model.dart';
import '../models/chat_room_model.dart';

class ChatService extends ChangeNotifier {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;

  ChatService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _roomsCollection = 'chat_rooms';
  final String _messagesSubCollection = 'messages';

  // Get real-time stream of all chat rooms a user is part of (patient or doctor)
  Stream<List<ChatRoomModel>> getChatRoomsStream(String userId) {
    return _db.collection(_roomsCollection)
        .snapshots()
        .map((snapshot) {
          final allRooms = snapshot.docs
              .map((doc) => ChatRoomModel.fromMap(doc.data(), docId: doc.id))
              .toList();
          
          // Filter rooms where the user is either the patient or the doctor
          final filtered = allRooms.where((room) => 
              room.patientId == userId || room.doctorId == userId
          ).toList();

          // Sort by lastMessageTime descending (latest first)
          filtered.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
          return filtered;
        });
  }

  // Get real-time stream of messages in a specific chat room
  Stream<List<ChatMessageModel>> getMessagesStream(String chatRoomId) {
    return _db.collection(_roomsCollection)
        .doc(chatRoomId)
        .collection(_messagesSubCollection)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatMessageModel.fromMap(doc.data(), docId: doc.id))
              .toList();
        });
  }

  // Send a message and update the chat room details
  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String receiverId,
    required String senderName,
    required String receiverName,
    required String content,
    required String patientId,
    required String doctorId,
    required String patientName,
    required String doctorName,
    required String patientImageUrl,
    required String doctorImageUrl,
  }) async {
    final now = DateTime.now();
    final messageDoc = _db.collection(_roomsCollection)
        .doc(chatRoomId)
        .collection(_messagesSubCollection)
        .doc(); // Generate new doc ID

    final message = ChatMessageModel(
      id: messageDoc.id,
      senderId: senderId,
      receiverId: receiverId,
      senderName: senderName,
      receiverName: receiverName,
      content: content,
      timestamp: now,
      isRead: false,
      chatRoomId: chatRoomId,
    );

    // Get current chat room to increment unread counts
    final roomDocRef = _db.collection(_roomsCollection).doc(chatRoomId);
    final roomDoc = await roomDocRef.get();

    Map<String, int> currentUnreads = {
      senderId: 0,
      receiverId: 1,
    };

    if (roomDoc.exists) {
      final existingRoom = ChatRoomModel.fromMap(roomDoc.data()!, docId: roomDoc.id);
      currentUnreads = Map<String, int>.from(existingRoom.unreadCount);
      currentUnreads[senderId] = 0; // Sender is active, reset theirs
      currentUnreads[receiverId] = (currentUnreads[receiverId] ?? 0) + 1; // Increment receiver
    }

    final chatRoom = ChatRoomModel(
      id: chatRoomId,
      patientId: patientId,
      doctorId: doctorId,
      patientName: patientName,
      doctorName: doctorName,
      patientImageUrl: patientImageUrl,
      doctorImageUrl: doctorImageUrl,
      lastMessage: content,
      lastMessageTime: now,
      unreadCount: currentUnreads,
    );

    // Run in a batch to ensure atomicity
    final batch = _db.batch();
    batch.set(messageDoc, message.toMap());
    batch.set(roomDocRef, chatRoom.toMap(), SetOptions(merge: true));
    await batch.commit();

    notifyListeners();
  }

  // Reset the unread message count for a specific user in a chat room
  Future<void> markMessagesAsRead(String chatRoomId, String userId) async {
    final roomDocRef = _db.collection(_roomsCollection).doc(chatRoomId);
    final roomDoc = await roomDocRef.get();

    if (roomDoc.exists) {
      final room = ChatRoomModel.fromMap(roomDoc.data()!, docId: roomDoc.id);
      if ((room.unreadCount[userId] ?? 0) > 0) {
        final updatedUnreads = Map<String, int>.from(room.unreadCount);
        updatedUnreads[userId] = 0;
        await roomDocRef.update({'unreadCount': updatedUnreads});
      }
    }
  }
}
