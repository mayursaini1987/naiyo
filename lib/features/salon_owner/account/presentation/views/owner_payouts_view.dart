import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_owner/account/presentation/controllers/owner_account_controller.dart';

/// Salon Owner Wallet Payouts & Linked Bank Settings screen.
class OwnerPayoutsView extends GetView<OwnerAccountController> {
  const OwnerPayoutsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Payouts & Bank'),
      ),
      body: SafeArea(
        child: Obx(() {
          final account = controller.account.value;
          if (account == null) {
            return const Center(child: Text('Unable to load wallet details.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Linked Settlement Account',
                      style: TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            account.bankAccountMask,
                            style: const TextStyle(
                              fontSize: AppFontSizes.titleLarge,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              _openBankSheet(context, account.bankAccountMask),
                          child: const Text('Change'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColorConstants.border),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Available for instant payout:',
                            style: TextStyle(
                              fontSize: AppFontSizes.body,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          account.formattedBalance,
                          style: const TextStyle(
                            fontSize: AppFontSizes.title,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (account.walletBalance > 0) ...[
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: controller.withdrawAll,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColorConstants.primary,
                          foregroundColor: AppColorConstants.white,
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text('Withdraw Balance Now'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Payout History',
                style: TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...controller.payoutHistory.map(
                (record) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColorConstants.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_outlined,
                          size: 18,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.bankAccountMask,
                              style: const TextStyle(
                                fontSize: AppFontSizes.bodyLarge,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.textPrimary,
                              ),
                            ),
                            Text(
                              record.dateLabel,
                              style: const TextStyle(
                                fontSize: AppFontSizes.caption,
                                color: AppColorConstants.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${record.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: AppFontSizes.bodyLarge,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          Text(
                            record.statusLabel,
                            style: const TextStyle(
                              fontSize: AppFontSizes.micro,
                              fontWeight: FontWeight.w600,
                              color: AppColorConstants.verifiedGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _openBankSheet(BuildContext context, String currentMask) {
    final bankCtrl = TextEditingController(text: currentMask);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            20,
            22,
            24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Update Bank Account',
                style: TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bankCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bank Name & Account Mask',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final ok = await controller.updateBankAccount(bankCtrl.text);
                  if (ok && sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Save Bank Account'),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(bankCtrl.dispose);
  }
}
