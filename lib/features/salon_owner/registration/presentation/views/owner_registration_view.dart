import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/widgets/primary_button.dart';

/// Entry screen for Salon Owner Zomato-style registration & 24h verification.
class OwnerRegistrationView extends StatelessWidget {
  const OwnerRegistrationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Salon Registration')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Register your Salon on ${AppConstants.appName}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Next: Shop details & photos, staff selfies, Bank/GST/PAN KYC, service selection, and ${AppConstants.ownerVerificationSlaHours}-hour verification tracking.',
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Go to Salon Owner Dashboard',
                onPressed: () => Get.offAllNamed(AppRoutes.ownerShell),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
