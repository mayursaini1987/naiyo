import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/staff_services/data/models/owner_service_item.dart';
import 'package:naiyo/features/salon_owner/staff_services/data/models/owner_staff_member.dart';

/// Contract for managing salon staff members and the service catalog.
abstract interface class OwnerStaffServicesRepository {
  Future<Result<List<OwnerStaffMember>>> getStaff();
  Future<Result<OwnerStaffMember>> addStaff({
    required String name,
    required String specialty,
    required int experienceYears,
    required String shiftLabel,
    required bool isIdVerified,
    required bool isSelfieVerified,
  });
  Future<Result<OwnerStaffMember>> toggleStaffFloor(String staffId);
  Future<Result<void>> removeStaff(String staffId);

  Future<Result<List<OwnerServiceItem>>> getServices();
  Future<Result<OwnerServiceItem>> upsertService({
    String? id,
    required String name,
    required String category,
    required int durationMinutes,
    required double price,
    required String description,
  });
  Future<Result<OwnerServiceItem>> toggleServiceActive(String serviceId);
  Future<Result<void>> removeService(String serviceId);
}
