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

  @override
  Future<Result<StudioVerificationStatus>> getVerificationStatus() async {
    try {
      return Success(
        StudioVerificationModel(
          studioName: 'Maison Noir Grooming',
          currentStep: 3,
          totalSteps: 4,
          estimatedRemaining: '6h remaining',
          steps: const [
            VerificationStep(
              stepNumber: 1,
              title: 'Registration',
              subtitle: 'Shop name, SoHo address & 3 studio photos',
              state: VerificationStepState.done,
            ),
            VerificationStep(
              stepNumber: 2,
              title: 'Document Verification',
              subtitle: 'Bank details, GST number & PAN card',
              state: VerificationStepState.done,
            ),
            VerificationStep(
              stepNumber: 3,
              title: 'Staff & Shop Check',
              subtitle: 'Reviewing 3 barber selfies & experience',
              state: VerificationStepState.active,
            ),
            VerificationStep(
              stepNumber: 4,
              title: 'Verified Studio',
              subtitle: 'Go live on Naiyo customer search',
              state: VerificationStepState.pending,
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
}
