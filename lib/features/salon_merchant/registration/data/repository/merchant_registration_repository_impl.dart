import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_model.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/verification_step.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';
import 'package:naiyo/features/shared/service_catalog/data/service_catalog_provider.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository.dart';

final class MerchantRegistrationRepositoryImpl
    implements MerchantRegistrationRepository, ServiceCatalogProvider {
  MerchantRegistrationRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

  static const List<String> availableCatalog = [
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
  ];

  static final ServiceCatalog _offlineServiceCatalog =
      ServiceCatalog.fromNames(availableCatalog);

  List<String> _selectedServices = List<String>.from(availableCatalog);
  List<String> _selectedServiceIds = _offlineServiceCatalog.categories
      .expand((category) => category.subcategories)
      .expand((subcategory) => subcategory.services)
      .map((service) => service.id)
      .toList();
  String _studioName = 'Maison Noir Grooming';
  int _currentStep = 3;
  String _estimatedRemaining = '6h remaining';
  String _verificationStatus = 'pending';
  bool _isVerified = false;
  String _registrationSubtitle =
      'Shop name, opening date, Indian PIN code & 3+ banner photos';
  String _docSubtitle = 'PAN, GST/exemption, licenses & bank IFSC';
  StudioOnboardingDetails? _onboardingDetails;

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
  Future<Result<StudioVerificationStatus>> getVerificationStatus() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.registration);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StudioVerificationModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      return Success(
        StudioVerificationModel(
          studioName: _studioName,
          currentStep: _currentStep,
          totalSteps: 4,
          estimatedRemaining: _estimatedRemaining,
          verificationStatus: _verificationStatus,
          isVerified: _isVerified,
          isUnderReview:
              !_isVerified &&
              (_verificationStatus == 'under_review' ||
                  _verificationStatus == 'submitted'),
          onboardingDetails: _onboardingDetails,
          steps: [
            VerificationStep(
              stepNumber: 1,
              title: 'Registration',
              subtitle: _registrationSubtitle,
              state: VerificationStepState.done,
            ),
            VerificationStep(
              stepNumber: 2,
              title: 'Document Verification',
              subtitle: _docSubtitle,
              state: VerificationStepState.done,
            ),
            VerificationStep(
              stepNumber: 3,
              title: 'Staff & Shop Check',
              subtitle: 'Reviewing banner photos, barber selfies & hygiene',
              state: _currentStep >= 4
                  ? VerificationStepState.done
                  : VerificationStepState.active,
            ),
            VerificationStep(
              stepNumber: 4,
              title: 'Verified Studio',
              subtitle: 'Go live on Naiyo consumer search',
              state: _currentStep >= 4
                  ? VerificationStepState.done
                  : VerificationStepState.pending,
            ),
          ],
          selectedServices: List<String>.unmodifiable(_selectedServices),
          selectedServiceIds: List<String>.unmodifiable(_selectedServiceIds),
        ),
      );
    } catch (e) {
      return ResultError(
        ServerFailure('Unable to load verification status: $e'),
      );
    }
  }

  @override
  Future<Result<List<String>>> updateSelectedServices(
    List<String> serviceIds,
  ) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.registrationServices,
        body: {'serviceIds': serviceIds},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          final raw = data['selectedServices'] ?? data['selected_services'];
          final rawIds =
              data['selectedServiceIds'] ?? data['selected_service_ids'];
          final savedIds = rawIds is List
              ? rawIds.map((e) => e.toString()).toList()
              : serviceIds;
          if (raw is List) {
            final saved = raw.map((e) => e.toString()).toList();
            // Some successful responses omit the persisted list or return a
            // stale empty list. Keep the selection the user just submitted.
            if (saved.isNotEmpty || serviceIds.isEmpty) {
              _selectedServiceIds = savedIds;
              return Success(List<String>.unmodifiable(saved));
            }
          }
          _selectedServiceIds = savedIds;
          return Success(List<String>.unmodifiable(serviceIds));
        },
      );
    }

    try {
      final namesById = {
        for (final category in _offlineServiceCatalog.categories)
          for (final subcategory in category.subcategories)
            for (final service in subcategory.services) service.id: service.name,
      };
      _selectedServiceIds = List<String>.from(serviceIds);
      _selectedServices = serviceIds
          .map((id) => namesById[id])
          .whereType<String>()
          .toList();
      return Success(List<String>.unmodifiable(_selectedServices));
    } catch (e) {
      return ResultError(ServerFailure('Unable to save services: $e'));
    }
  }

  @override
  Future<Result<String>> uploadStudioMedia({
    required PickedStudioMedia media,
    required String mediaRole,
    String? categoryTag,
  }) async {
    return uploadOrEncodeStudioMedia(
      media: media,
      mediaRole: mediaRole,
      categoryTag: categoryTag,
      apiClient: _api,
    );
  }

  @override
  Future<Result<StudioVerificationStatus>> submitFullOnboarding(
    StudioOnboardingDetails details, {
    bool submitForVerification = true,
  }) async {
    if (details.businessProfile.studioName.trim().isEmpty) {
      return const ResultError(
        ValidationFailure('Salon / Studio name is required.'),
      );
    }

    if (submitForVerification && !details.media.hasMandatoryMedia) {
      return const ResultError(
        ValidationFailure(
          'Cover banner, storefront photo, and at least 3 banner slider photos are mandatory.',
        ),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.registration,
        body: details.toRegistrationPayload(
          submitForVerification: submitForVerification,
        ),
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StudioVerificationModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final last4 = details.banking.accountNumber.replaceAll(RegExp(r'\D'), '');
      final computedLast4 = last4.length >= 4
          ? last4.substring(last4.length - 4)
          : details.banking.accountLast4;
      final mask = computedLast4.isNotEmpty
          ? '${details.banking.bankName} ••$computedLast4'.trim()
          : details.banking.accountNumberMasked;

      _onboardingDetails = StudioOnboardingDetails(
        businessProfile: details.businessProfile,
        location: details.location,
        media: details.media,
        compliance: IndianBusinessCompliance(
          entityType: details.compliance.entityType,
          legalBusinessName: details.compliance.legalBusinessName,
          panNumber: details.compliance.panNumber.toUpperCase(),
          panDocUrl: details.compliance.panDocUrl,
          isGstRegistered: details.compliance.isGstRegistered,
          gstNumber: details.compliance.gstNumber.toUpperCase(),
          gstDocUrl: details.compliance.gstDocUrl,
          udyamNumber: details.compliance.udyamNumber.toUpperCase(),
          cinLlpin: details.compliance.cinLlpin.toUpperCase(),
          entityDeedDocUrl: details.compliance.entityDeedDocUrl,
          shopActNumber: details.compliance.shopActNumber,
          shopActState: details.compliance.shopActState,
          shopActDocUrl: details.compliance.shopActDocUrl,
          tradeLicenseNumber: details.compliance.tradeLicenseNumber,
          tradeLicenseExpiry: details.compliance.tradeLicenseExpiry,
          tradeLicenseDocUrl: details.compliance.tradeLicenseDocUrl,
          hygieneSigned: details.compliance.hygieneSigned,
          verificationStatus: submitForVerification ? 'under_review' : 'draft',
        ),
        banking: IndianBankSettlementDetails(
          accountHolderName: details.banking.accountHolderName,
          accountType: details.banking.accountType,
          accountNumberMasked: mask,
          accountLast4: computedLast4,
          bankName: details.banking.bankName,
          ifscCode: details.banking.ifscCode.toUpperCase(),
          upiId: details.banking.upiId,
          bankProofDocUrl: details.banking.bankProofDocUrl,
          isPennyDropVerified: details.banking.isPennyDropVerified,
        ),
        ownerKyc: details.ownerKyc,
      );

      _studioName = details.businessProfile.studioName.trim();
      _verificationStatus = submitForVerification ? 'under_review' : 'pending';
      _isVerified = false;
      final locSummary = details.location.formattedSummary;
      _registrationSubtitle =
          '$locSummary · ${details.media.sliderImages.length} slider banners';
      final gstText = details.compliance.isGstRegistered
          ? 'GST ${details.compliance.gstNumber}'
          : 'GST Exempt';
      _docSubtitle =
          'PAN ${details.compliance.panNumber} · $gstText · ${mask.isEmpty ? 'Bank linked' : mask}';

      if (submitForVerification && details.media.hasMandatoryMedia) {
        _currentStep = 3;
        _estimatedRemaining = 'Under Review (6h remaining)';
      }

      return await getVerificationStatus();
    } catch (e) {
      return ResultError(ServerFailure('Unable to submit studio details: $e'));
    }
  }

  @override
  Future<Result<StudioVerificationStatus>> submitShopSetup({
    required String studioName,
    required String address,
    required String phoneNumber,
    required String gstNumber,
    required String panNumber,
    required String bankAccountMask,
    required bool photosUploaded,
    required bool hygieneSigned,
  }) async {
    if (studioName.trim().isEmpty || address.trim().isEmpty) {
      return const ResultError(
        ValidationFailure('Studio name and address are required.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.registration,
        body: {
          'studioName': studioName.trim(),
          'name': studioName.trim(),
          'address': address.trim(),
          'city': address.trim(),
          'phoneNumber': phoneNumber.trim(),
          'gstNumber': gstNumber.trim(),
          'panNumber': panNumber.trim(),
          'bankAccountMask': bankAccountMask.trim(),
          'photosUploaded': photosUploaded,
          'hygieneSigned': hygieneSigned,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StudioVerificationModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      _studioName = studioName.trim();
      _registrationSubtitle =
          '${address.trim()} · ${photosUploaded ? '3 studio photos uploaded' : 'Photos pending'}';
      _docSubtitle =
          '${bankAccountMask.trim().isEmpty ? 'Bank linked' : bankAccountMask.trim()} · GST ${gstNumber.trim().isEmpty ? 'submitted' : gstNumber.trim()}';
      if (photosUploaded && hygieneSigned) {
        _currentStep = 4;
        _estimatedRemaining = 'Verified & Live';
        _verificationStatus = 'verified';
        _isVerified = true;
      }
      return await getVerificationStatus();
    } catch (e) {
      return ResultError(ServerFailure('Unable to submit studio details: $e'));
    }
  }
}
