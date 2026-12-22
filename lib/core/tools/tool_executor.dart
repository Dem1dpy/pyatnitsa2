import '../llm/llm_engine.dart';
import '../native_bridge/native_bridge.dart';
import 'timer_service.dart';  // ← добавь эту строку

class ToolExecutor {
  final NativeBridge _bridge = NativeBridge();
  final TimerService _timer = TimerService();  // ← добавь эту строку

  Future<ToolResult> execute(ToolCall call) async {
    switch (call.name) {
      case 'set_timer':
        final seconds = call.args['seconds'] as int? ?? 30;
        final label = call.args['label'] as String?;
        await _timer.scheduleTimer(seconds, label: label);
        return ToolResult(true, 'Таймер на $seconds сек запущен');
      
      case 'call_contact':
        final query = call.args['query'] as String;
        final result = await _bridge.callContactByName(query);
        return ToolResult(true, result);
      
      case 'send_sms':
        final number = call.args['number'] as String? ?? '+79001234567';
        final text = call.args['text'] as String? ?? call.args['query'] as String? ?? 'Тест';
        final result = await _bridge.sendSms(number, text);
        return ToolResult(true, result);
      
      case 'get_time':
        final now = DateTime.now();
        return ToolResult(true, 'Сейчас ${now.hour}:${now.minute.toString().padLeft(2, '0')}');
      
      default:
        return ToolResult(false, 'Неизвестный инструмент: ${call.name}');
    }
  }
}