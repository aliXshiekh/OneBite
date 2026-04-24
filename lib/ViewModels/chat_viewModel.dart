import 'package:flutter/material.dart';
import '../Models/chatModel.dart';
import '../Repositories/chat_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _chatRepo = ChatRepository();
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _currentRoomId;
  String? get currentRoomId => _currentRoomId;

  Future<void> initializeChat(String currentUserId, String otherUserId) async {
    _isLoading = true;
    notifyListeners();
    _currentRoomId = await _chatRepo.getChatRoomId(currentUserId, otherUserId);
    _isLoading = false;
    notifyListeners();
  }

  Stream<List<MessageModel>> getMessagesStream() {
    if (_currentRoomId == null) return const Stream.empty();
    return _chatRepo.getMessages(_currentRoomId!);
  }

  Future<void> sendMessage(String senderId, String receiverId, String text) async {
    if (_currentRoomId == null || text.trim().isEmpty) return;

    MessageModel message = MessageModel(
      senderId: senderId,
      receiverId: receiverId,
      text: text,
      timestamp: Timestamp.now(),
    );

    await _chatRepo.sendMessage(message, _currentRoomId!);
  }
}
