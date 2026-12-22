import 'dart:convert';
import 'package:http/http.dart' as http;
import 'llm_engine.dart';
import '../../features/chat/domain/chat_message.dart';

/// LLM-движок через Ollama (работает по локальной сети)
class OllamaLlmEngine implements LlmEngine {
  final String baseUrl;
  final String model;
  final String systemPrompt;

  OllamaLlmEngine({
    required this.baseUrl,
    this.model = 'qwen2.5:1.5b',
    this.systemPrompt = '',
  });

  @override
  Future<void> init() async {}

  @override
  Future<LlmReply> complete(List<ChatMessage> history) async {
    final messages = <Map<String, String>>[];

    if (systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }

    for (final msg in history) {
      messages.add({
        'role': msg.role.name,
        'content': msg.content,
      });
    }

    final url = Uri.parse('$baseUrl/api/chat');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'model': model,
        'messages': messages,
        'stream': false,
      }),
    ).timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('Ollama error: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['message']['content'] as String;

    // Надёжный парсинг tool_call (работает и с пустыми args {})
    final toolCall = _parseToolCall(content);

    return LlmReply(
      text: toolCall != null ? '' : content,
      toolCall: toolCall,
    );
  }

  /// Ищет в тексте объект {"tool_call": {...}} и парсит его.
  /// Использует баланс скобок с учётом строк — не ломается на {} и вложенности.
  ToolCall? _parseToolCall(String content) {
    final start = content.indexOf('{"tool_call"');
    if (start == -1) return null;

    int depth = 0;
    bool inString = false;
    bool escape = false;

    for (int i = start; i < content.length; i++) {
      final ch = content[i];
      if (escape) {
        escape = false;
        continue;
      }
      if (ch == r'\') {
        escape = true;
        continue;
      }
      if (ch == '"') {
        inString = !inString;
        continue;
      }
      if (inString) continue;

      if (ch == '{') {
        depth++;
      } else if (ch == '}') {
        depth--;
        if (depth == 0) {
          final jsonStr = content.substring(start, i + 1);
          try {
            final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
            final tc = decoded['tool_call'] as Map<String, dynamic>?;
            if (tc == null) return null;
            final name = tc['name'] as String? ?? '';
            final args = (tc['args'] as Map?)?.cast<String, dynamic>() ?? {};
            return ToolCall(name, args);
          } catch (_) {
            return null;
          }
        }
      }
    }
    return null;
  }

  @override
  Future<ToolResult> executeTool(ToolCall call) async {
    throw UnimplementedError('Используй ToolExecutor');
  }

  @override
  Future<void> dispose() async {}
} 