import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';

/// Contract for managing salon staff members and the service catalog.
abstract interface class MerchantStaffServicesRepository {
  Future<Result<List<MerchantStaffMember>>> getStaff();
  Future<Result<MerchantStaffMember>> addStaff({
    String? id,
    required String name,
    String roleDesignation = '',
    required String specialty,
    required int experienceYears,
    required String shiftLabel,
    required bool isIdVerified,
    required bool isSelfieVerified,
    String? govIdType,
    String? govIdNumber,
    PickedStudioMedia? photo,
    PickedStudioMedia? govIdDocument,
  });
  Future<Result<MerchantStaffMember>> toggleStaffFloor(String staffId);
  Future<Result<void>> removeStaff(String staffId);

  Future<Result<List<MerchantServiceItem>>> getServices();
  Future<Result<MerchantServiceItem>> upsertService({
    String? id,
    required String name,
    required String category,
    required int durationMinutes,
    required double price,
    required String description,
  });
  Future<Result<MerchantServiceItem>> toggleServiceActive(String serviceId);
  Future<Result<void>> removeService(String serviceId);
}
