import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/firebase_options.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('DefaultFirebaseOptions.web matches web Firebase configuration', () {
    const web = DefaultFirebaseOptions.web;

    expect(web.apiKey, 'AIzaSyDVfXn7DbcPCXjRD0GqBXaSe02sOfJvWBE');
    expect(web.authDomain, 'naiyo-d4cf5.firebaseapp.com');
    expect(web.projectId, 'naiyo-d4cf5');
    expect(web.storageBucket, 'naiyo-d4cf5.firebasestorage.app');
    expect(web.messagingSenderId, '993993427605');
    expect(web.appId, '1:993993427605:web:1fb6408df8619c5277a99c');
    expect(web.measurementId, 'G-2ZNLHVE9Y2');
  });

  test('DefaultFirebaseOptions resolves Android and iOS platforms cleanly', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(DefaultFirebaseOptions.isCurrentPlatformSupported, isTrue);
    expect(
      DefaultFirebaseOptions.currentPlatform,
      equals(DefaultFirebaseOptions.android),
    );

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(DefaultFirebaseOptions.isCurrentPlatformSupported, isTrue);
    expect(
      DefaultFirebaseOptions.currentPlatform,
      equals(DefaultFirebaseOptions.ios),
    );
  });

  test('DefaultFirebaseOptions marks unconfigured desktop platforms unsupported', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(DefaultFirebaseOptions.isCurrentPlatformSupported, isFalse);
    expect(
      () => DefaultFirebaseOptions.currentPlatform,
      throwsUnsupportedError,
    );
  });
}
