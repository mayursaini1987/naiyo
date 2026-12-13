import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/membership/data/models/membership_plan.dart';
import 'package:naiyo/features/consumer/membership/data/repository/customer_membership_repository.dart';

final class CustomerMembershipRepositoryImpl
    implements CustomerMembershipRepository {
  CustomerMembershipRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

  static const List<MembershipPlan> _plans = [
    MembershipPlan(
      id: 'plan_silver',
      name: 'Naiyo Essential',
      tagline: 'Smart savings on regular grooming visits',
      monthlyPrice: 9.99,
      annualPrice: 95.00,
      perks: [
        '10% off every haircut & beard service',
        '1.5x Naiyo Coins on completed bookings',
        'Zero rescheduling fee up to 2h prior',
      ],
    ),
    MembershipPlan(
      id: 'plan_gold',
      name: 'Naiyo Plus',
      tagline: 'Priority chair access, VIP perks & free spins',
      monthlyPrice: 19.99,
      annualPrice: 189.00,
      badge: 'Most Popular',
      isPopular: true,
      perks: [
        '15% off all salon & spa services',
        'Priority booking slots at top SoHo studios',
        '2x Naiyo Coins & 2 bonus monthly spins',
        'Complimentary hot towel finish once a month',
      ],
    ),
  ];

  MembershipOverview _overview = const MembershipOverview(
    activePlanId: null,
    renewalDateLabel: 'Renews monthly · Cancel anytime',
    savedThisMonth: 0,
    plans: _plans,
  );

  @override
  Future<Result<MembershipOverview>> getMembershipOverview() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.membership);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MembershipOverview.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      return Success(_overview);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load membership: $e'));
    }
  }

  @override
  Future<Result<MembershipOverview>> subscribeToPlan(String planId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.membershipSubscribe,
        body: {'planId': planId},
      );
      if (response.isFailure) {
        return response.fold(
          onFailure: ResultError.new,
          onSuccess: (_) => const ResultError(ServerFailure('Subscribe failed')),
        );
      }
      return getMembershipOverview();
    }

    try {
      final exists = _plans.any((p) => p.id == planId);
      if (!exists) {
        return const ResultError(ValidationFailure('Selected plan not found.'));
      }
      _overview = _overview.copyWith(
        activePlanId: planId,
        renewalDateLabel: 'Active · Next billing Jan 10, 2027',
        savedThisMonth: planId == 'plan_gold' ? 24.0 : 12.0,
      );
      return Success(_overview);
    } catch (e) {
      return ResultError(ServerFailure('Unable to activate membership: $e'));
    }
  }

  @override
  Future<Result<MembershipOverview>> cancelMembership() async {
    final api = _api;
    if (api != null) {
      final response = await api.post(ApiEndpoints.membershipCancel);
      if (response.isFailure) {
        return response.fold(
          onFailure: ResultError.new,
          onSuccess: (_) => const ResultError(ServerFailure('Cancel failed')),
        );
      }
      return getMembershipOverview();
    }

    try {
      _overview = _overview.copyWith(
        clearActivePlan: true,
        renewalDateLabel: 'Renews monthly · Cancel anytime',
        savedThisMonth: 0,
      );
      return Success(_overview);
    } catch (e) {
      return ResultError(ServerFailure('Unable to cancel membership: $e'));
    }
  }
}
