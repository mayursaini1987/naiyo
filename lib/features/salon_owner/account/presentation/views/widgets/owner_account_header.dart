import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top profile row showing owner avatar initial, name, phone, and Edit pill button.
class OwnerAccountHeader extends StatelessWidget {
  const OwnerAccountHeader({
    super.key,
    required this.account,
    required this.onEditTap,
  });

  final OwnerAccount account;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(
            color: AppColorConstants.primary,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            account.initial,
            style: const TextStyle(
              fontSize: AppFontSizes.titleSmall,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.ownerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                account.phoneNumber,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFontSizes.subtitle,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: AppColorConstants.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColorConstants.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onEditTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Edit',
                style: TextStyle(
                  fontSize: AppFontSizes.label,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
