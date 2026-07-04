// File ini di-generate dari google-services.json
// Project: uasflutterhasnanfathir
// Generated: 2026-07-03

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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBKr8D0D8K9r8ObUPrvTE5aDlrPXDENqLg',
    appId: '1:246605259644:android:62866e3bc90a16c7757af9',
    messagingSenderId: '246605259644',
    projectId: 'dianauas-6e4d6',
    storageBucket: 'dianauas-6e4d6.firebasestorage.app',
  );
  // Web config (untuk keperluan masa depan jika diperlukan)

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBkce1QFN-ugkecU6jm3wM0-OLbT1O-MJA',
    appId: '1:246605259644:web:0169cf5e8fee52ca757af9',
    messagingSenderId: '246605259644',
    projectId: 'dianauas-6e4d6',
    authDomain: 'dianauas-6e4d6.firebaseapp.com',
    storageBucket: 'dianauas-6e4d6.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCM27GPBsokoDSB4kYY1J8nE9oEZrXsDpg',
    appId: '1:246605259644:ios:da8f2aa7955df705757af9',
    messagingSenderId: '246605259644',
    projectId: 'dianauas-6e4d6',
    storageBucket: 'dianauas-6e4d6.firebasestorage.app',
    iosBundleId: 'com.example.dianauas',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCM27GPBsokoDSB4kYY1J8nE9oEZrXsDpg',
    appId: '1:246605259644:ios:da8f2aa7955df705757af9',
    messagingSenderId: '246605259644',
    projectId: 'dianauas-6e4d6',
    storageBucket: 'dianauas-6e4d6.firebasestorage.app',
    iosBundleId: 'com.example.dianauas',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBkce1QFN-ugkecU6jm3wM0-OLbT1O-MJA',
    appId: '1:246605259644:web:51dde199aa18bbe9757af9',
    messagingSenderId: '246605259644',
    projectId: 'dianauas-6e4d6',
    authDomain: 'dianauas-6e4d6.firebaseapp.com',
    storageBucket: 'dianauas-6e4d6.firebasestorage.app',
  );
}
