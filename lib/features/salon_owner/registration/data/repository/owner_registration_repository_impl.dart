import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/studio_verification_model.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/verification_step.dart';
import 'package:naiyo/features/salon_owner/registration/data/repository/owner_registration_repository.dart';

final class OwnerRegistrationRepositoryImpl
    implements OwnerRegistrationRepository {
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
              subtitle: 'Go live on Naiyo customer search',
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
    try {
      if (studioName.trim().isEmpty || address.trim().isEmpty) {
        return const ResultError(
          ValidationFailure('Studio name and address are required.'),
        );
      }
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
