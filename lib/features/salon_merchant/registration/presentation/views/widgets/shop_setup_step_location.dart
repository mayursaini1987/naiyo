import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/indian_business_validators.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/onboarding_form_section_card.dart';

/// Step 2: Structured Indian salon address, PIN code, and GPS pin detection.
class ShopSetupStepLocation extends StatelessWidget {
  const ShopSetupStepLocation({
    super.key,
    required this.addressLine1Ctrl,
    required this.localityCtrl,
    required this.landmarkCtrl,
    required this.cityCtrl,
    required this.pincodeCtrl,
    required this.selectedState,
    required this.latitude,
    required this.longitude,
    required this.isDetectingLocation,
    required this.onStateChanged,
    required this.onDetectLocation,
    this.onSearchAddress,
  });

  final TextEditingController addressLine1Ctrl;
  final TextEditingController localityCtrl;
  final TextEditingController landmarkCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController pincodeCtrl;
  final String selectedState;
  final double? latitude;
  final double? longitude;
  final bool isDetectingLocation;
  final ValueChanged<String?> onStateChanged;
  final VoidCallback onDetectLocation;
  final VoidCallback? onSearchAddress;

  @override
  Widget build(BuildContext context) {
    return OnboardingFormSectionCard(
      title: 'Salon Location & Address',
      subtitle:
          'Accurate shop address & PIN code helps nearby customers find your salon.',
      children: [
        OutlinedButton.icon(
          onPressed: isDetectingLocation ? null : onDetectLocation,
          icon: isDetectingLocation
              ? SizedBox(
                  width: 16.r,
                  height: 16.r,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(
            isDetectingLocation
                ? 'Detecting Salon GPS...'
                : 'Auto-Fill Using Current GPS',
          ),
        ),
        if (onSearchAddress != null) ...[
          SizedBox(height: 10.h),
          OutlinedButton.icon(
            onPressed: isDetectingLocation ? null : onSearchAddress,
            icon: const Icon(Icons.search_rounded),
            label: const Text('Search Salon Address'),
          ),
        ],
        if (latitude != null && longitude != null) ...[
          SizedBox(height: 8.h),
          Text(
            'Pinned GPS: ${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}',
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.verifiedGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        SizedBox(height: 14.h),
        TextFormField(
          controller: addressLine1Ctrl,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: AppFontSizes.body.sp),
          decoration: const InputDecoration(
            labelText: 'Shop / Building / Floor No. *',
            hintText: 'e.g. Shop 14, Ground Floor, Ahinsa Circle',
            prefixIcon: Icon(Icons.home_work_outlined),
          ),
          validator: (v) => IndianBusinessValidators.validateRequired(
            v,
            'Shop / Building address',
          ),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: localityCtrl,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: AppFontSizes.body.sp),
          decoration: const InputDecoration(
            labelText: 'Street / Market / Locality *',
            hintText: 'e.g. C-Scheme / Indiranagar',
            prefixIcon: Icon(Icons.map_outlined),
          ),
          validator: (v) =>
              IndianBusinessValidators.validateRequired(v, 'Locality'),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: landmarkCtrl,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: AppFontSizes.body.sp),
          decoration: const InputDecoration(
            labelText: 'Nearby Landmark (Optional)',
            hintText: 'e.g. Near Metro Gate 2',
            prefixIcon: Icon(Icons.place_outlined),
          ),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: cityCtrl,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: AppFontSizes.body.sp),
          decoration: const InputDecoration(
            labelText: 'City *',
            hintText: 'e.g. Jaipur',
            prefixIcon: Icon(Icons.location_city_outlined),
          ),
          validator: (v) =>
              IndianBusinessValidators.validateRequired(v, 'City'),
        ),
        SizedBox(height: 12.h),
        DropdownButtonFormField<String>(
          initialValue: IndianBusinessValidators.indianStates.contains(selectedState)
              ? selectedState
              : null,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'State / UT *',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
          items: IndianBusinessValidators.indianStates
              .map(
                (state) => DropdownMenuItem(
                  value: state,
                  child: Text(
                    state,
                    style: TextStyle(fontSize: AppFontSizes.body.sp),
                  ),
                ),
              )
              .toList(),
          onChanged: onStateChanged,
          validator: (v) =>
              IndianBusinessValidators.validateRequired(v, 'State'),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: pincodeCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(fontSize: AppFontSizes.body.sp),
          decoration: const InputDecoration(
            labelText: '6-Digit Indian PIN Code *',
            hintText: 'e.g. 302001',
            counterText: '',
            prefixIcon: Icon(Icons.pin_drop_outlined),
          ),
          validator: IndianBusinessValidators.validatePincode,
        ),
      ],
    );
  }
}
