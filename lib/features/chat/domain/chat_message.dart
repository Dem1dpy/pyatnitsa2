/// Роль сообщения в диалоге с Пятницей.
enum ChatRole { user, assistant, system, tool }

class ChatMessage {
  final ChatRole role;
  final String content;
  final DateTime timestamp;

  /// Если сообщение — вызов инструмента, здесь его имя и аргументы.
  final String? toolName;
  final Map<String, dynamic>? toolArgs;

  ChatMessage({
    required this.role,
    required this.content,
    DateTime? timestamp,
    this.toolName,
    this.toolArgs,
  }) : timestamp = timestamp ?? DateTime.now();

  factory ChatMessage.user(String text) =>
      ChatMessage(role: ChatRole.user, content: text);

  factory ChatMessage.assistant(String text) =>
      ChatMessage(role: ChatRole.assistant, content: text);

  factory ChatMessage.toolCall(String name, Map<String, dynamic> args) =>
      ChatMessage(
        role: ChatRole.tool,
        content: 'Выполняю: $name',
        toolName: name,
        toolArgs: args,
      );
    factory ChatMessage.tool(String content) => ChatMessage(
  role: ChatRole.tool,
  content: content,
  timestamp: DateTime.now(),
);
  Map<String, dynamic> toJson() => {
        'role': role.name,
        'content': content,
        'ts': timestamp.toIso8601String(),
        if (toolName != null) 'tool': toolName,
        if (toolArgs != null) 'args': toolArgs,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        role: ChatRole.values.firstWhere((r) => r.name == j['role']),
        content: j['content'] as String? ?? '',
        timestamp: DateTime.tryParse(j['ts'] as String? ?? '') ?? DateTime.now(),
        toolName: j['tool'] as String?,
        toolArgs: (j['args'] as Map?)?.cast<String, dynamic>(),
      );
}
