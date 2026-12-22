import 'package:flutter_tts/flutter_tts.dart';

/// Сервис для озвучки текста (Text-to-Speech).
/// Использует системный синтезатор речи Android/iOS.
class TtsService {
  // === ОДИНОЧКА (Singleton) ===
  // Гарантирует, что существует только один экземпляр сервиса.
  // Это важно, потому что TTS-движок занимает ресурсы системы.
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _tts = FlutterTts();  // Экземпляр TTS-движка
  bool _initialized = false;              // Флаг инициализации
  bool _enabled = true;                   // Включена ли озвучка (можно выключить)

  /// Инициализация TTS-движка.
  /// Вызывается один раз при старте приложения.
  Future<void> init() async {
    if (_initialized) return;  // Если уже инициализирован — выходим

    // Настраиваем параметры речи
    await _tts.setLanguage('ru-RU');      // Русский язык
    await _tts.setSpeechRate(0.5);        // Скорость речи (0.5 = нормально, 1.0 = быстро)
    await _tts.setVolume(1.0);            // Громкость (0.0 - 1.0)
    await _tts.setPitch(1.0);             // Тон голоса (1.0 = нормально)

    _initialized = true;
    print('🔊 TTS инициализирован');
  }

  /// Включить/выключить озвучку.
  void setEnabled(bool enabled) {
    _enabled = enabled;
    print('🔊 Озвучка ${enabled ? "включена" : "выключена"}');
  }

  /// Проверить, включена ли озвучка.
  bool get isEnabled => _enabled;

  /// Озвучить текст.
  /// Если озвучка выключена или текст пустой — ничего не делаем.
  Future<void> speak(String text) async {
    // Проверяем, что сервис инициализирован и озвучка включена
    if (!_enabled || !_initialized) return;

    // Очищаем текст от служебных символов и JSON
    // (например, если модель вернула {"tool_call": ...}, мы это не озвучиваем)
    final cleanText = text
        .replaceAll(RegExp(r'\{.*?\}'), '')  // Убираем {...}
        .replaceAll(RegExp(r'<.*?>'), '')    // Убираем <...>
        .trim();                             // Убираем пробелы по краям

    // Если после очистки текст пустой — не озвучиваем
    if (cleanText.isEmpty) return;

    // Озвучиваем
    await _tts.speak(cleanText);
    print('🔊 Озвучка: $cleanText');
  }

  /// Остановить текущую озвучку.
  Future<void> stop() async {
    await _tts.stop();
  }

  /// Освободить ресурсы (вызывается при закрытии приложения).
  Future<void> dispose() async {
    await _tts.stop();
  }
}