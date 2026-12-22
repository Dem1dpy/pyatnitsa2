import 'package:flutter/services.dart';
import '../contacts/contact_searcher.dart';

class NativeBridge {
  static const _channel = MethodChannel('pyatnitsa/native');

  /// Позвонить по номеру (или по имени контакта — пока заглушка)
  Future<String> callContact(String query) async {
    try {
      final result = await _channel.invokeMethod<String>('call_contact', {
        'query': query,
      });
      return result ?? 'Звонок инициирован';
    } on PlatformException catch (e) {
      return 'Ошибка звонка: ${e.message}';
    }
  }

  /// Позвонить контакту по имени (нечёткий поиск)
  Future<String> callContactByName(String name) async {
    try {
      final searcher = ContactSearcher();
      final contact = await searcher.findContact(name);

      if (contact == null) {
        return 'Контакт "$name" не найден';
      }

      final number = searcher.getPhoneNumber(contact);
      if (number == null) {
        return 'У контакта "${contact.displayName}" нет номера';
      }

      // Звоним
      final result = await _channel.invokeMethod<String>('call_contact', {
        'query': number,
      });

      return result ?? 'Звоню: ${contact.displayName}';
    } on PlatformException catch (e) {
      return 'Ошибка звонка: ${e.message}';
    } catch (e) {
      return 'Ошибка: $e';
    }
  }

  /// Отправить SMS на номер с текстом
  Future<String> sendSms(String number, String text) async {
    try {
      final result = await _channel.invokeMethod<String>('send_sms', {
        'number': number,
        'text': text,
      });
      return result ?? 'SMS отправлено';
    } on PlatformException catch (e) {
      return 'Ошибка SMS: ${e.message}';
    }
  }
}
