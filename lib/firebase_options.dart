
// File konfigurasi Firebase Sweetcakes
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase belum dikonfigurasi untuk platform ini.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBQXjrgjXUGoykPeL8zjJk8vTkSJreTw4k',
    appId: '1:373038364156:web:667748f635ce255188ee79',
    messagingSenderId: '373038364156',
    projectId: 'sweetcake-bycimuyy',
    authDomain: 'sweetcake-bycimuyy.firebaseapp.com',
    storageBucket: 'sweetcake-bycimuyy.firebasestorage.app',
    measurementId: 'G-X72JXYQ4Y0',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAPMjQWQEp760V3s5Z52xWcxk__hAo2UMg',
    appId: '1:373038364156:android:09febc6bb90173ce88ee79',
    messagingSenderId: '373038364156',
    projectId: 'sweetcake-bycimuyy',
    storageBucket: 'sweetcake-bycimuyy.firebasestorage.app',
  );
}
