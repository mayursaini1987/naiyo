import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Partner Membership plans screen for boosting local search ranking and ad credits.
class PartnerMembershipView extends StatefulWidget {
  const PartnerMembershipView({super.key});

  @override
  State<PartnerMembershipView> createState() => _PartnerMembershipViewState();
}

class _PartnerMembershipViewState extends State<PartnerMembershipView> {
  String? _activePlanId;

  static const List<_PartnerPlan> _plans = [
    _PartnerPlan(
      id: 'partner_growth',
      name: 'Partner Growth',
      priceLabel: '\$49/mo',
      tagline: 'Priority listing & instant payout perks',
      perks: [
        'Verified Boost badge on SoHo search',
        'Zero payout transfer fees',
        '\$25 monthly Local Studio Ads credit',
      ],
    ),
    _PartnerPlan(
      id: 'partner_pro',
      name: 'Partner Pro · Top 3',
      priceLabel: '\$99/mo',
      tagline: 'Guaranteed Top-3 neighborhood rotation & analytics',
      badge: 'Recommended',
      perks: [
        'Top 3 featured spot in nearby studio search',
        '\$75 monthly Local Studio Ads credit',
        'Priority 24h staff & branch verification',
        'Automated no-show protection coverage',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Partner Membership'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColorConstants.espresso, Color(0xFF4B3126)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.creamBadge,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _activePlanId == null
                          ? 'Top 5% SoHo Studio'
                          : 'Active Partner Plan',
                      style: const TextStyle(
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Unlock Top 3 Studio Ranking',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Studios with Partner Membership see 2.4x higher weekly bookings from nearby clients.',
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AppColorConstants.white70,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ..._plans.map((plan) {
              final isActive = _activePlanId == plan.id;
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isActive || plan.badge != null
                        ? AppColorConstants.primary
                        : AppColorConstants.border,
                    width: isActive ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            plan.name,
                            style: const TextStyle(
                              fontSize: AppFontSizes.titleLarge,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorConstants.verifiedBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'Active',
                              style: TextStyle(
                                fontSize: AppFontSizes.micro,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.verifiedGreen,
                              ),
                            ),
                          )
                        else if (plan.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorConstants.secondaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              plan.badge!,
                              style: const TextStyle(
                                fontSize: AppFontSizes.micro,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plan.tagline,
                      style: const TextStyle(
                        fontSize: AppFontSizes.label,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      plan.priceLabel,
                      style: const TextStyle(
                        fontSize: AppFontSizes.headingLarge,
                        fontWeight: FontWeight.w800,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...plan.perks.map(
                      (perk) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: AppColorConstants.verifiedGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                perk,
                                style: const TextStyle(
                                  fontSize: AppFontSizes.body,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _activePlanId = isActive ? null : plan.id;
                        });
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                isActive
                                    ? '${plan.name} paused'
                                    : '${plan.name} activated for Maison Noir!',
                              ),
                            ),
                          );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isActive
                            ? AppColorConstants.surface
                            : AppColorConstants.primary,
                        foregroundColor: isActive
                            ? AppColorConstants.textPrimary
                            : AppColorConstants.white,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        isActive ? 'Cancel Membership' : 'Activate ${plan.name}',
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PartnerPlan {
  const _PartnerPlan({
    required this.id,
    required this.name,
    required this.priceLabel,
    required this.tagline,
    required this.perks,
    this.badge,
  });

  final String id;
  final String name;
  final String priceLabel;
  final String tagline;
  final List<String> perks;
  final String? badge;
}
