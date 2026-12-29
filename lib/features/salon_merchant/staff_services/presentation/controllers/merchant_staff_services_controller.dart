import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:get/get.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/staff_role_designation.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

/// GetX Controller managing Salon Merchant Staff roster and Services catalog.
class MerchantStaffServicesController extends GetxController {
  MerchantStaffServicesController({required this._repository});

  final MerchantStaffServicesRepository _repository;

  final RxList<MerchantStaffMember> staff = <MerchantStaffMember>[].obs;
  final RxList<MerchantServiceItem> services = <MerchantServiceItem>[].obs;
  final RxList<ServiceCatalogCategory> serviceCategories =
      <ServiceCatalogCategory>[].obs;
  final RxList<StaffRoleDesignation> roleDesignations =
      <StaffRoleDesignation>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRoleCatalogLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString catalogErrorMessage = RxnString();
  final RxnString roleCatalogErrorMessage = RxnString();
  final RxnString salonShiftLabel = RxnString();

  bool _roleCatalogLoaded = false;
  Future<void>? _roleCatalogRequest;
  Future<void>? _salonHoursRequest;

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
    catalogErrorMessage.value = null;
    final roleCatalogLoad = loadStaffRoleDesignations();
    final salonHoursLoad = loadSalonShiftLabel();

    final staffResult = await _repository.getStaff();
    final servicesResult = await _repository.getServices();
    final serviceCatalogResult = await _repository.getServiceCatalog();
    await roleCatalogLoad;
    await salonHoursLoad;
    final catalogErrors = <String>[];

    isLoading.value = false;
    staffResult.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: staff.assignAll,
    );
    servicesResult.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: services.assignAll,
    );
    serviceCatalogResult.fold(
      onFailure: (failure) => catalogErrors.add(failure.message),
      onSuccess: (catalog) {
        serviceCategories.assignAll(catalog.categories);
      },
    );
    final roleError = roleCatalogErrorMessage.value;
    if (roleError != null) catalogErrors.add(roleError);
    catalogErrorMessage.value = catalogErrors.isEmpty
        ? null
        : catalogErrors.join(' ');
  }

  Future<void> loadSalonShiftLabel({bool forceRefresh = false}) {
    if (!forceRefresh && (salonShiftLabel.value?.trim().isNotEmpty ?? false)) {
      return Future<void>.value();
    }
    final pending = _salonHoursRequest;
    if (pending != null) return pending;

    final request = _fetchSalonShiftLabel();
    _salonHoursRequest = request;
    return request.whenComplete(() {
      if (identical(_salonHoursRequest, request)) {
        _salonHoursRequest = null;
      }
    });
  }

  Future<void> _fetchSalonShiftLabel() async {
    try {
      final result = await _repository.getSalonShiftLabel();
      result.fold(
        onFailure: (_) {},
        onSuccess: (label) {
          if (label.trim().isNotEmpty) {
            salonShiftLabel.value = label.trim();
          }
        },
      );
    } catch (_) {
      // Keep existing/default shift label if salon hours cannot be fetched.
    }
  }

  Future<void> loadStaffRoleDesignations({bool forceRefresh = false}) {
    if (_roleCatalogLoaded && !forceRefresh) return Future<void>.value();
    final pending = _roleCatalogRequest;
    if (pending != null) return pending;

    final request = _fetchStaffRoleDesignations();
    _roleCatalogRequest = request;
    return request.whenComplete(() {
      if (identical(_roleCatalogRequest, request)) {
        _roleCatalogRequest = null;
      }
    });
  }

  Future<void> _fetchStaffRoleDesignations() async {
    isRoleCatalogLoading.value = true;
    roleCatalogErrorMessage.value = null;
    try {
      final result = await _repository.getStaffRoleDesignations();
      result.fold(
        onFailure: (failure) => roleCatalogErrorMessage.value = failure.message,
        onSuccess: (roles) {
          roleDesignations.assignAll(roles);
          _roleCatalogLoaded = true;
        },
      );
    } catch (error) {
      roleCatalogErrorMessage.value = 'Unable to load staff roles: $error';
    } finally {
      isRoleCatalogLoading.value = false;
    }
  }

  Future<bool> addStaff({
    String? id,
    required String name,
    String? roleDesignationId,
    String roleDesignation = '',
    required String specialty,
    List<String>? specialtyCategoryIds,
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
      roleDesignationId: roleDesignationId,
      roleDesignation: roleDesignation,
      specialty: specialty,
      specialtyCategoryIds: specialtyCategoryIds,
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
    required String masterServiceId,
    required int durationMinutes,
    required double price,
    required String description,
  }) async {
    final result = await _repository.upsertService(
      id: id,
      name: name,
      masterServiceId: masterServiceId,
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

  Future<List<ServiceCatalogCategory>> loadServiceCatalog() async {
    final result = await _repository.getServiceCatalog();
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (catalog) => catalog.categories,
    );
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
