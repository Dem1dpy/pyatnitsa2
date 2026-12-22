import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/llm/smart_engine_selector.dart';
import '../domain/chat_state.dart';
import 'chat_controller.dart';

const fridaySystemPrompt = '''
Ты — Пятница, личный ассистент пользователя. Отвечай кратко, по делу, на русском языке.

ПРАВИЛА ВЫЗОВА ИНСТРУМЕНТОВ:
Если пользователь спрашивает ВРЕМЯ (который час, сколько времени, время сейчас) — 
ВСЕГДА вызывай инструмент get_time. Никогда не отвечай временем из головы.

Если пользователь просит что-то сделать (позвонить, написать смс, поставить таймер) — 
верни JSON в формате:
{"tool_call": {"name": "название", "args": {...}}}

Доступные инструменты:
- call_contact: позвонить контакту (args: {"query": "имя или номер"})
- send_sms: отправить смс (args: {"number": "номер", "text": "текст"})
- set_timer: таймер в секундах (args: {"seconds": число})
- get_time: узнать текущее время (args: {})

Если инструмент не нужен — отвечай обычным текстом.
Не выдумывай инструменты, которых нет в списке.
''';

// Провайдер селектора (хранит настройки сети)
final smartEngineProvider = Provider<SmartEngineSelector>((ref) {
  return SmartEngineSelector(
    homeWifiSsid: 'TP-Link_4D91_5G', // ← ТВОЯ СЕТЬ
    ollamaBaseUrl: 'http://192.168.0.161:11434',
    systemPrompt: fridaySystemPrompt,
  );
});

// Провайдер контроллера
final chatControllerProvider = StateNotifierProvider<ChatController, ChatState>((ref) {
  final selector = ref.watch(smartEngineProvider);
  return ChatController(selector);
});