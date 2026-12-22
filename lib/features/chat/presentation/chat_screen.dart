import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/chat_providers.dart';
import '../domain/chat_message.dart';
import '../../voice/application/voice_input_controller.dart';

/// Главный экран «Пятницы» — чат с голосовым вводом и TTS.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();  // Контроллер поля ввода
  final _scroll = ScrollController();      // Контроллер прокрутки списка

  /// Отправляет сообщение в чат.
  /// [preset] — текст для отправки (если null, берётся из поля ввода).
  void _send([String? preset]) {
    final text = preset ?? _input.text;
    if (text.trim().isEmpty) return;  // Не отправляем пустые сообщения
    
    ref.read(chatControllerProvider.notifier).sendUserMessage(text);
    _input.clear();  // Очищаем поле ввода
    
    // Прокручиваем список вниз после отправки
    WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
  }

  /// Прокручивает список сообщений вниз.
  void _toBottom() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // Иконка-логотип «Пятницы»
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Пятница', style: TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            // Кнопка очистки чата
            IconButton(
              tooltip: 'Очистить',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => ref.read(chatControllerProvider.notifier).clear(),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // === СПИСОК СООБЩЕНИЙ ===
          Expanded(
            child: _buildMessageList(state),
          ),
          // === ПАНЕЛЬ ВВОДА (микрофон + поле + отправка) ===
          _InputBar(controller: _input, onSend: _send),
        ],
      ),
    );
  }

  /// Строит список сообщений с фильтрацией tool-сообщений.
  Widget _buildMessageList(dynamic state) {
    // Оставляем только сообщения от пользователя и ассистента.
    // Tool-сообщения остаются в state для отладки, но не показываются в чате.
    final visibleMessages = state.messages
        .where((m) => m.role == ChatRole.user || m.role == ChatRole.assistant)
        .toList();

    // Если сообщений нет — показываем пустую подсказку
    if (visibleMessages.isEmpty) {
      return const _EmptyHint();
    }

    // Список сообщений + индикатор "думает" (если нужно)
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(12),
      itemCount: visibleMessages.length + (state.isThinking ? 1 : 0),
      itemBuilder: (_, i) {
        // Последний элемент — индикатор "печатает"
        if (i == visibleMessages.length) return const _TypingBubble();
        // Обычный пузырь сообщения
        return _Bubble(msg: visibleMessages[i]);
      },
    );
  }
}

// ============================================================
// Пустой экран с подсказками
// ============================================================
class _EmptyHint extends ConsumerWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const hints = ['Который час?', 'Таймер 30 секунд', 'Привет, Пятница!'];
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.spa_outlined, size: 72, color: Colors.white.withValues(alpha: .3)),
          const SizedBox(height: 12),
          Text(
            'Я Пятница. Твой локальный ассистент.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final h in hints)
                ActionChip(
                  label: Text(h),
                  onPressed: () =>
                      ref.read(chatControllerProvider.notifier).sendUserMessage(h),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Пузырёк сообщения
// ============================================================
class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.role == ChatRole.user;
    final scheme = Theme.of(context).colorScheme;

    // Цвет фона зависит от роли: пользователь — фиолетовый, ассистент — серый
    final bg = isUser
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Text(msg.content),
      ),
    );
  }
}

// ============================================================
// Индикатор «думает...»
// ============================================================
class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

// ============================================================
// Нижняя панель: микрофон + поле ввода + отправка
// ============================================================
class _InputBar extends ConsumerWidget {
  final TextEditingController controller;
  final void Function() onSend;
  const _InputBar({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Следим за состоянием голосового ввода
    final voice = ref.watch(voiceInputProvider);
    final isListening = voice.isListening;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Row(
          children: [
            // 🎤 Кнопка микрофона
            FloatingActionButton.small(
              heroTag: 'mic',
              backgroundColor: isListening ? Colors.red : null,
              onPressed: () async {
                // Инициализируем STT один раз
                final isAvailable = await voice.init();
                if (!isAvailable) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Голосовой ввод недоступен')),
                  );
                  return;
                }

                // Callback: когда распознали текст — вставляем и отправляем
                voice.onResult = (text) {
                  controller.text = text;
                  controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: text.length),
                  );
                  // Автоотправка через 500мс
                  Future.delayed(const Duration(milliseconds: 500), () {
                    onSend();
                  });
                };

                // Запускаем или останавливаем слушание
                if (isListening) {
                  await voice.stop();
                } else {
                  await voice.startListening();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Слушаю... 🎤')),
                  );
                }
              },
              child: Icon(isListening ? Icons.stop : Icons.mic),
            ),
            const SizedBox(width: 10),
            // Поле ввода текста
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Скажите Пятнице…',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Кнопка отправки
            FloatingActionButton.small(
              heroTag: 'send',
              onPressed: onSend,
              child: const Icon(Icons.arrow_upward),
            ),
          ],
        ),
      ),
    );
  }
}