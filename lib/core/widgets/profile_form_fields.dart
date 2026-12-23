import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/utils/profile_validators.dart';

/// Shared circular avatar rendering uploaded photo, local preview, or initial fallback.
class UserProfileAvatar extends StatelessWidget {
  const UserProfileAvatar({
    super.key,
    required this.initial,
    required this.radius,
    this.memoryBytes,
    this.photoUrl,
    this.backgroundColor = AppColorConstants.primary,
  });

  final String initial;
  final double radius;
  final Uint8List? memoryBytes;
  final String? photoUrl;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final imageProvider = ProfileValidators.resolveProfileImage(
      memoryBytes: memoryBytes,
      photoUrl: photoUrl,
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      backgroundImage: imageProvider,
      child: imageProvider != null
          ? null
          : Text(
              initial,
              style: TextStyle(
                fontSize: (radius * 0.72),
                fontWeight: FontWeight.w700,
                color: AppColorConstants.white,
              ),
            ),
    );
  }
}

/// Optional profile photo upload control supporting gallery, camera, and removal.
class ProfilePhotoPickerField extends StatelessWidget {
  const ProfilePhotoPickerField({
    super.key,
    required this.initial,
    required this.onPhotoSelected,
    this.selectedPhoto,
    this.existingPhotoUrl,
    this.onRemovePhoto,
    this.pickerService,
  });

  final String initial;
  final PickedProfilePhoto? selectedPhoto;
  final String? existingPhotoUrl;
  final ValueChanged<PickedProfilePhoto> onPhotoSelected;
  final VoidCallback? onRemovePhoto;
  final ProfilePhotoPickerService? pickerService;

  bool get _hasPhoto =>
      selectedPhoto != null ||
      (existingPhotoUrl != null && existingPhotoUrl!.trim().isNotEmpty);

  ProfilePhotoPickerService _resolvePicker() {
    if (pickerService != null) return pickerService!;
    if (Get.isRegistered<ProfilePhotoPickerService>()) {
      return Get.find<ProfilePhotoPickerService>();
    }
    return DefaultProfilePhotoPickerService();
  }

  Future<void> _openSourceSheet(BuildContext context) async {
    final picker = _resolvePicker();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Upload Profile Photo',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColorConstants.primary,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  final picked = await picker.pickFromGallery();
                  if (picked != null) {
                    onPhotoSelected(picked);
                  }
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.photo_camera_outlined,
                  color: AppColorConstants.primary,
                ),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  final picked = await picker.pickFromCamera();
                  if (picked != null) {
                    onPhotoSelected(picked);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Row(
        children: [
          UserProfileAvatar(
            initial: initial,
            radius: 28.r,
            memoryBytes: selectedPhoto?.bytes,
            photoUrl: existingPhotoUrl,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Photo (Optional)',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  _hasPhoto
                      ? 'Photo added for your profile'
                      : 'Add a clear face photo so your salon knows it’s you',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 4.h,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _openSourceSheet(context),
                      icon: Icon(
                        Icons.add_a_photo_outlined,
                        size: 16.r,
                      ),
                      label: Text(_hasPhoto ? 'Change Photo' : 'Upload Photo'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.primary,
                        side: const BorderSide(color: AppColorConstants.border),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                      ),
                    ),
                    if (_hasPhoto && onRemovePhoto != null)
                      TextButton(
                        onPressed: onRemovePhoto,
                        child: Text(
                          'Remove',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mandatory gender identity selector displayed as `"How do you identify yourself"`.
class GenderIdentitySelector extends StatelessWidget {
  const GenderIdentitySelector({
    super.key,
    required this.selectedGender,
    required this.onChanged,
    this.errorText,
  });

  final String? selectedGender;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How do you identify yourself *',
          style: TextStyle(
            fontSize: AppFontSizes.body.sp,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: ProfileValidators.genderOptions.map((option) {
            final isSelected = selectedGender == option;
            final icon = option == 'Male'
                ? Icons.male_rounded
                : Icons.female_rounded;
            final borderColor = isSelected
                ? AppColorConstants.primary
                : hasError
                ? AppColorConstants.error
                : AppColorConstants.border;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: option == ProfileValidators.genderOptions.first ? 10.w : 0,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.r),
                  onTap: () => onChanged(option),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColorConstants.secondaryContainer
                          : AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: borderColor,
                        width: isSelected || hasError ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 20.r,
                          color: isSelected
                              ? AppColorConstants.primary
                              : AppColorConstants.textSecondary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          option,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColorConstants.primary
                                : AppColorConstants.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (hasError) ...[
          SizedBox(height: 6.h),
          Padding(
            padding: EdgeInsets.only(left: 12.w),
            child: Text(
              errorText!,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
