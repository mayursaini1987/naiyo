import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/staff_member_status.dart';

class StaffMemberStatusModel extends StaffMemberStatus {
  const StaffMemberStatusModel({
    required super.id,
    required super.name,
    required super.isOnFloor,
    super.avatarUrl,
  });

  factory StaffMemberStatusModel.fromJson(Map<String, dynamic> json) {
    return StaffMemberStatusModel(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      isOnFloor: parseJsonBool(json['isOnFloor'] ?? json['is_on_floor']),
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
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

  factory OwnerDashboardModel.fromJson(Map<String, dynamic> json) {
    final rawStaff = json['staff'] as List<dynamic>? ?? const [];
    final studioName = parseJsonString(json['studioName'], 'My Studio');
    return OwnerDashboardModel(
      studioName: studioName,
      isVerified: parseJsonBool(json['isVerified']),
      isAcceptingBookings: parseJsonBool(json['isAcceptingBookings'], true),
      activeChairsCount: parseJsonInt(json['activeChairsCount']),
      nextSlot: parseJsonString(json['nextSlot'], 'Today'),
      staff: rawStaff
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (s) => StaffMemberStatusModel.fromJson(
              Map<String, dynamic>.from(s),
            ),
          )
          .toList(),
      activeServicesCount: parseJsonInt(json['activeServicesCount']),
      serviceScorePercent: parseJsonInt(json['serviceScorePercent'], 92),
      averageRating: parseJsonDouble(json['averageRating']),
      reviewCount: parseJsonInt(json['reviewCount']),
      isVerificationDone: parseJsonBool(json['isVerificationDone']),
      verificationSubtitle: parseJsonString(json['verificationSubtitle']),
      hasUnreadNotifications: parseJsonBool(json['hasUnreadNotifications']),
      ownerInitial: parseJsonString(
        json['ownerInitial'],
        studioName.isNotEmpty ? studioName[0].toUpperCase() : 'N',
      ),
    );
  }
}
