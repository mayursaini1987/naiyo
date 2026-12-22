import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/merchant_dashboard.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/merchant_dashboard_model.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/staff_member_status.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/repository/merchant_dashboard_repository.dart';

final class MerchantDashboardRepositoryImpl implements MerchantDashboardRepository {
  MerchantDashboardRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;
  bool _isAcceptingBookings = true;
  final List<StaffMemberStatusModel> _staff = [
    const StaffMemberStatusModel(
      id: 'staff_julien',
      name: 'Julien',
      roleDesignation: 'Master Barber',
      isOnFloor: true,
    ),
    const StaffMemberStatusModel(
      id: 'staff_elena',
      name: 'Elena',
      roleDesignation: 'Senior Stylist',
      isOnFloor: true,
    ),
    const StaffMemberStatusModel(
      id: 'staff_marcus',
      name: 'Marcus',
      roleDesignation: 'Beard Specialist',
      isOnFloor: true,
    ),
  ];

  @override
  Future<Result<MerchantDashboard>> getDashboard() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.dashboard);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantDashboardModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final activeCount = _staff.where((s) => s.isOnFloor).length;
      return Success(
        MerchantDashboardModel(
          studioName: 'Maison Noir',
          isVerified: true,
          isAcceptingBookings: _isAcceptingBookings,
          activeChairsCount: activeCount,
          nextSlot: '4:30 PM',
          staff: List<StaffMemberStatus>.unmodifiable(_staff),
          activeServicesCount: 12,
          serviceScorePercent: 98,
          averageRating: 4.9,
          reviewCount: 240,
          isVerificationDone: true,
          verificationSubtitle: 'GST & bank clear',
          hasUnreadNotifications: true,
          merchantInitial: 'P',
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to load studio dashboard: $e'));
    }
  }

  @override
  Future<Result<bool>> toggleStudioAvailability(bool isAcceptingBookings) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.dashboardToggle,
        body: {'isAcceptingBookings': isAcceptingBookings},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          return Success(
            parseJsonBool(data['isAcceptingBookings'], isAcceptingBookings),
          );
        },
      );
    }

    try {
      _isAcceptingBookings = isAcceptingBookings;
      return Success(_isAcceptingBookings);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update studio status: $e'));
    }
  }

  @override
  Future<Result<StaffMemberStatus>> toggleStaffFloorStatus(
    String staffId,
  ) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.staffToggle,
        body: {'staffId': staffId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StaffMemberStatusModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final index = _staff.indexWhere((s) => s.id == staffId);
      if (index == -1) {
        return const ResultError(ServerFailure('Staff member not found.'));
      }
      final current = _staff[index];
      final updated = StaffMemberStatusModel(
        id: current.id,
        name: current.name,
        isOnFloor: !current.isOnFloor,
        roleDesignation: current.roleDesignation,
        avatarUrl: current.avatarUrl,
      );
      _staff[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update staff status: $e'));
    }
  }
}
