import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Grouped list card for Partner Membership, Refer & Earn, Add Shop, and Help & Policies.
class OwnerAccountMenuCard extends StatelessWidget {
  const OwnerAccountMenuCard({
    super.key,
    required this.onPartnerMembership,
    required this.onReferAndEarn,
    required this.onAddShop,
    required this.onHelpAndPolicies,
  });

  final VoidCallback onPartnerMembership;
  final VoidCallback onReferAndEarn;
  final VoidCallback onAddShop;
  final VoidCallback onHelpAndPolicies;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _MenuRow(
            icon: Icons.workspace_premium_outlined,
            title: 'Partner Membership',
            subtitle: 'Boost ranking & studio ads',
            onTap: onPartnerMembership,
          ),
          const Divider(height: 1, color: AppColorConstants.dividerWarm),
          _MenuRow(
            icon: Icons.card_giftcard_outlined,
            title: 'Refer & Earn',
            subtitle: 'Invite fellow salon owners',
            onTap: onReferAndEarn,
          ),
          const Divider(height: 1, color: AppColorConstants.dividerWarm),
          _MenuRow(
            icon: Icons.storefront_outlined,
            title: 'Add Shop',
            subtitle: 'Register another branch',
            onTap: onAddShop,
          ),
          const Divider(height: 1, color: AppColorConstants.dividerWarm),
          _MenuRow(
            icon: Icons.help_outline_rounded,
            title: 'Help & Policies',
            subtitle: 'Payouts, cancellations & GST',
            onTap: onHelpAndPolicies,
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColorConstants.espresso),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: AppFontSizes.bodyLarge,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.espresso,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: AppFontSizes.subtitle,
                      color: AppColorConstants.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColorConstants.mutedBrown,
            ),
          ],
        ),
      ),
    );
  }
}
