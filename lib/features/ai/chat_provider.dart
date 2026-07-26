import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isAi,
    required this.createdAt,
  });

  final String text;
  final bool isAi;
  final DateTime createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'] as String? ?? json['content'] as String? ?? '',
        isAi: json['isAi'] as bool? ?? json['role'] == 'assistant',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;

  Future<void> loadHistory() async {
    try {
      final response = await ApiClient.instance.get('/ai/chat/history');
      final list = response.data;
      _messages.clear();
      if (list is List) {
        for (final item in list) {
          _messages.add(ChatMessage.fromJson(item as Map<String, dynamic>));
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _messages.add(ChatMessage(
      text: text,
      isAi: false,
      createdAt: DateTime.now(),
    ));
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient.instance.post('/ai/chat', data: {
        'message': text,
      });
      final data = response.data as Map<String, dynamic>;
      _messages.add(ChatMessage(
        text: data['reply'] as String? ?? data['text'] as String? ?? '',
        isAi: true,
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      _messages.add(ChatMessage(
        text: 'Ошибка: $e',
        isAi: true,
        createdAt: DateTime.now(),
      ));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
