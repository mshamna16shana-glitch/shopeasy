import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBKzAl4MDjH3btZQQHaKriM6VZvhN2r_Y',
    appId: '1:302941585705:web:0639d79db125e1a1787738',
    messagingSenderId: '302941585705',
    projectId: 'shopeasy-c8b42',
    authDomain: 'shopeasy-c8b42.firebaseapp.com',
    storageBucket: 'shopeasy-c8b42.firebasestorage.app',
  );
}