import 'package:flutter/material.dart';

/// Экран настроек: режим движка, модель, голос, разрешения.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        children: [
          const _SectionTitle('Движок ИИ'),
          ListTile(
            leading: const Icon(Icons.memory),
            title: const Text('Режим работы модели'),
            subtitle: const Text('Демо (без модели)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {}, // TODO: выбор Local Qwen / Cloud API
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Скачать модель'),
            subtitle: const Text('Qwen2.5-1.5B-Instruct · GGUF Q4_K_M ≈ 1.1 ГБ'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {}, // TODO: загрузка в app documents + llama.cpp init
          ),
          const Divider(),
          const _SectionTitle('Голос'),
          SwitchListTile(
            secondary: const Icon(Icons.record_voice_over),
            title: const Text('Озвучивать ответы'),
            value: true,
            onChanged: (_) {},
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('Язык распознавания'),
            subtitle: const Text('Русский (ru-RU)'),
            onTap: () {},
          ),
          const Divider(),
          const _SectionTitle('Разрешения'),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Звонки и контакты'),
            subtitle: const Text('Нужно для команд «позвони …»'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.sms),
            title: const Text('SMS'),
            subtitle: const Text('Отправка сообщений с подтверждением'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(),
          const _SectionTitle('О программе'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Пятница v0.1.0'),
            subtitle: Text('Локальный ассистент на Qwen · Android 8.0+'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
