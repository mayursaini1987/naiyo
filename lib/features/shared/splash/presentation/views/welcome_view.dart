import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/shared/splash/presentation/controllers/welcome_controller.dart';
import 'package:naiyo/features/shared/splash/presentation/views/widgets/naiyo_brand_mark.dart';
import 'package:naiyo/features/shared/splash/presentation/views/widgets/welcome_permissions_card.dart';

/// Welcome screen showcasing NAIYO value proposition, permission status, and auth entry points.
class WelcomeView extends GetView<WelcomeController> {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sandBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const NaiyoBrandMark(),
                  const Spacer(),
                  TextButton(
                    onPressed: controller.openOwnerAuth,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mutedBrown,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    child: const Text(
                      'Salon & Barber',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                height: 215,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Your Chair, Timed\n& Transparent.',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: 31,
                  height: 1.12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Discover verified barbershops nearby, lock upfront pricing, and sync your session with a single QR scan.',
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.4,
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: 22),
              Obx(
                () => WelcomePermissionsCard(
                  locationEnabled: controller.locationEnabled.value,
                  notificationsEnabled: controller.notificationsEnabled.value,
                  onLocationTap: controller.toggleLocationPermission,
                  onNotificationsTap: controller.toggleNotificationPermission,
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: controller.openCustomerAuth,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.espresso,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'Continue with Mobile Number',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Zero hidden fees · Verified studios only',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
