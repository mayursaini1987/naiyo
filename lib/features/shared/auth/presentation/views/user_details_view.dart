import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/core/utils/validators.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/viewmodels/auth_viewmodel.dart';

/// Collects basic customer details before entering the customer home shell.
class UserDetailsView extends GetView<AuthViewModel> {
  const UserDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Your Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: controller.nameController,
                    validator: (value) =>
                        Validators.requiredField(value, label: 'Full name'),
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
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
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Complete Setup',
                    isLoading: controller.isLoading.value,
                    onPressed: () {
                      if (formKey.currentState?.validate() ?? false) {
                        controller.submitUserDetails();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
