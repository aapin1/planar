// File generated based on Firebase configuration
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default Firebase configuration options for your app
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    // Add other platforms if needed
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyDxNX3y4OUYQP-mAgFNtul2k8xuukTEyxg",
    authDomain: "sigil-a5a2d.firebaseapp.com",
    projectId: "sigil-a5a2d",
    storageBucket: "sigil-a5a2d.firebasestorage.app",
    messagingSenderId: "1087230067111",
    appId: "1:1087230067111:web:ca782b2fe59c37e4f43682",
    measurementId: "G-7TJHG91HXY",
  );
}
