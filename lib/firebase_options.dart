import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;

/// TEMPORARY.
///
/// The seller app is not registered as its own Android app in the Firebase
/// project yet (that needs the Firebase console), so the google-services
/// plugin cannot resolve a config for this package name. These are the
/// project's public client options, taken from the shopper app's
/// google-services.json, and both apps point at the same database anyway.
///
/// When the app is registered (Project settings > Add app > Android, package
/// com.ordr.seller, then drop google-services.json into android/app/):
///   1. delete this file
///   2. in main.dart call Firebase.initializeApp() with no options
///   3. the google-services plugin in android/app/build.gradle picks the file
///      up on its own (it is applied only when the file exists).
///
/// Nothing here is a secret: a Firebase client key is public by design, which
/// is why the database itself has to be protected by security rules.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return _shared;
    }
  }

  static const FirebaseOptions _shared = FirebaseOptions(
    apiKey: 'AIzaSyCA6fivN7bB8cTeInkYU-KvGO4qwboW09Q',
    appId: '1:375365918115:android:16ff4a7e5f6fd1a3b58e16',
    messagingSenderId: '375365918115',
    projectId: 'emart-bc47a',
    storageBucket: 'emart-bc47a.appspot.com',
  );
}
