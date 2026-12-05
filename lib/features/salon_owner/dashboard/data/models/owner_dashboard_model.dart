import 'package:naiyo/features/salon_owner/dashboard/domain/entities/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/staff_member_status.dart';

class StaffMemberStatusModel extends StaffMemberStatus {
  const StaffMemberStatusModel({
    required super.id,
    required super.name,
    required super.isOnFloor,
    super.avatarUrl,
  });
}

class OwnerDashboardModel extends OwnerDashboard {
  const OwnerDashboardModel({
    required super.studioName,
    required super.isVerified,
    required super.isAcceptingBookings,
    required super.activeChairsCount,
    required super.nextSlot,
    required super.staff,
    required super.activeServicesCount,
    required super.serviceScorePercent,
    required super.averageRating,
    required super.reviewCount,
    required super.isVerificationDone,
    required super.verificationSubtitle,
    required super.hasUnreadNotifications,
    required super.ownerInitial,
  });
}
