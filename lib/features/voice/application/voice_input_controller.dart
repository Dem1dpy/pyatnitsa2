import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Контроллер голосового ввода (Speech-to-Text).
/// Управляет микрофоном и распознаванием речи.
class VoiceInputController {
  final SpeechToText _stt = SpeechToText();
  bool _isInitialized = false;  // Флаг: инициализирован ли STT
  bool _isListening = false;    // Флаг: слушает ли сейчас микрофон
  String heard = '';            // Распознанный текст
  Function(String)? onResult;   // Callback: когда распознали текст
  Function(bool)? onListeningChanged;  // Callback: изменилось состояние слушания

  /// Инициализация STT-движка.
  /// Вызывается ОДИН РАЗ при старте приложения.
  Future<bool> init() async {
    if (_isInitialized) return true;  // Если уже инициализирован — выходим

    final available = await _stt.initialize(
      onStatus: (status) {
        print('🎤 STT статус: $status');
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
          onListeningChanged?.call(false);
          // Если есть распознанный текст — отправляем его
          if (heard.isNotEmpty) {
            onResult?.call(heard);
            heard = '';  // Очищаем после отправки
          }
        } else if (status == 'listening') {
          _isListening = true;
          onListeningChanged?.call(true);
        }
      },
      onError: (error) {
        print('🎤 STT ошибка: ${error.errorMsg}');
        _isListening = false;
        onListeningChanged?.call(false);
      },
    );

    _isInitialized = available;
    print('🎤 STT инициализирован: $available');
    return available;
  }

  /// Начать слушать микрофон.
  Future<void> startListening() async {
    if (!_isInitialized) {
      print('🎤 STT не инициализирован!');
      return;
    }
    if (_isListening) {
      print('🎤 Уже слушает, останавливаем...');
      await stop();
      return;
    }

    heard = '';  // Очищаем предыдущий текст

    await _stt.listen(
      onResult: _handleResult,
      listenOptions: SpeechListenOptions(
        localeId: 'ru_RU',  // Русский язык
        cancelOnError: true,
        partialResults: true,  // Показывать промежуточные результаты
        pauseFor: const Duration(seconds: 3),  // Остановить через 3 сек тишины
      ),
    );
  }

  /// Обработка результатов распознавания.
  void _handleResult(SpeechRecognitionResult r) {
    heard = r.recognizedWords;
    print('🎤 Распознано: $heard (final: ${r.finalResult})');
    
    // Если это финальный результат — отправляем через callback
    if (r.finalResult) {
      onResult?.call(heard);
      heard = '';  // Очищаем после отправки
    }
  }

  /// Остановить слушание.
  Future<void> stop() async {
    await _stt.stop();
    _isListening = false;
    onListeningChanged?.call(false);
  }

  /// Проверить, слушает ли сейчас микрофон.
  bool get isListening => _isListening;
}

/// Провайдер для Riverpod.
/// Создаёт один экземпляр VoiceInputController на всё приложение.
final voiceInputProvider = Provider((ref) => VoiceInputController());