import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';

class FirestoreChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _messagesRef(String roomId) {
    return _db.collection('chat_rooms').doc(roomId).collection('messages');
  }

  Stream<List<ChatMessage>> watchMessages({String roomId = 'general'}) {
    return _messagesRef(roomId)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ChatMessage.fromJson({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  Future<void> sendMessage(
    ChatMessage message, {
    String roomId = 'general',
  }) {
    return _messagesRef(roomId).doc(message.id).set(message.toJson());
  }
}
