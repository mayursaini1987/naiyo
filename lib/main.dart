import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = await SharedPreferences.getInstance();
    if (!Get.isRegistered<StorageService>()) {
      Get.put<StorageService>(
        SharedPreferencesStorageService(prefs),
        permanent: true,
      );
    }
  } catch (error) {
    debugPrint('SharedPreferences initialization skipped: $error');
  }
  FirebaseAnalytics? analytics;
  if (DefaultFirebaseOptions.isCurrentPlatformSupported) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    try {
      final firebaseAnalytics = FirebaseAnalytics.instance;
      if (await firebaseAnalytics.isSupported()) {
        analytics = firebaseAnalytics;
        await analytics.logAppOpen();
      }
    } catch (error) {
      debugPrint('Firebase Analytics initialization skipped: $error');
    }
  }
  runApp(NaiyoApp(analytics: analytics));
}

class NaiyoApp extends StatelessWidget {
  const NaiyoApp({super.key, this.analytics});

  final FirebaseAnalytics? analytics;

  static double _resolveFontSize(num fontSize, ScreenUtil instance) {
    final scale = instance.scaleWidth < instance.scaleHeight
        ? instance.scaleWidth
        : instance.scaleHeight;
    return fontSize * scale.clamp(0.85, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final activeAnalytics = analytics;
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: _resolveFontSize,
      builder: (context, child) {
        return GetMaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          initialBinding: InitialBinding(),
          initialRoute: AppRoutes.splash,
          getPages: AppPages.routes,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: mediaQuery.textScaler.clamp(
                  minScaleFactor: 0.9,
                  maxScaleFactor: 1.0,
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          navigatorObservers: [
            if (activeAnalytics != null)
              FirebaseAnalyticsObserver(analytics: activeAnalytics),
          ],
        );
      },
    );
  }
}
