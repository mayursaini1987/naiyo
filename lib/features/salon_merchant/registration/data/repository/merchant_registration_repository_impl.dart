import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_model.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/verification_step.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository.dart';

final class MerchantRegistrationRepositoryImpl
    implements MerchantRegistrationRepository {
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

  List<String> _selectedServices = List<String>.from(availableCatalog);
  String _studioName = 'Maison Noir Grooming';
  int _currentStep = 3;
  String _estimatedRemaining = '6h remaining';
  String _registrationSubtitle = 'Shop name, SoHo address & 3 studio photos';
  String _docSubtitle = 'Bank details, GST number & PAN card';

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
              subtitle: 'Reviewing 3 barber selfies & experience',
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
    List<String> services,
  ) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.registrationServices,
        body: {'services': services},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          final raw = data['selectedServices'] as List<dynamic>? ?? services;
          return Success(raw.map((e) => e.toString()).toList());
        },
      );
    }

    try {
      _selectedServices = List<String>.from(services);
      return Success(List<String>.unmodifiable(_selectedServices));
    } catch (e) {
      return ResultError(ServerFailure('Unable to save services: $e'));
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
      }
      return await getVerificationStatus();
    } catch (e) {
      return ResultError(ServerFailure('Unable to submit studio details: $e'));
    }
  }
}
