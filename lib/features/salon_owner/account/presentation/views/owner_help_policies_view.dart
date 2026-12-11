import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Help, Payout Rules, Cancellation Protection & GST Policies screen.
class OwnerHelpPoliciesView extends StatelessWidget {
  const OwnerHelpPoliciesView({super.key});

  static const List<(String, String)> _policies = [
    (
      'Instant Wallet Payouts',
      'Prepaid customer bookings settle into your Naiyo Wallet immediately after Chair QR completion and can be withdrawn anytime to your linked bank.',
    ),
    (
      'Client Cancellation & No-Show Protection',
      'Cancellations within 2 hours of the appointment slot trigger a 50% chair-protection payout directly to your studio wallet.',
    ),
    (
      'GST & Monthly Tax Statements',
      'Automated GST-compliant payout invoices are generated on the 1st of every month for your registered GSTIN and PAN.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Help & Partner Policies'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            ..._policies.map(
              (policy) => Container(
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
                      policy.$1,
                      style: const TextStyle(
                        fontSize: AppFontSizes.bodyLarge,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      policy.$2,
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
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Partner Support ticket created. Priority callback in 10 min.',
                      ),
                    ),
                  );
              },
              icon: const Icon(Icons.support_agent_rounded, size: 18),
              label: const Text('Contact Partner Support'),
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
    );
  }
}
