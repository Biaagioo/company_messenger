import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =========================
  // SEND MESSAGE
  // =========================
  Future<void> sendMessage(
    String receiverId,
    String text,
    MessageType type, {
    String? attachmentUrl,
    String? fileName,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final currentUserId = user.uid;

    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join("_");

    final chatRoomRef = _firestore.collection('chat_rooms').doc(chatRoomId);

    // 🔥 AUTO CREATE / UPDATE CHAT ROOM
    await chatRoomRef.set({
      'participants': ids,
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // message
    await chatRoomRef.collection('messages').add({
      'senderId': currentUserId,
      'receiverId': receiverId,
      'text': text,
      'type': type.index,
      'timestamp': FieldValue.serverTimestamp(),
      'attachmentUrl': attachmentUrl,
      'fileName': fileName,
    });
  }

  // =========================
  // GET MESSAGES
  // =========================
  Stream<QuerySnapshot> getMessages(String userId, String otherUserId) {
    List<String> ids = [userId, otherUserId];
    ids.sort();
    String chatRoomId = ids.join("_");

    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // =========================
  // GET USERS (for HomeScreen list)
  // ⚠️ simple version (temporary)
  // =========================
  Stream<List<Map<String, dynamic>>> getUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  // =========================
  // GET CHAT LIST (REAL MESSENGER INBOX)
  // =========================
  Stream<QuerySnapshot> getChatList() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('chat_rooms')
        .where('participants', arrayContains: user.uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }
}
