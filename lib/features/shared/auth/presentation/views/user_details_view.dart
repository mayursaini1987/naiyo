import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/core/widgets/profile_form_fields.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Collects shared mandatory profile details (full name, gender, age, and city/area)
/// and an optional profile photo for Consumers and Salon Merchants before branching
/// to role-specific screens.
class UserDetailsView extends StatefulWidget {
  const UserDetailsView({super.key});

  @override
  State<UserDetailsView> createState() => _UserDetailsViewState();
}

class _UserDetailsViewState extends State<UserDetailsView> {
  AuthController get controller => Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  bool _hasSubmitted = false;
  late final bool _skipForCompletedConsumer;

  @override
  void initState() {
    super.initState();
    _skipForCompletedConsumer = controller.shouldSkipUserDetailsForConsumer;
    if (_skipForCompletedConsumer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          controller.redirectCompletedConsumerFromUserDetails();
        }
      });
    }
  }

  Future<void> _pickLocation() async {
    final result = await Get.toNamed<dynamic>(
      AppRoutes.locationAccess,
      arguments: const {'returnResult': true},
    );
    if (result is String && result.trim().isNotEmpty) {
      controller.cityController.text = result.trim();
      controller.clearError();
      if (_hasSubmitted) {
        _formKey.currentState?.validate();
      }
    }
  }

  void _onCompleteSetup() {
    setState(() => _hasSubmitted = true);
    final formValid = _formKey.currentState?.validate() ?? false;
    final genderValid =
        ProfileValidators.validateGender(controller.selectedGender.value) ==
        null;
    if (!formValid || !genderValid) return;
    controller.submitUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    if (_skipForCompletedConsumer) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.r),
          child: Obx(
            () => Form(
              key: _formKey,
              autovalidateMode: _hasSubmitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfilePhotoPickerField(
                    initial: controller.profileInitial,
                    selectedPhoto: controller.selectedProfilePhoto.value,
                    existingPhotoUrl: controller.profilePhotoUrl.value,
                    onPhotoSelected: controller.setSelectedProfilePhoto,
                    onRemovePhoto: controller.clearProfilePhoto,
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: controller.nameController,
                    onChanged: (_) => controller.clearError(),
                    style: TextStyle(fontSize: AppFontSizes.body.sp),
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      hintText: 'Enter your full name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: ProfileValidators.validateFullName,
                  ),
                  SizedBox(height: 16.h),
                  GenderIdentitySelector(
                    selectedGender: controller.selectedGender.value,
                    onChanged: controller.selectGender,
                    errorText: _hasSubmitted
                        ? ProfileValidators.validateGender(
                            controller.selectedGender.value,
                          )
                        : null,
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: controller.ageController,
                    onChanged: (_) => controller.clearError(),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(fontSize: AppFontSizes.body.sp),
                    decoration: const InputDecoration(
                      labelText: 'Age *',
                      hintText: 'Enter your age',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                    validator: ProfileValidators.validateAgeText,
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: controller.cityController,
                    onChanged: (_) => controller.clearError(),
                    style: TextStyle(fontSize: AppFontSizes.body.sp),
                    decoration: InputDecoration(
                      labelText: 'City / Area *',
                      hintText: 'Enter your city or area',
                      prefixIcon: const Icon(Icons.location_city_outlined),
                      suffixIcon: TextButton(
                        onPressed: _pickLocation,
                        child: const Text('Detect'),
                      ),
                    ),
                    validator: ProfileValidators.validateCityOrArea,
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
                    onPressed: _onCompleteSetup,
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
