import 'package:pyatnitsa/features/chat/domain/chat_message.dart';

/// Вызов инструмента, который модель хочет исполнить.
class ToolCall {
  final String name; // напр. "call", "send_sms", "set_timer"
  final Map<String, dynamic> args;

  const ToolCall(this.name, this.args);

  factory ToolCall.fromJson(Map<String, dynamic> j) => ToolCall(
        j['name'] as String? ?? '',
        (j['args'] as Map?)?.cast<String, dynamic>() ?? {},
      );
}

/// Результат исполнения инструмента, возвращаемый модели.
class ToolResult {
  final bool ok;
  final String summary;
  final Map<String, dynamic>? data;

  const ToolResult(this.ok, this.summary, [this.data]);
}

/// Ответ LLM: либо текст, либо текст + tool_call.
class LlmReply {
  final String text;
  final ToolCall? toolCall;

  const LlmReply({required this.text, this.toolCall});
}

/// Интерфейс движка LLM. Реализации:
/// - MockLlmEngine  — правила без модели (для разработки UI)
/// - LocalQwenEngine — llama.cpp через FFI (реальная локальная Qwen2.5)
/// - CloudQwenEngine — DashScope/Ollama API (когда телефон слабый или нужен умный режим)
abstract class LlmEngine {
  Future<void> init();
  Future<LlmReply> complete(List<ChatMessage> history);
  Future<ToolResult> executeTool(ToolCall call);
  Future<void> dispose();
}
