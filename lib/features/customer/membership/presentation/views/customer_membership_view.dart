import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/membership/data/models/membership_plan.dart';
import 'package:naiyo/features/customer/membership/presentation/controllers/customer_membership_controller.dart';

/// Customer Naiyo Plus Membership screen comparing plans, perks, and subscription status.
class CustomerMembershipView extends GetView<CustomerMembershipController> {
  const CustomerMembershipView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Naiyo Membership'),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.overview.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final overview = controller.overview.value;
          if (overview == null) {
            return Center(
              child: Text(
                controller.errorMessage.value ?? 'Unable to load membership.',
              ),
            );
          }

          final annual = controller.isAnnualBilling.value;

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              _MembershipHeroCard(overview: overview),
              const SizedBox(height: 18),
              _BillingToggleRow(
                isAnnual: annual,
                onChanged: controller.toggleBillingCycle,
              ),
              const SizedBox(height: 16),
              ...overview.plans.map(
                (plan) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _MembershipPlanCard(
                    plan: plan,
                    isAnnual: annual,
                    isActive: overview.activePlanId == plan.id,
                    isUpdating: controller.isUpdating.value,
                    onSelect: () => _handleActivate(context, plan),
                    onCancel: () => _handleCancel(context),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _handleActivate(
    BuildContext context,
    MembershipPlan plan,
  ) async {
    final ok = await controller.activatePlan(plan.id);
    if (ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${plan.name} activated!')),
        );
    }
  }

  Future<void> _handleCancel(BuildContext context) async {
    final ok = await controller.cancelPlan();
    if (ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Membership cancelled.')),
        );
    }
  }
}

class _MembershipHeroCard extends StatelessWidget {
  const _MembershipHeroCard({required this.overview});

  final MembershipOverview overview;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: overview.hasActivePlan
                      ? AppColorConstants.verifiedBg
                      : AppColorConstants.creamBadge,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  overview.hasActivePlan ? 'Active Member' : 'Naiyo VIP',
                  style: TextStyle(
                    fontSize: AppFontSizes.micro,
                    fontWeight: FontWeight.w700,
                    color: overview.hasActivePlan
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.espresso,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColorConstants.accent,
                size: 26,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            overview.hasActivePlan
                ? 'You saved \$${overview.savedThisMonth.toStringAsFixed(0)} this month'
                : 'Save up to 15% on every salon visit',
            style: const TextStyle(
              fontSize: AppFontSizes.heading,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            overview.renewalDateLabel,
            style: const TextStyle(
              fontSize: AppFontSizes.label,
              color: AppColorConstants.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillingToggleRow extends StatelessWidget {
  const _BillingToggleRow({
    required this.isAnnual,
    required this.onChanged,
  });

  final bool isAnnual;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _CycleTab(
              label: 'Monthly',
              selected: !isAnnual,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _CycleTab(
              label: 'Annual · Save 20%',
              selected: isAnnual,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleTab extends StatelessWidget {
  const _CycleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColorConstants.primary : AppColorConstants.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.label,
              fontWeight: FontWeight.w600,
              color: selected
                  ? AppColorConstants.white
                  : AppColorConstants.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MembershipPlanCard extends StatelessWidget {
  const _MembershipPlanCard({
    required this.plan,
    required this.isAnnual,
    required this.isActive,
    required this.isUpdating,
    required this.onSelect,
    required this.onCancel,
  });

  final MembershipPlan plan;
  final bool isAnnual;
  final bool isActive;
  final bool isUpdating;
  final VoidCallback onSelect;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final price = isAnnual ? plan.annualPrice : plan.monthlyPrice;
    final unit = isAnnual ? '/yr' : '/mo';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive || plan.isPopular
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
                    'Current Plan',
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
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '\$${price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: AppFontSizes.displaySmall,
                  fontWeight: FontWeight.w800,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: AppFontSizes.label,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
          if (isActive)
            OutlinedButton(
              onPressed: isUpdating ? null : onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColorConstants.error,
                side: const BorderSide(color: AppColorConstants.border),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('Cancel Plan'),
            )
          else
            ElevatedButton(
              onPressed: isUpdating ? null : onSelect,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.primary,
                foregroundColor: AppColorConstants.white,
                minimumSize: const Size.fromHeight(48),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text('Join ${plan.name}'),
            ),
        ],
      ),
    );
  }
}
