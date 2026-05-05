// 🔥 IMPORTANT: Replace ALL values below with your own Firebase project config.
// Go to: Firebase Console > Project Settings > Your apps > Web app > SDK setup
//
// How to generate this file automatically:
//   1. Install FlutterFire CLI: dart pub global activate flutterfire_cli
//   2. Run: flutterfire configure
//   This will auto-generate this file for all platforms.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return android;
      case TargetPlatform.iOS: return ios;
      default: return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyChUrFibIdkP1BKPJeuBg5rNCRSTnJ59os',
    appId: '1:386415040737:web:5ac457d33a684b51c53fa0',
    messagingSenderId: '386415040737',
    projectId: 'sakan-2acd6',
    authDomain: 'sakan-2acd6.firebaseapp.com',
    storageBucket: 'sakan-2acd6.firebasestorage.app',
    measurementId: 'G-EWJYNPJ4FD',
  );

  // ✏️ Replace with your Firebase Web config:

  // ✏️ Replace with your Android config (from google-services.json):
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  // ✏️ Replace with your iOS config (from GoogleService-Info.plist):
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.yourcompany.sakan',
  );
}