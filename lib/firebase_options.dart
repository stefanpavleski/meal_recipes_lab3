// Конфигурација на Firebase проектот (meal-recipes-lab3-sp) за секоја платформа.
// Истиот формат како фајлот што го генерира FlutterFire CLI.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase не е конфигуриран за оваа платформа.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDCtUyleJs8_GpS1FGl8sVF7ZuQCoX2D3o',
    appId: '1:130622193639:web:57f0e65b8e89a1a6348742',
    messagingSenderId: '130622193639',
    projectId: 'meal-recipes-lab3-sp',
    authDomain: 'meal-recipes-lab3-sp.firebaseapp.com',
    storageBucket: 'meal-recipes-lab3-sp.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDE428UFGbdx-YcK0y2w0e2zdF9NMq_OfQ',
    appId: '1:130622193639:android:034e8e0a67dc2747348742',
    messagingSenderId: '130622193639',
    projectId: 'meal-recipes-lab3-sp',
    storageBucket: 'meal-recipes-lab3-sp.firebasestorage.app',
  );
}
