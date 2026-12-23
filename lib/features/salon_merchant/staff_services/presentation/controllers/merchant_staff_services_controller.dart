import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:get/get.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository.dart';

/// GetX Controller managing Salon Merchant Staff roster and Services catalog.
class MerchantStaffServicesController extends GetxController {
  MerchantStaffServicesController({required this._repository});

  final MerchantStaffServicesRepository _repository;

  final RxList<MerchantStaffMember> staff = <MerchantStaffMember>[].obs;
  final RxList<MerchantServiceItem> services = <MerchantServiceItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  int get onFloorCount => staff.where((s) => s.isOnFloor).length;
  int get activeServicesCount => services.where((s) => s.isActive).length;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    isLoading.value = true;
    errorMessage.value = null;

    final staffResult = await _repository.getStaff();
    final servicesResult = await _repository.getServices();

    isLoading.value = false;
    staffResult.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: staff.assignAll,
    );
    servicesResult.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: services.assignAll,
    );
  }

  Future<bool> addStaff({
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
  }) async {
    errorMessage.value = null;
    final result = await _repository.addStaff(
      id: id,
      name: name,
      roleDesignation: roleDesignation,
      specialty: specialty,
      experienceYears: experienceYears,
      shiftLabel: shiftLabel,
      isIdVerified: isIdVerified,
      isSelfieVerified: isSelfieVerified,
      govIdType: govIdType,
      govIdNumber: govIdNumber,
      photo: photo,
      govIdDocument: govIdDocument,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (saved) {
        final exists = staff.any((s) => s.id == saved.id);
        if (exists) {
          staff.assignAll(
            staff.map((s) => s.id == saved.id ? saved : s).toList(),
          );
        } else {
          staff.add(saved);
        }
        ok = true;
        _refreshDashboard();
      },
    );
    return ok;
  }

  Future<bool> toggleStaffFloor(String staffId) async {
    errorMessage.value = null;
    final result = await _repository.toggleStaffFloor(staffId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        staff.assignAll(
          staff.map((s) => s.id == updated.id ? updated : s).toList(),
        );
        ok = true;
        _refreshDashboard();
      },
    );
    return ok;
  }

  Future<bool> removeStaff(String staffId) async {
    errorMessage.value = null;
    final result = await _repository.removeStaff(staffId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (_) {
        staff.removeWhere((s) => s.id == staffId);
        ok = true;
        _refreshDashboard();
      },
    );
    return ok;
  }

  Future<bool> upsertService({
    String? id,
    required String name,
    required String category,
    required int durationMinutes,
    required double price,
    required String description,
  }) async {
    final result = await _repository.upsertService(
      id: id,
      name: name,
      category: category,
      durationMinutes: durationMinutes,
      price: price,
      description: description,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (saved) {
        final exists = services.any((s) => s.id == saved.id);
        if (exists) {
          services.assignAll(
            services.map((s) => s.id == saved.id ? saved : s).toList(),
          );
        } else {
          services.insert(0, saved);
        }
        ok = true;
        _refreshDashboard();
      },
    );
    return ok;
  }

  Future<bool> toggleServiceActive(String serviceId) async {
    errorMessage.value = null;
    final result = await _repository.toggleServiceActive(serviceId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        services.assignAll(
          services.map((s) => s.id == updated.id ? updated : s).toList(),
        );
        ok = true;
        _refreshDashboard();
      },
    );
    return ok;
  }

  Future<bool> removeService(String serviceId) async {
    errorMessage.value = null;
    final result = await _repository.removeService(serviceId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (_) {
        services.removeWhere((s) => s.id == serviceId);
        ok = true;
        _refreshDashboard();
      },
    );
    return ok;
  }

  void _refreshDashboard() {
    if (Get.isRegistered<MerchantDashboardController>()) {
      Get.find<MerchantDashboardController>().loadDashboard();
    }
  }
}
