import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return android;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBKzAl4MDjH3btZQQHaKriM6VZvhN2r_Y',
    appId: '1:302941585705:web:0639d79db125e1a1787738',
    messagingSenderId: '302941585705',
    projectId: 'shopeasy-c8b42',
    authDomain: 'shopeasy-c8b42.firebaseapp.com',
    storageBucket: 'shopeasy-c8b42.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCfTVQT185LcOKE_bHS6Ez-hayIUsDey_g',
    appId: '1:302941585705:android:e39b7c6f2b1a278b787738',
    messagingSenderId: '302941585705',
    projectId: 'shopeasy-c8b42',
    storageBucket: 'shopeasy-c8b42.firebasestorage.app',
  );
}
