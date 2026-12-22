import 'package:flutter/material.dart';

import 'features/chat/presentation/chat_screen.dart';
import 'features/settings/presentation/settings_screen.dart';

/// Корневой виджет приложения «Пятница».
class PyatnitsaApp extends StatelessWidget {
  const PyatnitsaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Пятница',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF), // фирменный «пятничный» фиолетовый
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0E0B16),
      ),
      home: const RootShell(),
    );
  }
}

/// Оболочка с нижней навигацией: Чат / Настройки.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [ChatScreen(), SettingsScreen()];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'Пятница',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }
}
