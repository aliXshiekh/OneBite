import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/chatModel.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _chatRoomsCollection = 'chatRooms';
  final String _messagesCollection = 'messages';

  // Create or get existing chat room between two users
  Future<String> getChatRoomId(String user1, String user2) async {
    List<String> ids = [user1, user2];
    ids.sort();
    String roomId = ids.join('_');

    DocumentSnapshot room = await _firestore.collection(_chatRoomsCollection).doc(roomId).get();
    if (!room.exists) {
      await _firestore.collection(_chatRoomsCollection).doc(roomId).set({
        'roomId': roomId,
        'participants': ids,
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    }
    return roomId;
  }

  // Send message
  Future<void> sendMessage(MessageModel message, String roomId) async {
    await _firestore.collection(_chatRoomsCollection).doc(roomId).collection(_messagesCollection).add(message.toJson());
    
    // Update last message in room
    await _firestore.collection(_chatRoomsCollection).doc(roomId).update({
      'lastMessage': message.text,
      'lastMessageTime': message.timestamp,
    });
  }

  // Get message stream
  Stream<List<MessageModel>> getMessages(String roomId) {
    return _firestore
        .collection(_chatRoomsCollection)
        .doc(roomId)
        .collection(_messagesCollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MessageModel.fromJson(doc.data())).toList();
    });
  }
}
