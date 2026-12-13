import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/membership/data/models/membership_plan.dart';

/// Contract for loading and updating consumer Naiyo Membership plans.
abstract interface class CustomerMembershipRepository {
  Future<Result<MembershipOverview>> getMembershipOverview();
  Future<Result<MembershipOverview>> subscribeToPlan(String planId);
  Future<Result<MembershipOverview>> cancelMembership();
}
