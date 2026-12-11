import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/membership/data/models/membership_plan.dart';

/// Contract for loading and updating customer Naiyo Membership plans.
abstract interface class CustomerMembershipRepository {
  Future<Result<MembershipOverview>> getMembershipOverview();
  Future<Result<MembershipOverview>> subscribeToPlan(String planId);
  Future<Result<MembershipOverview>> cancelMembership();
}
