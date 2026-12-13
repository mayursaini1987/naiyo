import 'package:naiyo/core/network/json_parsers.dart';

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

  factory MembershipPlan.fromJson(Map<String, dynamic> json) {
    final rawPerks = json['perks'] as List<dynamic>? ?? const [];
    final rawBadge = (json['badge'] as String?)?.trim();
    return MembershipPlan(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      tagline: parseJsonString(json['tagline']),
      monthlyPrice: parseJsonDouble(
        json['monthlyPrice'] ?? json['monthly_price'],
      ),
      annualPrice: parseJsonDouble(
        json['annualPrice'] ?? json['annual_price'],
      ),
      perks: rawPerks.map((p) => p.toString()).toList(),
      badge: (rawBadge == null || rawBadge.isEmpty) ? null : rawBadge,
      isPopular: parseJsonBool(json['isPopular'] ?? json['is_popular']),
    );
  }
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

  factory MembershipOverview.fromJson(Map<String, dynamic> json) {
    final rawPlans = json['plans'] as List<dynamic>? ?? const [];
    final activeId = (json['activePlanId'] ?? json['active_plan_id']) as String?;
    final renewal = parseJsonString(
      json['renewalDateLabel'] ?? json['renewal_date'],
    );
    return MembershipOverview(
      activePlanId: (activeId != null && activeId.isNotEmpty) ? activeId : null,
      renewalDateLabel: renewal.isNotEmpty
          ? renewal
          : 'Renews monthly · Cancel anytime',
      savedThisMonth: parseJsonDouble(
        json['savedThisMonth'] ?? json['saved_this_month'],
      ),
      plans: rawPlans
          .whereType<Map<dynamic, dynamic>>()
          .map((p) => MembershipPlan.fromJson(Map<String, dynamic>.from(p)))
          .toList(),
    );
  }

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
