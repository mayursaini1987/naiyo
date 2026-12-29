import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Plays the Android raw alert tone (`res/raw/booking_request.mp3`) when a
/// merchant receives a new booking request.
class BookingRequestSoundService extends GetxService {
  static const String methodChannelName = 'com.naiyo.app/booking_request_sound';
  static const String soundResourceName = 'booking_request';

  static const MethodChannel _channel = MethodChannel(methodChannelName);

  Future<void> play() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('play');
    } on MissingPluginException {
      // No native handler (for example in widget tests).
    } catch (error) {
      debugPrint('BookingRequestSoundService play failed: $error');
    }
  }
}
