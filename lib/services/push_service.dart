import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'navigation_service.dart';
import 'notification_service.dart';

/// Се извршува кога ќе пристигне push порака додека апликацијата е затворена.
/// Нотификацијата ја прикажува системот; тука само се иницијализира Firebase.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Firebase Cloud Messaging: push нотификации за рецептот на денот.
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  /// Тема на која се испраќа дневната push порака од Firebase конзолата.
  static const topic = 'daily_recipe';

  /// Web Push сертификат (Firebase Console > Project settings > Cloud Messaging).
  static const _webVapidKey = String.fromEnvironment('FCM_VAPID_KEY');

  bool _ready = false;

  bool get isReady => _ready;

  Future<void> init() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
      }

      // Порака додека апликацијата е отворена: прикажи ја како нотификација.
      FirebaseMessaging.onMessage.listen((message) {
        NotificationService.instance.showNow(
          title: message.notification?.title,
          body: message.notification?.body,
        );
      });

      // Клик на push нотификација го отвора рецептот на денот.
      FirebaseMessaging.onMessageOpenedApp.listen(
        (_) => NavigationService.openRandomRecipe(),
      );
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) NavigationService.openRandomRecipe();

      _ready = true;
    } catch (e) {
      debugPrint('Firebase не е иницијализиран: $e');
    }
  }

  /// Бара дозвола и го регистрира уредот за push пораки: на Android преку
  /// темата [topic], а во browser преку Web Push сертификатот.
  Future<void> register() async {
    if (!_ready) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      if (kIsWeb) {
        if (_webVapidKey.isNotEmpty) {
          await messaging.register(vapidKey: _webVapidKey);
        }
        return;
      }

      await messaging.subscribeToTopic(topic);
    } catch (e) {
      debugPrint('FCM регистрацијата не успеа: $e');
    }
  }

  Future<void> unregister() async {
    if (!_ready || kIsWeb) return;
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
    } catch (e) {
      debugPrint('FCM одјавата не успеа: $e');
    }
  }
}
