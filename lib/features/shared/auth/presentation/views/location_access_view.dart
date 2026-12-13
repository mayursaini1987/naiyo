import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/location_access_illustration.dart';

/// Prompts the user to grant location access or enter their location manually.
class LocationAccessView extends GetView<AuthController> {
  const LocationAccessView({super.key});

  bool get _returnResult {
    final args = Get.arguments;
    return args is Map && args['returnResult'] == true;
  }

  @override
  Widget build(BuildContext context) {
    final returnResult = _returnResult;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (returnResult && Navigator.of(context).canPop()) ...[
                          SizedBox(height: 16.h),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AuthBackButton(
                              onTap: () => Get.back<void>(),
                            ),
                          ),
                        ],
                        const Spacer(flex: 3),
                        SizedBox(
                          height: 240.h,
                          child: const Center(
                            child: LocationAccessIllustration(),
                          ),
                        ),
                        SizedBox(height: 36.h),
                        Text(
                          'What is Your Location?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AuthViewPalette.textDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'We need to know your location in order to suggest\nnearby services.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            color: AuthViewPalette.textGrey,
                            height: 1.45,
                          ),
                        ),
                        if (controller.errorMessage.value != null) ...[
                          SizedBox(height: 16.h),
                          Text(
                            controller.errorMessage.value!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                        SizedBox(height: 36.h),
                        AuthPrimaryButton(
                          label: 'Allow Location Access',
                          isLoading: controller.isLoading.value,
                          onPressed: () => controller.allowLocationAccess(
                            returnResult: returnResult,
                          ),
                        ),
                        SizedBox(height: 22.h),
                        Center(
                          child: TextButton(
                            onPressed: controller.isLoading.value
                                ? null
                                : () => _openManualLocationSheet(
                                      context,
                                      returnResult: returnResult,
                                    ),
                            style: TextButton.styleFrom(
                              foregroundColor: AuthViewPalette.primaryCoral,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                            ),
                            child: Text(
                              'Enter Location Manually',
                              style: TextStyle(
                                fontSize: AppFontSizes.body.sp,
                                fontWeight: FontWeight.w500,
                                color: AuthViewPalette.primaryCoral,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(flex: 2),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openManualLocationSheet(
    BuildContext context, {
    required bool returnResult,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _ManualLocationSheet(
        initialLocation: controller.cityController.text.trim(),
      ),
    );

    if (selected != null && selected.trim().isNotEmpty) {
      await controller.submitManualLocation(
        selected,
        returnResult: returnResult,
      );
    }
  }
}

class _ManualLocationSheet extends StatefulWidget {
  const _ManualLocationSheet({required this.initialLocation});

  final String initialLocation;

  @override
  State<_ManualLocationSheet> createState() => _ManualLocationSheetState();
}

class _ManualLocationSheetState extends State<_ManualLocationSheet> {
  static const List<String> _suggestedAreas = [
    'SoHo, New York',
    'Midtown, New York',
    'Williamsburg, Brooklyn',
    'Chelsea, New York',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(text: widget.initialLocation);
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_locationController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 24.h + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AuthViewPalette.borderGrey,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              'Enter Your Location',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AuthViewPalette.textDark,
              ),
            ),
            SizedBox(height: 16.h),
            TextFormField(
              controller: _locationController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _confirm(),
              style: authInputTextStyle,
              decoration: authInputDecoration(
                hintText: 'e.g. SoHo, New York',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your city or neighborhood';
                }
                return null;
              },
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: _suggestedAreas.map((area) {
                return ActionChip(
                  label: Text(
                    area,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  backgroundColor: const Color(0xFFFDF2F1),
                  side: const BorderSide(color: AuthViewPalette.borderGrey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  onPressed: () {
                    _locationController.text = area;
                    _locationController.selection = TextSelection.collapsed(
                      offset: area.length,
                    );
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 22.h),
            AuthPrimaryButton(
              label: 'Confirm Location',
              isLoading: false,
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
