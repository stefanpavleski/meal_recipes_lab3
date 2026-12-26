import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_settings.dart';
import 'navigation_service.dart';

/// Локални нотификации: дневен потсетник за рандом рецептот на денот
/// и прикажување на push пораките додека апликацијата е отворена.
class NotificationService extends ChangeNotifier {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const reminderTitle = 'Рецепт на денот 🍽️';
  static const reminderBody =
      'Отвори ја апликацијата и види го денешниот рандом рецепт!';

  static const _reminderId = 1;
  static const _instantId = 2;
  static const _payload = 'random_recipe';

  static const _enabledKey = 'reminder_enabled';
  static const _hourKey = 'reminder_hour';
  static const _minuteKey = 'reminder_minute';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      channelDescription: 'Дневен потсетник за рандом рецептот на денот',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final _plugin = FlutterLocalNotificationsPlugin();

  ReminderSettings _settings = const ReminderSettings();
  bool _ready = false;
  Timer? _webTimer;

  ReminderSettings get settings => _settings;

  /// Нотификациите се поддржани на Android и во browser.
  bool get isSupported =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _settings = ReminderSettings(
      enabled: prefs.getBool(_enabledKey) ?? false,
      hour: prefs.getInt(_hourKey) ?? 12,
      minute: prefs.getInt(_minuteKey) ?? 0,
    );

    if (!isSupported) return;

    try {
      if (!kIsWeb) {
        tz_data.initializeTimeZones();
        final timezone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(timezone.identifier));
      }

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (_) =>
            NavigationService.openRandomRecipe(),
      );
      _ready = true;

      // Апликацијата е отворена со клик на нотификација.
      if (!kIsWeb) {
        final launch = await _plugin.getNotificationAppLaunchDetails();
        if (launch?.didNotificationLaunchApp ?? false) {
          NavigationService.openRandomRecipe();
        }
      }

      await _applySchedule();
    } catch (e) {
      debugPrint('Нотификациите не се иницијализирани: $e');
    }
  }

  /// Бара дозвола за нотификации. Мора да се повика на клик од корисникот.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    if (kIsWeb) {
      final web = _plugin
          .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin
          >();
      return await web?.requestNotificationsPermission() ?? false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  /// Ја прикажува нотификацијата веднаш (тест и push во foreground).
  Future<void> showNow({String? title, String? body}) async {
    if (!_ready) return;
    await _plugin.show(
      id: _instantId,
      title: title ?? reminderTitle,
      body: body ?? reminderBody,
      notificationDetails: _details,
      payload: _payload,
    );
  }

  Future<void> updateSettings(ReminderSettings settings) async {
    _settings = settings;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, settings.enabled);
    await prefs.setInt(_hourKey, settings.hour);
    await prefs.setInt(_minuteKey, settings.minute);

    await _applySchedule();
  }

  Future<void> _applySchedule() async {
    if (!_ready) return;

    _webTimer?.cancel();
    if (!kIsWeb) await _plugin.cancel(id: _reminderId);
    if (!_settings.enabled) return;

    if (kIsWeb) {
      // Browser-от не поддржува закажани нотификации, па потсетникот се
      // прикажува додека апликацијата е отворена.
      _webTimer = Timer(_untilNextReminder(), () async {
        await showNow();
        await _applySchedule();
      });
      return;
    }

    // Се повторува секој ден во избраното време, и кога апликацијата е затворена.
    await _plugin.zonedSchedule(
      id: _reminderId,
      title: reminderTitle,
      body: reminderBody,
      scheduledDate: tz.TZDateTime.from(_nextReminder(), tz.local),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: _payload,
    );
  }

  Duration _untilNextReminder() => _nextReminder().difference(DateTime.now());

  /// Следното појавување на избраното време (денес или утре).
  DateTime _nextReminder() {
    final now = DateTime.now();
    var next = DateTime(
      now.year,
      now.month,
      now.day,
      _settings.hour,
      _settings.minute,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }
}
