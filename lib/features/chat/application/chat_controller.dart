import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/llm/llm_engine.dart';
import '../../../core/llm/smart_engine_selector.dart';
import '../../../core/tools/tool_executor.dart';
import '../../../core/tts/tts_service.dart';  
import '../domain/chat_message.dart';
import '../domain/chat_state.dart';

/// Контроллер чата — управляет всей логикой диалога.
/// Наследуется от StateNotifier, чтобы автоматически уведомлять UI
/// об изменениях состояния (новые сообщения, индикатор "думает").
class ChatController extends StateNotifier<ChatState> {
  final SmartEngineSelector _selector;
  final ToolExecutor _tools = ToolExecutor();
  final TtsService _tts = TtsService();  // ← ДОБАВЛЕНО: экземпляр TTS-сервиса
  LlmEngine? _engine; // Движок будет выбран при первом сообщении

  ChatController(this._selector) : super(ChatState());

  /// Получает движок (выбирает один раз и запоминает).
  /// Первый вызов идёт через селектор (Ollama/Mock/Cloud),
  /// все последующие используют закэшированный движок.
  Future<LlmEngine> _getEngine() async {
    print('⚙️ _getEngine вызван, _engine = $_engine');
    if (_engine == null) {
      print('⚙️ Движок не выбран, вызываем селектор...');
      _engine = await _selector.selectEngine();
      print('⚙️ Выбран движок: ${_engine.runtimeType}');
    }
    return _engine!;
  }

  /// Отправляет сообщение пользователя и получает ответ.
  /// Это главная функция всего чата — она связывает UI, LLM и инструменты.
  Future<void> sendUserMessage(String text) async {
    // Игнорируем пустые сообщения и повторные нажатия во время "думания"
    if (text.trim().isEmpty || state.isThinking) return;

    // Добавляем сообщение пользователя в историю
    final history = [...state.messages, ChatMessage.user(text)];
    state = state.copyWith(messages: history, isThinking: true);

    try {
      // Получаем движок (Ollama дома, Mock вне дома)
      final engine = await _getEngine();
      
      // Отправляем историю в LLM и ждём ответ
      final reply = await engine.complete(history);

      // === ВЕТКА 1: Модель вызвала инструмент (tool_call) ===
      if (reply.toolCall != null) {
        final call = reply.toolCall!;
        print('🔧 Tool call: ${call.name} with args: ${call.args}');

        // Добавляем в историю запись о вызове инструмента (скрыта из UI)
        final updated = [...history, ChatMessage.toolCall(call.name, call.args)];
        state = state.copyWith(messages: updated);

        // Выполняем инструмент (звонок, SMS, таймер и т.д.)
        final result = await _tools.execute(call);
        print('🔧 Tool result: ${result.summary}');

        // Добавляем результат инструмента в историю (тоже скрыт из UI)
        state = state.copyWith(
          messages: [...updated, ChatMessage.tool(result.summary)],
          isThinking: false,
        );
      } 
      // === ВЕТКА 2: Модель вернула обычный текстовый ответ ===
      else {
        // Добавляем ответ ассистента в историю
        state = state.copyWith(
          messages: [...history, ChatMessage.assistant(reply.text)],
          isThinking: false,
        );

        // 🔊 ОЗВУЧИВАЕМ ответ (если текст не пустой)
        _tts.speak(reply.text);
      }
    } catch (e) {
      // === ВЕТКА 3: Произошла ошибка (сеть, Ollama упала и т.д.) ===
      final errorMsg = 'Упс, что-то сломалось: $e';
      state = state.copyWith(
        messages: [...history, ChatMessage.assistant(errorMsg)],
        isThinking: false,
      );

      // 🔊 Озвучиваем ошибку, чтобы пользователь услышал даже без взгляда на экран
      _tts.speak(errorMsg);
    }
  }

  /// Очищает чат и сбрасывает закэшированный движок.
  /// При следующем сообщении селектор выберет движок заново
  /// (полезно при смене сети: дом → кафе → дом).
  void clear() {
    _engine = null;  
    state = const ChatState();
  }
}