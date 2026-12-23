import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository.dart';

final class MerchantStaffServicesRepositoryImpl
    implements MerchantStaffServicesRepository {
  MerchantStaffServicesRepositoryImpl({ApiClient? apiClient})
    : _api = apiClient;

  final ApiClient? _api;

  final List<MerchantStaffMember> _staff = [
    const MerchantStaffMember(
      id: 'staff_julien',
      name: 'Julien M.',
      roleDesignation: 'Master Barber',
      specialty: 'Master Fade & Scissor Cut',
      experienceYears: 7,
      rating: 4.9,
      shiftLabel: '10:00 AM – 7:00 PM',
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    ),
    const MerchantStaffMember(
      id: 'staff_elena',
      name: 'Elena V.',
      roleDesignation: 'Senior Stylist',
      specialty: 'Editorial Styling & Skin Fade',
      experienceYears: 5,
      rating: 4.8,
      shiftLabel: '11:00 AM – 8:00 PM',
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    ),
    const MerchantStaffMember(
      id: 'staff_marcus',
      name: 'Marcus C.',
      roleDesignation: 'Beard Specialist',
      specialty: 'Beard Sculpt & Hot Towel',
      experienceYears: 4,
      rating: 4.9,
      shiftLabel: '12:00 PM – 9:00 PM',
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    ),
  ];

  final List<MerchantServiceItem> _services = [
    const MerchantServiceItem(
      id: 'srv_1',
      name: 'Atelier Cut & Beard',
      category: 'Hair & Beard',
      durationMinutes: 45,
      price: 48,
      description: 'Precision shear cut, razor line-up & hot towel ritual.',
    ),
    const MerchantServiceItem(
      id: 'srv_2',
      name: 'Signature Skin Fade',
      category: 'Haircut',
      durationMinutes: 35,
      price: 38,
      description: 'Zero-gap skin fade with clarifying scalp wash.',
    ),
    const MerchantServiceItem(
      id: 'srv_3',
      name: 'Beard Sculpt & Steam',
      category: 'Beard Ritual',
      durationMinutes: 30,
      price: 28,
      description: 'Aromatic steam, straight razor trim & cedarwood oil.',
    ),
    const MerchantServiceItem(
      id: 'srv_4',
      name: 'Hot Towel Shave',
      category: 'Hot Towel',
      durationMinutes: 30,
      price: 30,
      description: 'Classic lather shave with soothing eucalyptus towel.',
    ),
    const MerchantServiceItem(
      id: 'srv_5',
      name: 'Botanical Scalp Detox',
      category: 'Treatments',
      durationMinutes: 40,
      price: 45,
      description: 'Exfoliating clay mask, mist therapy & acupressure massage.',
    ),
    const MerchantServiceItem(
      id: 'srv_6',
      name: 'Classic Scissor Cut',
      category: 'Haircut',
      durationMinutes: 40,
      price: 42,
      description: 'Tailored scissor-over-comb cut and matte finish.',
    ),
  ];

  @override
  Future<Result<List<MerchantStaffMember>>> getStaff() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.staff);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) => Success(
          extractApiMapList(envelope)
              .map(MerchantStaffMember.fromJson)
              .toList(),
        ),
      );
    }

    try {
      return Success(List<MerchantStaffMember>.unmodifiable(_staff));
    } catch (e) {
      return ResultError(ServerFailure('Unable to load staff: $e'));
    }
  }

  @override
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
  }) async {
    if (name.trim().isEmpty) {
      return const ResultError(ValidationFailure('Staff name is required.'));
    }

    final cleanRoleDesignation = roleDesignation.trim();
    final cleanSpecialty = specialty.trim().isEmpty
        ? 'Senior Stylist'
        : specialty.trim();
    final cleanShiftLabel = shiftLabel.trim().isEmpty
        ? '10:00 AM – 7:00 PM'
        : shiftLabel.trim();

    String? photoUrl;
    String? documentUrl;
    if (photo != null) {
      final upload = await uploadOrEncodeStudioMedia(
        media: photo,
        mediaRole: 'kyc_doc',
        apiClient: _api,
      );
      if (upload is ResultError<String>) return ResultError(upload.failure);
      photoUrl = (upload as Success<String>).data;
    }
    if (govIdDocument != null) {
      final upload = await uploadOrEncodeStudioMedia(
        media: govIdDocument,
        mediaRole: 'kyc_doc',
        apiClient: _api,
      );
      if (upload is ResultError<String>) return ResultError(upload.failure);
      documentUrl = (upload as Success<String>).data;
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.staff,
        body: {
          if (id != null && id.isNotEmpty) 'id': id,
          'name': name.trim(),
          'roleDesignation': cleanRoleDesignation,
          'specialty': cleanSpecialty,
          'experienceYears': experienceYears,
          'shiftLabel': cleanShiftLabel,
          if (id == null || id.isEmpty) 'isOnFloor': true,
          'isIdVerified': isIdVerified,
          'isSelfieVerified': isSelfieVerified,
          if (govIdType != null) 'govIdType': govIdType.trim(),
          if (govIdNumber != null) 'govIdNumber': govIdNumber.trim(),
          if (photoUrl != null) 'photoUrl': photoUrl,
          if (documentUrl != null) 'govIdDocUrl': documentUrl,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantStaffMember.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      if (id != null && id.isNotEmpty) {
        final idx = _staff.indexWhere((s) => s.id == id);
        if (idx != -1) {
          final updated = _staff[idx].copyWith(
            name: name.trim(),
            roleDesignation: cleanRoleDesignation,
            specialty: cleanSpecialty,
            experienceYears: experienceYears,
            shiftLabel: cleanShiftLabel,
            isIdVerified: isIdVerified,
            isSelfieVerified: isSelfieVerified,
            photoUrl: photoUrl,
            govIdDocUrl: documentUrl,
            govIdType: govIdType,
            govIdNumber: govIdNumber,
          );
          _staff[idx] = updated;
          return Success(updated);
        }
      }

      final member = MerchantStaffMember(
        id: 'staff_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        roleDesignation: cleanRoleDesignation,
        specialty: cleanSpecialty,
        experienceYears: experienceYears,
        rating: 4.8,
        shiftLabel: cleanShiftLabel,
        isOnFloor: true,
        isIdVerified: isIdVerified,
        isSelfieVerified: isSelfieVerified,
        photoUrl: photoUrl ?? '',
        govIdDocUrl: documentUrl ?? '',
        govIdType: govIdType ?? '',
        govIdNumber: govIdNumber ?? '',
      );
      _staff.add(member);
      return Success(member);
    } catch (e) {
      return ResultError(ServerFailure('Unable to add staff: $e'));
    }
  }

  @override
  Future<Result<MerchantStaffMember>> toggleStaffFloor(String staffId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.staffToggle,
        body: {'staffId': staffId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantStaffMember.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final idx = _staff.indexWhere((s) => s.id == staffId);
      if (idx == -1) {
        return const ResultError(ServerFailure('Staff member not found.'));
      }
      final updated = _staff[idx].copyWith(isOnFloor: !_staff[idx].isOnFloor);
      _staff[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update staff: $e'));
    }
  }

  @override
  Future<Result<void>> removeStaff(String staffId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.staffDelete,
        body: {'staffId': staffId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (_) => const Success(null),
      );
    }

    try {
      _staff.removeWhere((s) => s.id == staffId);
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Unable to remove staff: $e'));
    }
  }

  @override
  Future<Result<List<MerchantServiceItem>>> getServices() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.services);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) => Success(
          extractApiMapList(envelope)
              .map(MerchantServiceItem.fromJson)
              .toList(),
        ),
      );
    }

    try {
      return Success(List<MerchantServiceItem>.unmodifiable(_services));
    } catch (e) {
      return ResultError(ServerFailure('Unable to load services: $e'));
    }
  }

  @override
  Future<Result<MerchantServiceItem>> upsertService({
    String? id,
    required String name,
    required String category,
    required int durationMinutes,
    required double price,
    required String description,
  }) async {
    if (name.trim().isEmpty) {
      return const ResultError(
        ValidationFailure('Service name cannot be empty.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.services,
        body: {
          if (id != null && id.isNotEmpty) 'id': id,
          'name': name.trim(),
          'category': category.trim().isEmpty ? 'Haircut' : category.trim(),
          'durationMinutes': durationMinutes,
          'price': price,
          'description': description.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantServiceItem.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      if (id != null) {
        final idx = _services.indexWhere((s) => s.id == id);
        if (idx != -1) {
          final updated = _services[idx].copyWith(
            name: name.trim(),
            category: category.trim(),
            durationMinutes: durationMinutes,
            price: price,
            description: description.trim(),
          );
          _services[idx] = updated;
          return Success(updated);
        }
      }

      final created = MerchantServiceItem(
        id: 'srv_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        category: category.trim().isEmpty ? 'Haircut' : category.trim(),
        durationMinutes: durationMinutes,
        price: price,
        description: description.trim(),
      );
      _services.insert(0, created);
      return Success(created);
    } catch (e) {
      return ResultError(ServerFailure('Unable to save service: $e'));
    }
  }

  @override
  Future<Result<MerchantServiceItem>> toggleServiceActive(
    String serviceId,
  ) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.servicesToggle,
        body: {'serviceId': serviceId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantServiceItem.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final idx = _services.indexWhere((s) => s.id == serviceId);
      if (idx == -1) {
        return const ResultError(ServerFailure('Service not found.'));
      }
      final updated = _services[idx].copyWith(
        isActive: !_services[idx].isActive,
      );
      _services[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to toggle service: $e'));
    }
  }

  @override
  Future<Result<void>> removeService(String serviceId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.servicesDelete,
        body: {'serviceId': serviceId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (_) => const Success(null),
      );
    }

    try {
      _services.removeWhere((s) => s.id == serviceId);
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Unable to remove service: $e'));
    }
  }
}
