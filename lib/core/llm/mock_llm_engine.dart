import 'dart:async';
import 'package:pyatnitsa/features/chat/domain/chat_message.dart';
import 'llm_engine.dart';

/// Заглушка LLM на правилах — позволяет собрать и протестировать UI,
/// пока llama.cpp / API ещё не подключены.
/// Понимает: приветствие, время, таймер, звонок, SMS (эмуляция tool-call).
class MockLlmEngine implements LlmEngine {
  @override
  Future<void> init() async {}

  @override
  Future<LlmReply> complete(List<ChatMessage> history) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final last = history.lastWhere(
      (m) => m.role == ChatRole.user,
      orElse: () => history.last,
    );
    final t = last.content.toLowerCase();

    final idx = history.lastIndexOf(last);
    final toolResult = history
        .skip(idx + 1)
        .where((m) => m.role == ChatRole.tool)
        .map((m) => m.content)
        .lastOrNull;
    if (toolResult != null && toolResult.isNotEmpty) {
      return LlmReply(text: 'Готово! 👌 $toolResult');
    }

    if (t.contains('таймер') || t.contains('timer')) {
      final secs = RegExp(r'(\d+)').firstMatch(t)?.group(1) ?? '30';
      return LlmReply(
        text: '',
        toolCall: ToolCall('set_timer', {'seconds': int.tryParse(secs) ?? 30}),
      );
    }
    if (t.contains('позвони') || t.contains('звонок')) {
      return LlmReply(
        text: '',
        toolCall: ToolCall('call_contact', {'query': last.content}),
      );
    }
    if (t.contains('смс') || t.contains('сообщение напиши')) {
      return LlmReply(
        text: '',
        toolCall: ToolCall('send_sms', {'query': last.content}),
      );
    }
    if (t.contains('который час') || t.contains('сколько времени')) {
      final now = DateTime.now();
      return LlmReply(
        text: 'Сейчас ${now.hour}:${now.minute.toString().padLeft(2, "0")}.',
      );
    }
    if (t.contains('привет') || t.contains('пятниц')) {
      return const LlmReply(
        text: 'Привет! Я Пятница. Могу поставить таймер, позвонить, '
            'отправить SMS или просто поболтать. Что нужно?',
      );
    }
    return LlmReply(
      text: 'Пока я работаю в демо-режиме (без модели). '
          'Подключу Qwen — и стану умнее. А сейчас умею: '
          '"который час", "таймер 30 секунд", "позвони ...", "напиши смс ...".\n\n'
          'Ты сказал: "${last.content}"',
    );
  }

  @override
  Future<ToolResult> executeTool(ToolCall call) async {
    throw UnimplementedError('Используй ToolExecutor');
  }

  @override
  Future<void> dispose() async {}
}