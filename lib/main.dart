import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/tools/timer_service.dart';
import 'core/tts/tts_service.dart';  // ← ДОБАВЬ ЭТУ СТРОКУ
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализируем таймер
  await TimerService().init();
  
  // Инициализируем TTS (озвучку)
  await TtsService().init();  // ← ДОБАВЬ ЭТУ СТРОКУ
  
  runApp(
    const ProviderScope(
      child: PyatnitsaApp(),
    ),
  );
}