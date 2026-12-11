/// Domain entity representing a Naiyo Plus membership plan for customers.
class MembershipPlan {
  const MembershipPlan({
    required this.id,
    required this.name,
    required this.tagline,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.perks,
    this.badge,
    this.isPopular = false,
  });

  final String id;
  final String name;
  final String tagline;
  final double monthlyPrice;
  final double annualPrice;
  final List<String> perks;
  final String? badge;
  final bool isPopular;
}

/// Snapshot of the customer's current membership subscription and available plans.
class MembershipOverview {
  const MembershipOverview({
    required this.activePlanId,
    required this.renewalDateLabel,
    required this.savedThisMonth,
    required this.plans,
  });

  final String? activePlanId;
  final String renewalDateLabel;
  final double savedThisMonth;
  final List<MembershipPlan> plans;

  bool get hasActivePlan => activePlanId != null && activePlanId!.isNotEmpty;

  MembershipOverview copyWith({
    String? activePlanId,
    bool clearActivePlan = false,
    String? renewalDateLabel,
    double? savedThisMonth,
  }) {
    return MembershipOverview(
      activePlanId:
          clearActivePlan ? null : (activePlanId ?? this.activePlanId),
      renewalDateLabel: renewalDateLabel ?? this.renewalDateLabel,
      savedThisMonth: savedThisMonth ?? this.savedThisMonth,
      plans: plans,
    );
  }
}
