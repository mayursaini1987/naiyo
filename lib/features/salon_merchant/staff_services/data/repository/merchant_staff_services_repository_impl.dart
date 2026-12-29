import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/staff_role_designation.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

final class MerchantStaffServicesRepositoryImpl
    implements MerchantStaffServicesRepository {
  MerchantStaffServicesRepositoryImpl({ApiClient? apiClient})
    : _api = apiClient;

  final ApiClient? _api;
  static const String _defaultSalonShiftLabel = '09:30 AM – 09:30 PM';
  String? _lastSalonShiftLabel;

  static final ServiceCatalog _offlineServiceCatalog = ServiceCatalog.fromNames(
    const [
      'Haircut',
      'Skin Fade',
      'Beard Sculpt & Spa',
      'Hot Towel Shave',
      'Classic Scissor Cut',
      'Line-Up & Trim',
      'Hair Wash & Conditioning',
      'Head & Shoulder Massage',
      'Kids Haircut',
      'Beard Color',
      'Charcoal Facial',
      'Grooming Package',
    ],
  );
  static const List<StaffRoleDesignation> _offlineStaffRoleDesignations = [
    StaffRoleDesignation(
      id: '10000000-0000-4000-8000-000000000001',
      name: 'Senior Barber',
      displayOrder: 1,
    ),
    StaffRoleDesignation(
      id: '10000000-0000-4000-8000-000000000002',
      name: 'Master Barber',
      displayOrder: 2,
    ),
    StaffRoleDesignation(
      id: '10000000-0000-4000-8000-000000000003',
      name: 'Senior Stylist',
      displayOrder: 3,
    ),
    StaffRoleDesignation(
      id: '10000000-0000-4000-8000-000000000004',
      name: 'Lead Stylist',
      displayOrder: 4,
    ),
    StaffRoleDesignation(
      id: '10000000-0000-4000-8000-000000000005',
      name: 'Beard Specialist',
      displayOrder: 5,
    ),
    StaffRoleDesignation(
      id: '10000000-0000-4000-8000-000000000006',
      name: 'Manager',
      displayOrder: 6,
    ),
  ];

  final List<MerchantStaffMember> _staff = [
    const MerchantStaffMember(
      id: 'staff_julien',
      name: 'Julien M.',
      roleDesignationId: '10000000-0000-4000-8000-000000000002',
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
      roleDesignationId: '10000000-0000-4000-8000-000000000003',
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
      roleDesignationId: '10000000-0000-4000-8000-000000000005',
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
  Future<Result<String>> getSalonShiftLabel() async {
    final api = _api;
    if (api == null) {
      _lastSalonShiftLabel = _defaultSalonShiftLabel;
      return const Success(_defaultSalonShiftLabel);
    }

    final response = await api.get(ApiEndpoints.registration);
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) {
        final data = extractApiMap(envelope);
        final rawOnboarding = data['onboardingDetails'];
        final rawBusinessProfile = rawOnboarding is Map
            ? rawOnboarding['businessProfile']
            : data['businessProfile'];
        if (rawBusinessProfile is! Map) {
          return const Success(_defaultSalonShiftLabel);
        }
        final profile = StudioBusinessProfile.fromJson(
          Map<String, dynamic>.from(rawBusinessProfile),
        );
        final open = profile.openingTime.trim();
        final close = profile.closingTime.trim();
        final label = (open.isNotEmpty && close.isNotEmpty)
            ? '$open – $close'
            : _defaultSalonShiftLabel;
        _lastSalonShiftLabel = label;
        return Success(label);
      },
    );
  }

  @override
  Future<Result<MerchantStaffMember>> addStaff({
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
    if (name.trim().isEmpty) {
      return const ResultError(ValidationFailure('Staff name is required.'));
    }

    final cleanRoleDesignationId = roleDesignationId?.trim() ?? '';
    final cleanRoleDesignation = roleDesignation.trim();
    final selectedRole = _offlineStaffRoleDesignations
        .where(
          (role) =>
              (cleanRoleDesignationId.isNotEmpty &&
                  role.id == cleanRoleDesignationId) ||
              (cleanRoleDesignation.isNotEmpty &&
                  role.name == cleanRoleDesignation),
        )
        .firstOrNull;
    final resolvedRoleId = cleanRoleDesignationId.isNotEmpty
        ? cleanRoleDesignationId
        : selectedRole?.id;
    final resolvedRoleName = selectedRole?.name ?? cleanRoleDesignation;
    final cleanSpecialty = specialty.trim();
    final cleanShiftLabel = shiftLabel.trim().isEmpty
        ? (_lastSalonShiftLabel ?? _defaultSalonShiftLabel)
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
          if (resolvedRoleId != null && resolvedRoleId.isNotEmpty)
            'roleDesignationId': resolvedRoleId,
          'roleDesignation': resolvedRoleName,
          'specialty': cleanSpecialty,
          if (specialtyCategoryIds case final categoryIds?)
            'specialtyCategoryIds': categoryIds,
          'experienceYears': experienceYears,
          'shiftLabel': cleanShiftLabel,
          if (id == null || id.isEmpty) 'isOnFloor': true,
          'isIdVerified': isIdVerified,
          'isSelfieVerified': isSelfieVerified,
          if (govIdType case final idType?) 'govIdType': idType.trim(),
          if (govIdNumber case final idNumber?) 'govIdNumber': idNumber.trim(),
          if (photoUrl case final uploadedPhotoUrl?)
            'photoUrl': uploadedPhotoUrl,
          if (documentUrl case final uploadedDocumentUrl?)
            'govIdDocUrl': uploadedDocumentUrl,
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
            roleDesignationId: resolvedRoleId,
            roleDesignation: resolvedRoleName,
            specialty: cleanSpecialty,
            specialtyCategoryIds: specialtyCategoryIds,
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
        roleDesignationId: resolvedRoleId,
        roleDesignation: resolvedRoleName,
        specialty: cleanSpecialty,
        specialtyCategoryIds: specialtyCategoryIds ?? const <String>[],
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
  Future<Result<ServiceCatalog>> getServiceCatalog() async {
    final api = _api;
    if (api == null) {
      return Success(_offlineServiceCatalog);
    }

    final response = await api.get(ApiEndpoints.serviceCatalog);
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) =>
          Success(ServiceCatalog.fromJson(extractApiMap(envelope))),
    );
  }

  @override
  Future<Result<List<StaffRoleDesignation>>> getStaffRoleDesignations() async {
    final api = _api;
    if (api == null) {
      return Success(_offlineStaffRoleDesignations);
    }

    final response = await api.get(ApiEndpoints.staffCatalog);
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) => Success(
        extractApiMapList(envelope)
            .map(StaffRoleDesignation.fromJson)
            .where((role) => role.id.isNotEmpty && role.name.isNotEmpty)
            .toList(growable: false),
      ),
    );
  }

  @override
  Future<Result<MerchantServiceItem>> upsertService({
    String? id,
    required String name,
    required String masterServiceId,
    required int durationMinutes,
    required double price,
    required String description,
  }) async {
    if (name.trim().isEmpty || masterServiceId.trim().isEmpty) {
      return const ResultError(
        ValidationFailure('Select a named service from the master catalog.'),
      );
    }
    if (durationMinutes < 1 || durationMinutes > 480) {
      return const ResultError(
        ValidationFailure('Duration must be between 1 and 480 minutes.'),
      );
    }
    if (!price.isFinite || price <= 0) {
      return const ResultError(
        ValidationFailure('Enter a valid service price.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.services,
        body: {
          if (id != null && id.isNotEmpty) 'id': id,
          // Keep the service catalog fields and legacy aliases because older
          // deployed API handlers validate serviceName/totalMinutes.
          'name': name.trim(),
          'serviceName': name.trim(),
          'duration': durationMinutes,
          'totalMinutes': durationMinutes,
          'masterServiceId': masterServiceId.trim(),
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
      ServiceCatalogCategory? category;
      ServiceCatalogSubcategory? subcategory;
      ServiceCatalogItem? selectedService;
      for (final itemCategory in _offlineServiceCatalog.categories) {
        for (final itemSubcategory in itemCategory.subcategories) {
          for (final itemService in itemSubcategory.services) {
            if (itemService.id == masterServiceId) {
              category = itemCategory;
              subcategory = itemSubcategory;
              selectedService = itemService;
            }
          }
        }
      }
      if (category == null || subcategory == null || selectedService == null) {
        return const ResultError(
          ValidationFailure('Selected service is not in the master catalog.'),
        );
      }
      if (id != null) {
        final idx = _services.indexWhere((s) => s.id == id);
        if (idx != -1) {
          final updated = _services[idx].copyWith(
            masterServiceId: masterServiceId,
            name: name.trim(),
            category: category.name,
            subcategoryName: subcategory.name,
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
        masterServiceId: masterServiceId,
        name: name.trim(),
        category: category.name,
        subcategoryName: subcategory.name,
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
