import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';
import 'package:naiyo/features/salon_owner/account/presentation/controllers/owner_account_controller.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/widgets/owner_account_header.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/widgets/owner_account_menu_card.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/widgets/owner_wallet_card.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/controllers/owner_shell_controller.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner More / Account tab presenting profile, Naiyo Wallet, and partner actions.
class OwnerAccountView extends GetView<OwnerAccountController> {
  const OwnerAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.account.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.espresso),
            );
          }

          final account = controller.account.value;
          if (account == null) {
            return Center(
              child: Text(
                controller.errorMessage.value ?? 'Unable to load account.',
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: [
              OwnerAccountHeader(
                account: account,
                onEditTap: () => _openEditProfileSheet(context, account),
              ),
              const SizedBox(height: 20),
              OwnerWalletCard(
                account: account,
                onWithdraw: () => _handleWithdraw(context, account),
              ),
              const SizedBox(height: 18),
              OwnerAccountMenuCard(
                onPartnerMembership: () {
                  if (Get.isRegistered<OwnerShellController>()) {
                    Get.find<OwnerShellController>().changeTab(2);
                  }
                },
                onReferAndEarn: () => _showMessage(
                  context,
                  'Partner referral link copied',
                ),
                onAddShop: () => Get.toNamed(AppRoutes.ownerRegistration),
                onHelpAndPolicies: () => _showMessage(
                  context,
                  'Payouts, cancellations & GST support',
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Get.offAllNamed(AppRoutes.customerShell),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColorConstants.espresso,
                  side: const BorderSide(color: AppColorConstants.espresso),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Switch to Customer Flow'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Get.offAllNamed(AppRoutes.login),
                child: const Text(
                  'Back to Sign In',
                  style: TextStyle(color: AppColorConstants.mutedBrown),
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
    if (ok && context.mounted) {
      _showMessage(
        context,
        'Payout of $amountLabel initiated to ${account.bankAccountMask}',
      );
    }
  }

  void _openEditProfileSheet(BuildContext context, OwnerAccount account) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditProfileSheet(
        initialName: account.ownerName,
        initialPhone: account.phoneNumber,
        onSave: (name, phone) => controller.updateProfile(
          ownerName: name,
          phoneNumber: phone,
        ),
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
  });

  final String initialName;
  final String initialPhone;
  final Future<bool> Function(String name, String phone) onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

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
          24,
          24,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Owner Profile',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: ['Times New Roman', 'serif'],
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.espresso,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Owner Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile Number'),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () async {
                await widget.onSave(_nameCtrl.text, _phoneCtrl.text);
                if (context.mounted) Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.espresso,
                foregroundColor: AppColorConstants.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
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
