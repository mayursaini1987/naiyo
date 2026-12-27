import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/controllers/merchant_account_controller.dart';

/// Salon Merchant Wallet Payouts & Linked Bank Settings screen.
class MerchantPayoutsView extends GetView<MerchantAccountController> {
  const MerchantPayoutsView({super.key});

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
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load wallet details.',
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
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
            children: [
              Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Linked Settlement Account',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            account.bankAccountMask,
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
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
                    SizedBox(height: 12.h),
                    const Divider(height: 1, color: AppColorConstants.border),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Available for instant payout:',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          account.formattedBalance,
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (account.walletBalance > 0) ...[
                      SizedBox(height: 14.h),
                      ElevatedButton(
                        onPressed: () async {
                          final ok = await controller.withdrawAll();
                          if (!context.mounted) return;
                          if (ok) {
                            AppToast.success(
                              'Payout initiated to ${account.bankAccountMask}',
                            );
                          } else {
                            AppToast.error(
                              controller.errorMessage.value ??
                                  'Unable to withdraw balance.',
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColorConstants.primary,
                          foregroundColor: AppColorConstants.white,
                          minimumSize: Size.fromHeight(46.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: const Text('Withdraw Balance Now'),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 22.h),
              Text(
                'Payout History',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 12.h),
              ...controller.payoutHistory.map(
                (record) => Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.cardSurface,
                    borderRadius: BorderRadius.circular(20.r),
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
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: const BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.account_balance_outlined,
                          size: 18.r,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.bankAccountMask,
                              style: TextStyle(
                                fontSize: AppFontSizes.body.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.textPrimary,
                              ),
                            ),
                            Text(
                              record.dateLabel,
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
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
                            '₹${record.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          Text(
                            record.statusLabel,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _BankAccountSheet(
        currentMask: currentMask,
        onSave: controller.updateBankAccount,
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }
}

class _BankAccountSheet extends StatefulWidget {
  const _BankAccountSheet({
    required this.currentMask,
    required this.onSave,
    required this.getErrorMessage,
  });

  final String currentMask;
  final Future<bool> Function(String bankMask) onSave;
  final String? Function() getErrorMessage;

  @override
  State<_BankAccountSheet> createState() => _BankAccountSheetState();
}

class _BankAccountSheetState extends State<_BankAccountSheet> {
  late final TextEditingController _bankCtrl;

  @override
  void initState() {
    super.initState();
    _bankCtrl = TextEditingController(text: widget.currentMask);
  }

  @override
  void dispose() {
    _bankCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22.w,
          20.h,
          22.w,
          24.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Update Bank Account',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _bankCtrl,
              decoration: const InputDecoration(
                labelText: 'Bank Name & Account Mask',
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final ok = await widget.onSave(_bankCtrl.text);
                if (!mounted) return;
                navigator.pop();
                if (ok) {
                  AppToast.success('Bank account updated successfully.');
                } else {
                  AppToast.error(
                    widget.getErrorMessage() ??
                        'Unable to update bank account.',
                  );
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
              child: const Text('Save Bank Account'),
            ),
          ],
        ),
      ),
    );
  }
}
