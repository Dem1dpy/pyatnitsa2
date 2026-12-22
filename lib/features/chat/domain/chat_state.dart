import 'chat_message.dart';

/// Состояние чата: список сообщений и флаг "думает".
class ChatState {
  final List<ChatMessage> messages;
  final bool isThinking;

  const ChatState({
    this.messages = const [],
    this.isThinking = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isThinking,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isThinking: isThinking ?? this.isThinking,
    );
  }
}