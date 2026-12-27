import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/core/widgets/profile_form_fields.dart';
import 'package:naiyo/features/consumer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/consumer/profile/presentation/controllers/customer_profile_controller.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Consumer Profile & Settings tab presenting profile details, membership, favorites,
/// notifications, payment methods, help, and account actions.
class CustomerProfileView extends GetView<CustomerProfileController> {
  const CustomerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.profile.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final profile = controller.profile.value;
          if (profile == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ?? 'Unable to load profile.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadProfile,
                      child: const Text('Retry'),
                    ),
                    SizedBox(height: 8.h),
                    TextButton(
                      onPressed: controller.signOut,
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 28.h),
            children: [
              Text(
                'Profile & Settings',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),
              _ProfileHeaderCard(
                profile: profile,
                onEditTap: () => _openEditProfileSheet(context, profile),
              ),
              SizedBox(height: 16.h),
              _ProfileActionCard(
                icon: Icons.workspace_premium_outlined,
                iconColor: AppColorConstants.accent,
                iconBg: AppColorConstants.creamBadge,
                title: 'Naiyo Membership',
                subtitle: 'VIP discounts, priority slots & 2x coins',
                onTap: () => Get.toNamed<void>(AppRoutes.customerMembership),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.favorite_outline_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Saved Studios & Treatments',
                subtitle: 'Quickly rebook your favorite spots',
                onTap: () => Get.toNamed<void>(AppRoutes.customerFavorites),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.notifications_none_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Notifications',
                subtitle: 'Chair sync updates, booking alerts & offers',
                onTap: () => Get.toNamed<void>(
                  AppRoutes.notifications,
                  arguments: UserRole.consumer,
                ),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.credit_card_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                iconBg: AppColorConstants.verifiedBg,
                title: 'Payment Methods',
                subtitle: profile.savedPaymentMethod,
                onTap: () => _openPaymentMethodSheet(context, profile),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.card_giftcard_outlined,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Naiyo Rewards & Wallet',
                subtitle: 'Coins, spin wheel & referrals',
                onTap: () {
                  if (Get.isRegistered<CustomerShellController>()) {
                    Get.find<CustomerShellController>().changeTab(1);
                  }
                },
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.help_outline_rounded,
                iconColor: AppColorConstants.textPrimary,
                iconBg: AppColorConstants.warmBeige,
                title: 'Help & Support',
                subtitle: 'FAQs, refunds & grooming concierge',
                onTap: () => Get.toNamed<void>(AppRoutes.customerHelp),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.storefront_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                iconBg: AppColorConstants.verifiedBg,
                title: 'Switch to Salon Merchant Flow',
                subtitle: 'Manage studio, bookings & insights',
                onTap: () => Get.offAllNamed<void>(AppRoutes.merchantShell),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.logout_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Logout',
                subtitle: 'Clear session and return to login',
                onTap: controller.signOut,
              ),
            ],
          );
        }),
      ),
    );
  }

  void _openEditProfileSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _EditCustomerProfileSheet(
        profile: profile,
        onSave: (
          name,
          email,
          phone,
          location,
          gender,
          age,
          profilePhoto,
          removePhoto,
        ) => controller.updateProfile(
          name: name,
          email: email,
          phoneNumber: phone,
          location: location,
          gender: gender,
          age: age,
          profilePhoto: profilePhoto,
          removeProfilePhoto: removePhoto,
        ),
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }

  void _openPaymentMethodSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Default Payment Method',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              const DummyDataBanner(
                compact: true,
                reason: 'No API endpoint to list saved payment methods.',
              ),
              SizedBox(height: 10.h),
              ...CustomerProfileController.paymentMethodOptions.map((option) {
                final selected = profile.savedPaymentMethod == option;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? AppColorConstants.primary
                        : AppColorConstants.textSecondary,
                  ),
                  title: Text(
                    option,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    final ok = await controller.selectPaymentMethod(option);
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                    if (!ok && context.mounted) {
                      final message =
                          controller.errorMessage.value ??
                          'Unable to update payment method.';
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.profile,
    required this.onEditTap,
  });

  final CustomerProfile profile;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          UserProfileAvatar(
            initial: profile.initial,
            radius: 26.r,
            photoUrl: profile.profilePhotoUrl,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${profile.email} · ${profile.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  profile.hasRequiredDemographics
                      ? '${profile.gender} · Age ${profile.age}'
                      : 'How do you identify & Age required — tap Edit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: profile.hasRequiredDemographics
                        ? AppColorConstants.primary
                        : AppColorConstants.error,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          OutlinedButton(
            onPressed: onEditTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColorConstants.primary,
              side: const BorderSide(color: AppColorConstants.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18.r),
              ),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  const _ProfileActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 22.r),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18.r,
                color: AppColorConstants.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditCustomerProfileSheet extends StatefulWidget {
  const _EditCustomerProfileSheet({
    required this.profile,
    required this.onSave,
    this.getErrorMessage,
  });

  final CustomerProfile profile;
  final Future<bool> Function(
    String name,
    String email,
    String phone,
    String location,
    String gender,
    int age,
    PickedProfilePhoto? profilePhoto,
    bool removePhoto,
  ) onSave;
  final String? Function()? getErrorMessage;

  @override
  State<_EditCustomerProfileSheet> createState() =>
      _EditCustomerProfileSheetState();
}

class _EditCustomerProfileSheetState extends State<_EditCustomerProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _ageCtrl;
  String? _selectedGender;
  PickedProfilePhoto? _selectedPhoto;
  String? _existingPhotoUrl;
  bool _removePhoto = false;
  bool _isSaving = false;
  bool _hasSubmitted = false;
  String? _errorText;
  String? _nameError;
  String? _genderError;
  String? _ageError;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _phoneCtrl = TextEditingController(text: widget.profile.phoneNumber);
    _locationCtrl = TextEditingController(text: widget.profile.location);
    _ageCtrl = TextEditingController(
      text: widget.profile.age?.toString() ?? '',
    );
    _selectedGender = ProfileValidators.normalizeGender(widget.profile.gender);
    _existingPhotoUrl = widget.profile.profilePhotoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24.w,
          24.h,
          24.w,
          24.h + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              ProfilePhotoPickerField(
                initial: widget.profile.initial,
                selectedPhoto: _selectedPhoto,
                existingPhotoUrl: _removePhoto ? null : _existingPhotoUrl,
                onPhotoSelected: (photo) => setState(() {
                  _selectedPhoto = photo;
                  _removePhoto = false;
                  _errorText = null;
                }),
                onRemovePhoto: () => setState(() {
                  _selectedPhoto = null;
                  _existingPhotoUrl = null;
                  _removePhoto = true;
                }),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _nameCtrl,
                onChanged: (_) {
                  if (_hasSubmitted || _nameError != null) {
                    setState(
                      () => _nameError = _nameCtrl.text.trim().isEmpty
                          ? 'Full name is required.'
                          : null,
                    );
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Full Name *',
                  errorText: _nameError,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Neighborhood'),
              ),
              SizedBox(height: 12.h),
              GenderIdentitySelector(
                selectedGender: _selectedGender,
                errorText: _genderError,
                onChanged: (value) => setState(() {
                  _selectedGender = value;
                  _genderError = null;
                  _errorText = null;
                }),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) {
                  if (_hasSubmitted || _ageError != null) {
                    setState(
                      () => _ageError = ProfileValidators.validateAgeText(
                        _ageCtrl.text,
                      ),
                    );
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Age *',
                  hintText: 'Enter your age',
                  errorText: _ageError,
                ),
              ),
              if (_errorText != null) ...[
                SizedBox(height: 12.h),
                Text(
                  _errorText!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final trimmedName = _nameCtrl.text.trim();
                        final nameError = trimmedName.isEmpty
                            ? 'Full name is required.'
                            : null;
                        final genderError = ProfileValidators.validateGender(
                          _selectedGender,
                        );
                        final ageError = ProfileValidators.validateAgeText(
                          _ageCtrl.text,
                        );
                        if (nameError != null ||
                            genderError != null ||
                            ageError != null) {
                          setState(() {
                            _hasSubmitted = true;
                            _nameError = nameError;
                            _genderError = genderError;
                            _ageError = ageError;
                            _errorText = null;
                          });
                          return;
                        }

                        final validGender = ProfileValidators.normalizeGender(
                          _selectedGender,
                        )!;
                        final validAge = ProfileValidators.parseValidAge(
                          _ageCtrl.text,
                        )!;

                        setState(() {
                          _errorText = null;
                          _isSaving = true;
                        });
                        final ok = await widget.onSave(
                          trimmedName,
                          _emailCtrl.text,
                          _phoneCtrl.text,
                          _locationCtrl.text,
                          validGender,
                          validAge,
                          _selectedPhoto,
                          _removePhoto,
                        );
                        if (!context.mounted) return;
                        setState(() => _isSaving = false);
                        if (ok) {
                          Navigator.of(context).pop();
                        } else {
                          setState(() {
                            _errorText =
                                widget.getErrorMessage?.call() ??
                                'Unable to update profile.';
                          });
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
