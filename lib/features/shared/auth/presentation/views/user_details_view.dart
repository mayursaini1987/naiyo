import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Collects basic customer details before entering the customer home shell.
class UserDetailsView extends GetView<AuthController> {
  const UserDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: controller.nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name (optional for demo)',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email (Optional)',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.cityController,
                  decoration: const InputDecoration(
                    labelText: 'City / Area',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                ),
                if (controller.errorMessage.value != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value!,
                    style: const TextStyle(color: AppColorConstants.error),
                  ),
                ],
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Complete Setup',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.submitUserDetails,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
