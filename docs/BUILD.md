# Пятница — сборка и запуск (для тех, кто знает Kotlin, но не знает Flutter)

## 1. Установка инструментов (один раз)

1. **Flutter SDK**: https://docs.flutter.dev/get-started/install/windows
   ```bash
   flutter doctor
   ```
   Должно быть: `[✓] Flutter`, `[✓] Android toolchain` (Android Studio уже ставьте с SDK).
2. **Android Studio** — нужен только для SDK/эмулятора; сам проект открываем в VS Code или Android Studio как папку `pyatnitsa/`.

## 2. Первый запуск проекта

```bash
cd pyatnitsa
flutter create --platforms=android --org ru.pyatnitsa --project-name pyatnitsa .
# команда добавит недостающие android/* файлы, НЕ затирая наши MainActivity.kt / Manifest
flutter pub get
flutter run          # телефон по USB (включи "Отладка по USB") или эмулятор
```

> ⚠️ Если `flutter create` перезапишет `AndroidManifest.xml` или `MainActivity.kt` —
> просто верни наши версии из git: `git checkout -- android/` после первого create,
> либо сделай create во временной папке и скопируй оттуда `android/gradle*`, `build.gradle`.

## 3. Что уже работает сразу после запуска

- Экран чата «Пятница» + настройки (тёмная тема, Material 3)
- Демо-движок `MockLlmEngine`: понимает «который час», «таймер 30 секунд»,
  «позвони …», «напиши смс …» — без всякой модели, для проверки UI.
- Нативный мост `ru.pyatnitsa.app/device` (Kotlin): реальные звонки через dialer,
  SMS через системный экран, таймер Clock app, открытие приложений, статы устройства.

## 4. Подключение настоящей Qwen (следующий шаг)

### Вариант А — локально (llama.cpp + FFI)
1. Скачай GGUF-модель, например `qwen2.5-1.5b-instruct-q4_k_m.gguf` (~1.1 ГБ)
   с HuggingFace (bartowski/mlabonne кванты) → положи в `assets/models/`
   или скачивай в приложении в app documents.
2. Собери llama.cpp для `arm64-v8a` (NDK r26+), положи `.so` в `android/app/src/main/jniLibs/arm64-v8a/`.
3. Dart-обвязка: пакет `flutter_llama_cpp` (community) или свой FFI через `dart:ffi` —
   реализуй класс `LocalQwenEngine implements LlmEngine`.
4. Память: 1.5B Q4 ≈ 1.3–1.8 ГБ RAM при генерации, ~8–15 ток/сек на Snapdragon 8-series.
   На слабых (4 ГБ RAM) — бери Qwen2.5-0.5B или облачный режим.

### Вариант Б — облако (проще всего начать)
Реализуй `CloudQwenEngine implements LlmEngine` через DashScope API (Qwen) или
бесплатный OpenRouter. Ключ храни в `--dart-define=QWEN_KEY=...`, не в коде.

Переключение движка — в `chat_providers.dart` (одна строка).

## 5. Структура

```
lib/
  core/
    llm/            интерфейс LlmEngine + MockLlmEngine (+ будущие Local/Cloud)
    native_bridge/  MethodChannel-клиент
  features/
    chat/           экран, контроллер, модель сообщения
    settings/       экран настроек
    voice/          (следующий шаг) speech_to_text + flutter_tts
    tools/          реестр инструментов для промпта
android/app/src/main/kotlin/ru/pyatnitsa/app/
  MainActivity.kt   регистрация канала
  DeviceActions.kt  звонки/SMS/таймер/приложения/статы
assets/prompts/system_prompt_ru.txt  — промпт Пятницы с JSON-протоколом tools
```

## 6. Требования к устройству
Android 8.0+ (API 26). Локальная модель — arm64-v8a. Голосовой ввод:
нужны Google Speech Services или offline-распознавание (подключим в voice/).
