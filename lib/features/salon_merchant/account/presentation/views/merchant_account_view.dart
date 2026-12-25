import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/core/widgets/profile_form_fields.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/controllers/merchant_account_controller.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/widgets/merchant_account_header.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/widgets/merchant_account_menu_card.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/widgets/merchant_wallet_card.dart';

/// Salon Merchant More / Account tab presenting profile, Naiyo Wallet, and partner actions.
class MerchantAccountView extends GetView<MerchantAccountController> {
  const MerchantAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.account.value == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
            );
          }

          final account = controller.account.value;
          if (account == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load account.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadAccount,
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
            padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 28.h),
            children: [
              MerchantAccountHeader(
                account: account,
                onEditTap: () => _openEditProfileSheet(context, account),
              ),
              SizedBox(height: 20.h),
              GestureDetector(
                onTap: () => Get.toNamed<void>(AppRoutes.merchantPayouts),
                child: MerchantWalletCard(
                  account: account,
                  onWithdraw: () => _handleWithdraw(context, account),
                ),
              ),
              SizedBox(height: 18.h),
              MerchantAccountMenuCard(
                onStudioDetails: () => Get.toNamed<void>(
                  AppRoutes.merchantRegistration,
                  arguments: const {'fromSettings': true},
                ),
                onPartnerMembership: () =>
                    Get.toNamed<void>(AppRoutes.merchantPartnerMembership),
                onReferAndEarn: () =>
                    Get.toNamed<void>(AppRoutes.merchantReferEarn),
                onAddShop: () => Get.toNamed<void>(AppRoutes.merchantShopSetup),
                onHelpAndPolicies: () =>
                    Get.toNamed<void>(AppRoutes.merchantHelpPolicies),
              ),
              SizedBox(height: 16.h),
              OutlinedButton(
                onPressed: () => Get.offAllNamed(AppRoutes.customerShell),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColorConstants.textPrimary,
                  side: const BorderSide(color: AppColorConstants.border),
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: const Text('Switch to Consumer Flow'),
              ),
              SizedBox(height: 10.h),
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
          );
        }),
      ),
    );
  }

  Future<void> _handleWithdraw(
    BuildContext context,
    MerchantAccount account,
  ) async {
    final amountLabel = account.formattedBalance;
    final ok = await controller.withdrawAll();
    if (!context.mounted) return;
    if (ok) {
      AppToast.success(
        'Payout of $amountLabel initiated to ${account.bankAccountMask}',
      );
    } else {
      AppToast.error(
        controller.errorMessage.value ?? 'Unable to initiate payout.',
      );
    }
  }

  void _openEditProfileSheet(BuildContext context, MerchantAccount account) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _EditProfileSheet(
        account: account,
        onSave: (name, phone, gender, age, photo, removePhoto) =>
            controller.updateProfile(
              merchantName: name,
              phoneNumber: phone,
              gender: gender,
              age: age,
              profilePhoto: photo,
              removeProfilePhoto: removePhoto,
            ),
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.account,
    required this.onSave,
    this.getErrorMessage,
  });

  final MerchantAccount account;
  final Future<bool> Function(
    String name,
    String phone,
    String gender,
    int age,
    PickedProfilePhoto? photo,
    bool removePhoto,
  )
  onSave;
  final String? Function()? getErrorMessage;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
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
    _nameCtrl = TextEditingController(text: widget.account.merchantName);
    _phoneCtrl = TextEditingController(text: widget.account.phoneNumber);
    _ageCtrl = TextEditingController(
      text: widget.account.age?.toString() ?? '',
    );
    _selectedGender = ProfileValidators.normalizeGender(widget.account.gender);
    _existingPhotoUrl = widget.account.profilePhotoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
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
                'Edit Merchant Profile',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              ProfilePhotoPickerField(
                initial: widget.account.initial,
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
                          ? 'Merchant name is required.'
                          : null,
                    );
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Merchant Name *',
                  errorText: _nameError,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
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
                            ? 'Merchant name is required.'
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
                          _phoneCtrl.text,
                          validGender,
                          validAge,
                          _selectedPhoto,
                          _removePhoto,
                        );
                        if (!context.mounted) return;
                        setState(() => _isSaving = false);
                        if (ok) {
                          AppToast.success('Profile updated successfully.');
                          Navigator.of(context).pop();
                        } else {
                          final message =
                              widget.getErrorMessage?.call() ??
                              'Unable to save profile.';
                          AppToast.error(message);
                          setState(() {
                            _errorText = message;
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
                child: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
