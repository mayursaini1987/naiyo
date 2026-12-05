import 'package:naiyo/features/salon_owner/dashboard/domain/entities/staff_member_status.dart';

/// Aggregate state for the Salon Owner Home dashboard.
class OwnerDashboard {
  const OwnerDashboard({
    required this.studioName,
    required this.isVerified,
    required this.isAcceptingBookings,
    required this.activeChairsCount,
    required this.nextSlot,
    required this.staff,
    required this.activeServicesCount,
    required this.serviceScorePercent,
    required this.averageRating,
    required this.reviewCount,
    required this.isVerificationDone,
    required this.verificationSubtitle,
    required this.hasUnreadNotifications,
    required this.ownerInitial,
  });

  final String studioName;
  final bool isVerified;
  final bool isAcceptingBookings;
  final int activeChairsCount;
  final String nextSlot;
  final List<StaffMemberStatus> staff;
  final int activeServicesCount;
  final int serviceScorePercent;
  final double averageRating;
  final int reviewCount;
  final bool isVerificationDone;
  final String verificationSubtitle;
  final bool hasUnreadNotifications;
  final String ownerInitial;

  int get onFloorCount => staff.where((s) => s.isOnFloor).length;

  OwnerDashboard copyWith({
    bool? isAcceptingBookings,
    List<StaffMemberStatus>? staff,
    int? activeChairsCount,
  }) {
    return OwnerDashboard(
      studioName: studioName,
      isVerified: isVerified,
      isAcceptingBookings: isAcceptingBookings ?? this.isAcceptingBookings,
      activeChairsCount: activeChairsCount ?? this.activeChairsCount,
      nextSlot: nextSlot,
      staff: staff ?? this.staff,
      activeServicesCount: activeServicesCount,
      serviceScorePercent: serviceScorePercent,
      averageRating: averageRating,
      reviewCount: reviewCount,
      isVerificationDone: isVerificationDone,
      verificationSubtitle: verificationSubtitle,
      hasUnreadNotifications: hasUnreadNotifications,
      ownerInitial: ownerInitial,
    );
  }
}
