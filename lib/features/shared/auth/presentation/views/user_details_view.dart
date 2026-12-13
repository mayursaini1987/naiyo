import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Collects basic consumer details before entering the consumer home shell.
class UserDetailsView extends GetView<AuthController> {
  const UserDetailsView({super.key});

  Future<void> _pickLocation() async {
    final result = await Get.toNamed<dynamic>(
      AppRoutes.locationAccess,
      arguments: const {'returnResult': true},
    );
    if (result is String && result.trim().isNotEmpty) {
      controller.cityController.text = result.trim();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.r),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: controller.nameController,
                  style: TextStyle(fontSize: AppFontSizes.body.sp),
                  decoration: const InputDecoration(
                    labelText: 'Full Name (optional for demo)',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(fontSize: AppFontSizes.body.sp),
                  decoration: const InputDecoration(
                    labelText: 'Email (Optional)',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: controller.cityController,
                  style: TextStyle(fontSize: AppFontSizes.body.sp),
                  decoration: InputDecoration(
                    labelText: 'City / Area',
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    suffixIcon: TextButton(
                      onPressed: _pickLocation,
                      child: const Text('Detect'),
                    ),
                  ),
                ),
                if (controller.errorMessage.value != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    controller.errorMessage.value!,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.error,
                    ),
                  ),
                ],
                SizedBox(height: 24.h),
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
