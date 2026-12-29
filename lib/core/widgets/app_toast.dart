import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';

/// Brief app-wide feedback for completed API actions.
abstract final class AppToast {
  static void success(String message) => _show(
    message,
    backgroundColor: AppColorConstants.success,
    icon: Icons.check_circle_outline_rounded,
  );

  static void error(String message) => _show(
    message,
    backgroundColor: AppColorConstants.error,
    icon: Icons.error_outline_rounded,
  );

  static void _show(
    String message, {
    required Color backgroundColor,
    required IconData icon,
  }) {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.rawSnackbar(
      message: cleanMessage,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: EdgeInsets.all(16.r),
      borderRadius: 12.r,
      backgroundColor: backgroundColor,
      icon: Icon(icon, color: AppColorConstants.white),
      shouldIconPulse: false,
      isDismissible: true,
    );
  }
}
