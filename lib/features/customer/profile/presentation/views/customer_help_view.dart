import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Customer Help, Booking Policies & Support screen.
class CustomerHelpView extends StatelessWidget {
  const CustomerHelpView({super.key});

  static const List<(String, String)> _faqs = [
    (
      'How does the Chair Sync Pass work?',
      'Show your booking QR ticket at the salon desk. Once your barber scans it, your live chair countdown begins and post-session coins unlock.',
    ),
    (
      'What is the cancellation & refund policy?',
      'Bookings cancelled at least 2 hours before the slot receive a 100% instant refund to your original payment method or Naiyo Wallet.',
    ),
    (
      'How do I earn and redeem Naiyo Coins?',
      'Earn coins through daily spins, referrals, and post-session reviews. Redeem coins directly at booking checkout for instant discounts.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Help & Support'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Need live help with a booking?',
                    style: TextStyle(
                      fontSize: AppFontSizes.title,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Our grooming concierge replies in under 5 minutes between 8 AM and 10 PM.',
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Support ticket #NY-SUP-104 created. We will message you shortly.',
                            ),
                          ),
                        );
                    },
                    icon: const Icon(Icons.support_agent_rounded, size: 18),
                    label: const Text('Contact Concierge'),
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
              'Frequently Asked Questions',
              style: TextStyle(
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ..._faqs.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: AppFontSizes.bodyLarge,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$2,
                      style: const TextStyle(
                        fontSize: AppFontSizes.body,
                        color: AppColorConstants.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
