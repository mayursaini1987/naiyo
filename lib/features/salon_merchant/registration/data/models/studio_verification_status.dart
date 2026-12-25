import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/verification_step.dart';

/// Aggregate verification status & selected catalog for a newly registered studio.
class StudioVerificationStatus {
  const StudioVerificationStatus({
    required this.studioName,
    required this.currentStep,
    required this.totalSteps,
    required this.estimatedRemaining,
    required this.steps,
    required this.selectedServices,
    this.selectedServiceIds = const <String>[],
    this.verificationStatus = 'pending',
    this.isVerified = false,
    this.isUnderReview = false,
    this.isRejected = false,
    this.rejectionReason,
    this.onboardingDetails,
  });

  final String studioName;
  final int currentStep;
  final int totalSteps;
  final String estimatedRemaining;
  final List<VerificationStep> steps;
  final List<String> selectedServices;
  final List<String> selectedServiceIds;
  final String verificationStatus;
  final bool isVerified;
  final bool isUnderReview;
  final bool isRejected;
  final String? rejectionReason;
  bool get hasDeclinedDocuments =>
      isRejected ||
      verificationStatus == 'rejected' ||
      (onboardingDetails?.declinedReviews.isNotEmpty ?? false);
  bool get canContinue => !isUnderReview;
  final StudioOnboardingDetails? onboardingDetails;

  String get servicesPreview {
    if (selectedServices.isEmpty) return 'No services selected';
    if (selectedServices.length <= 3) return selectedServices.join(', ');
    return '${selectedServices[0]}, ${selectedServices[1]},\n${selectedServices[2]}';
  }

  StudioVerificationStatus copyWith({
    List<String>? selectedServices,
    List<String>? selectedServiceIds,
    StudioOnboardingDetails? onboardingDetails,
  }) {
    return StudioVerificationStatus(
      studioName: studioName,
      currentStep: currentStep,
      totalSteps: totalSteps,
      estimatedRemaining: estimatedRemaining,
      steps: steps,
      selectedServices: selectedServices ?? this.selectedServices,
      selectedServiceIds: selectedServiceIds ?? this.selectedServiceIds,
      verificationStatus: verificationStatus,
      isVerified: isVerified,
      isUnderReview: isUnderReview,
      isRejected: isRejected,
      rejectionReason: rejectionReason,
      onboardingDetails: onboardingDetails ?? this.onboardingDetails,
    );
  }
}
