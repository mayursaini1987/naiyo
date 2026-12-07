import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static bool get isCurrentPlatformSupported {
    if (kIsWeb) {
      return true;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDVfXn7DbcPCXjRD0GqBXaSe02sOfJvWBE',
    appId: '1:993993427605:web:1fb6408df8619c5277a99c',
    messagingSenderId: '993993427605',
    projectId: 'naiyo-d4cf5',
    authDomain: 'naiyo-d4cf5.firebaseapp.com',
    storageBucket: 'naiyo-d4cf5.firebasestorage.app',
    measurementId: 'G-2ZNLHVE9Y2',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCkR9tadPaBUuRpkgTgJcsMYZ_oyP_08Sg',
    appId: '1:993993427605:android:6addbba409540eda77a99c',
    messagingSenderId: '993993427605',
    projectId: 'naiyo-d4cf5',
    storageBucket: 'naiyo-d4cf5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCvhVpepZt03exTHvKw690can_X4V3CVlc',
    appId: '1:993993427605:ios:3d944f54cd73ac2777a99c',
    messagingSenderId: '993993427605',
    projectId: 'naiyo-d4cf5',
    storageBucket: 'naiyo-d4cf5.firebasestorage.app',
    iosBundleId: 'com.naiyo.app',
  );
}
