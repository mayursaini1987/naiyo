import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Partner Referral screen for inviting other salons and tracking bonus credits.
class OwnerReferEarnView extends StatelessWidget {
  const OwnerReferEarnView({super.key});

  static const String _code = 'PARTNER-MAISON';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Partner Refer & Earn'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Earn \$50 per Salon Referral',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Invite fellow salon owners to join Naiyo. When their studio completes 24h verification and first 5 bookings, both studios earn \$50 ad & wallet credits.',
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AppColorConstants.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColorConstants.border),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Partner Code',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.label,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.bodyLarge,
                              fontWeight: FontWeight.w800,
                              color: AppColorConstants.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        const ClipboardData(
                          text: 'https://naiyo.app/partner/$_code',
                        ),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Partner referral link copied'),
                            ),
                          );
                      }
                    },
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Copy Partner Invite Link'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Invited Studios',
              style: TextStyle(
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            const _InvitedStudioTile(
              name: 'Velvet Blade Co.',
              status: 'Verified · +\$50 Credited',
              isDone: true,
            ),
            const SizedBox(height: 10),
            const _InvitedStudioTile(
              name: 'Soho Crown Barber',
              status: 'In 24h Verification',
              isDone: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _InvitedStudioTile extends StatelessWidget {
  const _InvitedStudioTile({
    required this.name,
    required this.status,
    required this.isDone,
  });

  final String name;
  final String status;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined, color: AppColorConstants.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: AppFontSizes.bodyLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w600,
                    color: isDone
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
