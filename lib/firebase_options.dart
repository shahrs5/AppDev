// Firebase config for project campus-lost-found-1c52
// (same shape as the file `flutterfire configure` generates).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB-1R8bsH6kXDMl5JCw8pgfbk20GbI3mHg',
    appId: '1:243588244576:web:d2e0e4b4ad6209169e4f05',
    messagingSenderId: '243588244576',
    projectId: 'campus-lost-found-1c52',
    authDomain: 'campus-lost-found-1c52.firebaseapp.com',
    storageBucket: 'campus-lost-found-1c52.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDn38atYgLonT-XsGWT52rsXtG7JwEKSBU',
    appId: '1:243588244576:android:1dd9c9251fb1d78f9e4f05',
    messagingSenderId: '243588244576',
    projectId: 'campus-lost-found-1c52',
    storageBucket: 'campus-lost-found-1c52.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBziEhNqYai1LugrbaB0003EQsy_SseBm8',
    appId: '1:243588244576:ios:c1a0a0308b1b172e9e4f05',
    messagingSenderId: '243588244576',
    projectId: 'campus-lost-found-1c52',
    storageBucket: 'campus-lost-found-1c52.firebasestorage.app',
    iosBundleId: 'com.example.classActivity',
  );
}
