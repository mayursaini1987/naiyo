import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/membership/data/models/membership_plan.dart';
import 'package:naiyo/features/consumer/membership/presentation/controllers/customer_membership_controller.dart';

/// Consumer Naiyo Plus Membership screen comparing plans, perks, and subscription status.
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
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load membership.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadOverview,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final annual = controller.isAnnualBilling.value;

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
            children: [
              _MembershipHeroCard(overview: overview),
              SizedBox(height: 18.h),
              _BillingToggleRow(
                isAnnual: annual,
                onChanged: controller.toggleBillingCycle,
              ),
              SizedBox(height: 16.h),
              ...overview.plans.map(
                (plan) => Padding(
                  padding: EdgeInsets.only(bottom: 14.h),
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
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${plan.name} activated!')),
        );
    } else if (controller.errorMessage.value != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(controller.errorMessage.value!)),
        );
    }
  }

  Future<void> _handleCancel(BuildContext context) async {
    final ok = await controller.cancelPlan();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Membership cancelled.')),
        );
    } else if (controller.errorMessage.value != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(controller.errorMessage.value!)),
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
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColorConstants.espresso, AppColorConstants.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: overview.hasActivePlan
                      ? AppColorConstants.verifiedBg
                      : AppColorConstants.creamBadge,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Text(
                  overview.hasActivePlan ? 'Active Member' : 'Naiyo VIP',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w700,
                    color: overview.hasActivePlan
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.espresso,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.workspace_premium_rounded,
                color: AppColorConstants.accent,
                size: 26.r,
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Text(
            overview.hasActivePlan
                ? 'You saved \$${overview.savedThisMonth.toStringAsFixed(0)} this month'
                : 'Save up to 15% on every salon visit',
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.white,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            overview.renewalDateLabel,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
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
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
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
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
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
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: isActive || plan.isPopular
              ? AppColorConstants.primary
              : AppColorConstants.border,
          width: isActive ? 1.8.r : 1.r,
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
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              if (isActive)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    'Current Plan',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.verifiedGreen,
                    ),
                  ),
                )
              else if (plan.badge != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.secondaryContainer,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    plan.badge!,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.primary,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            plan.tagline,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              color: AppColorConstants.textSecondary,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '\$${price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                unit,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ...plan.perks.map(
            (perk) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18.r,
                    color: AppColorConstants.verifiedGreen,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      perk,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
          if (isActive)
            OutlinedButton(
              onPressed: isUpdating ? null : onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColorConstants.error,
                side: const BorderSide(color: AppColorConstants.border),
                minimumSize: Size.fromHeight(48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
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
                minimumSize: Size.fromHeight(48.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: Text('Join ${plan.name}'),
            ),
        ],
      ),
    );
  }
}
