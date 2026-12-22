import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'ollama_llm_engine.dart';
import 'mock_llm_engine.dart';
import 'llm_engine.dart';

class SmartEngineSelector {
  final String homeWifiSsid;
  final String ollamaBaseUrl;
  final String systemPrompt;

  SmartEngineSelector({
    required this.homeWifiSsid,
    required this.ollamaBaseUrl,
    required this.systemPrompt,
  });

  Future<LlmEngine> selectEngine() async {
    final connectivity = Connectivity();
    final results = await connectivity.checkConnectivity();
    print('📡 Типы подключения: $results');

    // Получаем имя Wi-Fi
    final wifiName = await NetworkInfo().getWifiName();
    print('📶 Имя Wi-Fi: "$wifiName"');
    print('🎯 Ожидаем: "$homeWifiSsid"');

    for (final result in results) {
      if (result == ConnectivityResult.wifi) {
        if (wifiName != null && 
            wifiName.replaceAll('"', '').toLowerCase().contains(homeWifiSsid.toLowerCase())) {
          print('🏠 Домашний Wi-Fi → Ollama');
          return OllamaLlmEngine(
            baseUrl: ollamaBaseUrl,
            model: 'qwen2.5:1.5b',
            systemPrompt: systemPrompt,
          );
        }
      }
    }

    print('📴 Не домашний Wi-Fi → Mock');
    return MockLlmEngine();
  }
}