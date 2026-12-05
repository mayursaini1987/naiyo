import 'package:naiyo/features/salon_owner/registration/data/models/studio_verification_status.dart';

class StudioVerificationModel extends StudioVerificationStatus {
  const StudioVerificationModel({
    required super.studioName,
    required super.currentStep,
    required super.totalSteps,
    required super.estimatedRemaining,
    required super.steps,
    required super.selectedServices,
  });
}
