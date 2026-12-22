import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';
import '../services/firestore_chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final Uuid _uuid = const Uuid();
  FirestoreChatService? _chatService;
  StreamSubscription<List<ChatMessage>>? _sub;

  bool _useCloud = false;
  List<ChatMessage> _messages = [];
  String? _error;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  String? get error => _error;
  bool get isCloudSynced => _useCloud;

  void bind({required bool useCloud}) {
    if (_useCloud == useCloud && _messages.isNotEmpty) return;
    _sub?.cancel();
    _useCloud = useCloud;
    _error = null;

    if (useCloud) {
      _chatService = FirestoreChatService();
      _sub = _chatService!.watchMessages().listen(
        (items) {
          _messages = items;
          _error = null;
          notifyListeners();
        },
        onError: (_) {
          _error = 'Unable to sync team chat. Check your connection.';
          notifyListeners();
        },
      );
    } else {
      final now = DateTime.now();
      _messages = [
        ChatMessage(
          id: 'm-1',
          senderId: 'teammate-1',
          senderName: 'Fajr',
          text: 'Slides for the TaskMate demo are almost ready!',
          timestamp: now.subtract(const Duration(minutes: 18)),
        ),
        ChatMessage(
          id: 'm-2',
          senderId: 'teammate-2',
          senderName: 'Omar',
          text: 'Nice! I verified the Open-Meteo API offline retry state.',
          timestamp: now.subtract(const Duration(minutes: 7)),
        ),
      ];
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final message = ChatMessage(
      id: _uuid.v4(),
      senderId: senderId,
      senderName: senderName,
      text: trimmed,
      timestamp: DateTime.now(),
    );

    if (_useCloud && _chatService != null) {
      try {
        await _chatService!.sendMessage(message);
      } catch (_) {
        _error = 'Failed to send message. Please retry.';
        notifyListeners();
      }
    } else {
      _messages.insert(0, message);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
