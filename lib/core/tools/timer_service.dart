import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';

class TimerService {
  static final TimerService _instance = TimerService._internal();
  factory TimerService() => _instance;
  TimerService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final AndroidFlutterLocalNotificationsPlugin _androidPlugin =
      AndroidFlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Timer? _timer;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    final moscow = tz.getLocation('Europe/Moscow');
    tz.setLocalLocation(moscow);

    final notifStatus = await Permission.notification.request();
    print('🔔 Разрешение на уведомления: $notifStatus');

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(initSettings);

    final canExact = await _androidPlugin.canScheduleExactNotifications();
    print('⏰ Точные будильники доступны: $canExact');

    if (canExact == false) {
      print('📲 Запрашиваем разрешение на точные будильники...');
      await _androidPlugin.requestExactAlarmsPermission();
    }

    _initialized = true;
  }

  Future<void> scheduleTimer(int seconds, {String? label}) async {
    await init();

    // Отменяем предыдущий таймер, если есть
    _timer?.cancel();

    final now = DateTime.now();
    final scheduledTime = now.add(Duration(seconds: seconds));
    print('⏰ Сейчас: $now');
    print('⏰ Сработает в: $scheduledTime');

    // Используем обычный Timer
    _timer = Timer(Duration(seconds: seconds), () async {
      const androidDetails = AndroidNotificationDetails(
        'timer_channel',
        'Таймеры Пятницы',
        channelDescription: 'Уведомления о завершении таймеров',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true,
      );

      const notificationDetails = NotificationDetails(android: androidDetails);

      await _notifications.show(
        999,
        '⏰ Таймер завершён',
        label != null && label.isNotEmpty ? label : 'Время вышло!',
        notificationDetails,
      );

      print('⏰ Таймер сработал!');
    });

    print('⏰ Таймер на $seconds сек запущен через Timer');
  }
}