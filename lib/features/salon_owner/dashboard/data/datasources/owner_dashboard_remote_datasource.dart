import 'package:naiyo/core/errors/exceptions.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/owner_dashboard_model.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/staff_member_status.dart';

/// Remote API contract for the Salon Owner Home dashboard.
abstract interface class OwnerDashboardRemoteDataSource {
  Future<OwnerDashboardModel> fetchDashboard();
  Future<bool> setStudioAvailability(bool isAcceptingBookings);
  Future<StaffMemberStatusModel> toggleStaffFloorStatus(String staffId);
}

final class OwnerDashboardRemoteDataSourceImpl
    implements OwnerDashboardRemoteDataSource {
  bool _isAcceptingBookings = true;
  final List<StaffMemberStatusModel> _staff = [
    const StaffMemberStatusModel(
      id: 'staff_julien',
      name: 'Julien',
      isOnFloor: true,
    ),
    const StaffMemberStatusModel(
      id: 'staff_elena',
      name: 'Elena',
      isOnFloor: true,
    ),
    const StaffMemberStatusModel(
      id: 'staff_marcus',
      name: 'Marcus',
      isOnFloor: true,
    ),
  ];

  @override
  Future<OwnerDashboardModel> fetchDashboard() async {
    final activeCount = _staff.where((s) => s.isOnFloor).length;
    return OwnerDashboardModel(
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
      ownerInitial: 'P',
    );
  }

  @override
  Future<bool> setStudioAvailability(bool isAcceptingBookings) async {
    _isAcceptingBookings = isAcceptingBookings;
    return _isAcceptingBookings;
  }

  @override
  Future<StaffMemberStatusModel> toggleStaffFloorStatus(String staffId) async {
    final index = _staff.indexWhere((s) => s.id == staffId);
    if (index == -1) {
      throw const ServerException('Staff member not found.');
    }
    final current = _staff[index];
    final updated = StaffMemberStatusModel(
      id: current.id,
      name: current.name,
      isOnFloor: !current.isOnFloor,
      avatarUrl: current.avatarUrl,
    );
    _staff[index] = updated;
    return updated;
  }
}
