import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

class ContactSearcher {
  /// Ищет контакт по нечёткому совпадению
  Future<Contact?> findContact(String query) async {
    // 1. Запрашиваем разрешение
    final status = await Permission.contacts.request();
    if (!status.isGranted) {
      throw Exception('Нет доступа к контактам. Включи в настройках телефона.');
    }

    // 2. Получаем все контакты с именами и телефонами
    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.name, ContactProperty.phone},
    );

    // 3. Берём только ПОСЛЕДНЕЕ слово из фразы (обычно это имя)
    final words = query.toLowerCase().trim().split(RegExp(r'\s+'));
    final targetWord = words.last;

    // 4. Извлекаем корень (отрезаем окончание)
    final stem = _extractStem(targetWord);

    // 5. Ищем контакт, имя которого содержит этот корень
for (final contact in contacts) {
  final contactName = contact.name;
  if (contactName == null) continue;
  
  final name = '${contactName.first ?? ''} ${contactName.last ?? ''}'.toLowerCase();
  
  if (name.contains(stem)) {
    return contact;
  }
}


    return null;
  }

  /// Отрезает русские окончания
  String _extractStem(String word) {
    if (word.length <= 4) return word;
    return word.substring(0, word.length - 2);
  }

  /// Получает первый номер телефона контакта
  String? getPhoneNumber(Contact contact) {
    if (contact.phones.isEmpty) return null;
    return contact.phones.first.number.replaceAll(RegExp(r'[^0-9+]'), '');
  }
}