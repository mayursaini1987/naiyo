import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';
import 'package:naiyo/features/salon_owner/account/presentation/controllers/owner_account_controller.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/widgets/owner_account_header.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/widgets/owner_account_menu_card.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/widgets/owner_wallet_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner More / Account tab presenting profile, Naiyo Wallet, and partner actions.
class OwnerAccountView extends GetView<OwnerAccountController> {
  const OwnerAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.account.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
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
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 28.h),
            children: [
              OwnerAccountHeader(
                account: account,
                onEditTap: () => _openEditProfileSheet(context, account),
              ),
              SizedBox(height: 20.h),
              GestureDetector(
                onTap: () => Get.toNamed<void>(AppRoutes.ownerPayouts),
                child: OwnerWalletCard(
                  account: account,
                  onWithdraw: () => _handleWithdraw(context, account),
                ),
              ),
              SizedBox(height: 18.h),
              OwnerAccountMenuCard(
                onPartnerMembership: () =>
                    Get.toNamed<void>(AppRoutes.ownerPartnerMembership),
                onReferAndEarn: () =>
                    Get.toNamed<void>(AppRoutes.ownerReferEarn),
                onAddShop: () => Get.toNamed<void>(AppRoutes.ownerShopSetup),
                onHelpAndPolicies: () =>
                    Get.toNamed<void>(AppRoutes.ownerHelpPolicies),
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
                child: const Text('Switch to Customer Flow'),
              ),
              SizedBox(height: 10.h),
              TextButton(
                onPressed: controller.signOut,
                child: Text(
                  'Back to Sign In',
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
    OwnerAccount account,
  ) async {
    final amountLabel = account.formattedBalance;
    final ok = await controller.withdrawAll();
    if (!context.mounted) return;
    if (ok) {
      _showMessage(
        context,
        'Payout of $amountLabel initiated to ${account.bankAccountMask}',
      );
    } else {
      _showMessage(
        context,
        controller.errorMessage.value ?? 'Unable to initiate payout.',
      );
    }
  }

  void _openEditProfileSheet(BuildContext context, OwnerAccount account) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _EditProfileSheet(
        initialName: account.ownerName,
        initialPhone: account.phoneNumber,
        onSave: (name, phone) => controller.updateProfile(
          ownerName: name,
          phoneNumber: phone,
        ),
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.initialName,
    required this.initialPhone,
    required this.onSave,
    this.getErrorMessage,
  });

  final String initialName;
  final String initialPhone;
  final Future<bool> Function(String name, String phone) onSave;
  final String? Function()? getErrorMessage;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _phoneCtrl = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Edit Owner Profile',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Owner Name'),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile Number'),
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
              onPressed: () async {
                setState(() => _errorText = null);
                final ok = await widget.onSave(
                  _nameCtrl.text,
                  _phoneCtrl.text,
                );
                if (!context.mounted) return;
                if (ok) {
                  Navigator.of(context).pop();
                } else {
                  setState(() {
                    _errorText =
                        widget.getErrorMessage?.call() ??
                        'Unable to save profile.';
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
    );
  }
}
