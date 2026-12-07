import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card presenting Naiyo Wallet Balance, coins badge, payout bank mask, and Withdraw button.
class OwnerWalletCard extends StatelessWidget {
  const OwnerWalletCard({
    super.key,
    required this.account,
    required this.onWithdraw,
  });

  final OwnerAccount account;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final canWithdraw = account.walletBalance > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Naiyo Wallet Balance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    color: AppColorConstants.mutedBrown,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColorConstants.verifiedBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.toll_outlined,
                      size: 14,
                      color: AppColorConstants.verifiedGreen,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${account.coinsBalance} Coins',
                      style: const TextStyle(
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.verifiedGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            account.formattedBalance,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: AppFontSizes.displaySmall,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.espresso,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColorConstants.dividerWarm),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Instant payout to ${account.bankAccountMask}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    color: AppColorConstants.mutedBrown,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: canWithdraw ? onWithdraw : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.espresso,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(canWithdraw ? 'Withdraw' : 'Settled'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
