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
      default:
        // Windows / Linux — fall back to web config for desktop testing
        return web;
    }
  }

  /// Web app config (registered in Firebase console)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCetrNQ1Z8EMlzcVI8dALBmWAqxyQdTud8',
    authDomain: 'taskmanagerapp-cc7a6.firebaseapp.com',
    projectId: 'taskmanagerapp-cc7a6',
    storageBucket: 'taskmanagerapp-cc7a6.firebasestorage.app',
    messagingSenderId: '142234882537',
    appId: '1:142234882537:web:3ce5c0574f34eae7c43b78',
    measurementId: 'G-6X1BWHQ4V6',
  );

  /// Android — uses the same project; register an Android app in Firebase
  /// console and replace appId with the native one for production.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCetrNQ1Z8EMlzcVI8dALBmWAqxyQdTud8',
    projectId: 'taskmanagerapp-cc7a6',
    storageBucket: 'taskmanagerapp-cc7a6.firebasestorage.app',
    messagingSenderId: '142234882537',
    appId: '1:142234882537:web:3ce5c0574f34eae7c43b78',
  );

  /// iOS — uses the same project; register an iOS app in Firebase
  /// console and replace appId + iosBundleId for production.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCetrNQ1Z8EMlzcVI8dALBmWAqxyQdTud8',
    projectId: 'taskmanagerapp-cc7a6',
    storageBucket: 'taskmanagerapp-cc7a6.firebasestorage.app',
    messagingSenderId: '142234882537',
    appId: '1:142234882537:web:3ce5c0574f34eae7c43b78',
    iosBundleId: 'com.example.flutterApplicationProfessionaltask',
  );

  /// macOS — same as iOS for desktop testing.
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCetrNQ1Z8EMlzcVI8dALBmWAqxyQdTud8',
    projectId: 'taskmanagerapp-cc7a6',
    storageBucket: 'taskmanagerapp-cc7a6.firebasestorage.app',
    messagingSenderId: '142234882537',
    appId: '1:142234882537:web:3ce5c0574f34eae7c43b78',
    iosBundleId: 'com.example.flutterApplicationProfessionaltask',
  );

  /// Returns true when real Firebase credentials are configured.
  static bool get isConfigured {
    final options = currentPlatform;
    return options.apiKey.isNotEmpty &&
        !options.apiKey.startsWith('demo-') &&
        options.appId.isNotEmpty &&
        !options.appId.startsWith('demo-') &&
        options.projectId.isNotEmpty &&
        !options.projectId.startsWith('demo-');
  }
}
