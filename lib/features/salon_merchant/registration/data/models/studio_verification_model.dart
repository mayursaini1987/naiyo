import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/verification_step.dart';

class StudioVerificationModel extends StudioVerificationStatus {
  const StudioVerificationModel({
    required super.studioName,
    required super.currentStep,
    required super.totalSteps,
    required super.estimatedRemaining,
    required super.steps,
    required super.selectedServices,
  });

  factory StudioVerificationModel.fromJson(Map<String, dynamic> json) {
    final studioRaw = json['studio'];
    final studio = studioRaw is Map
        ? Map<String, dynamic>.from(studioRaw)
        : const <String, dynamic>{};

    final studioName = parseJsonString(
      json['studioName'] ?? studio['name'] ?? json['name'],
      'New Studio',
    );
    final isVerified =
        parseJsonBool(studio['isVerified']) ||
        parseJsonString(json['status']).toLowerCase() == 'verified';
    final hasStudio = studio.isNotEmpty || studioName != 'New Studio';
    final currentStep = parseJsonInt(
      json['currentStep'],
      isVerified ? 4 : (hasStudio ? 3 : 1),
    );
    final totalSteps = parseJsonInt(json['totalSteps'], 4);
    final estimatedRemaining = parseJsonString(
      json['estimatedRemaining'],
      isVerified ? 'Verified & Live' : '6h remaining',
    );
    final address = parseJsonString(studio['address']);
    final city = parseJsonString(studio['city']);
    final locationSummary = [address, city].where((s) => s.isNotEmpty).join(', ');
    final rawServices = json['selectedServices'] as List<dynamic>? ?? const [];

    return StudioVerificationModel(
      studioName: studioName,
      currentStep: currentStep,
      totalSteps: totalSteps,
      estimatedRemaining: estimatedRemaining,
      steps: [
        VerificationStep(
          stepNumber: 1,
          title: 'Registration',
          subtitle: locationSummary.isNotEmpty
              ? locationSummary
              : 'Shop name & studio address',
          state: hasStudio
              ? VerificationStepState.done
              : VerificationStepState.active,
        ),
        VerificationStep(
          stepNumber: 2,
          title: 'Document Verification',
          subtitle: 'Bank details, GST number & PAN card',
          state: currentStep >= 3
              ? VerificationStepState.done
              : (currentStep == 2
                    ? VerificationStepState.active
                    : VerificationStepState.pending),
        ),
        VerificationStep(
          stepNumber: 3,
          title: 'Staff & Shop Check',
          subtitle: 'Reviewing studio roster & compliance',
          state: currentStep >= 4
              ? VerificationStepState.done
              : (currentStep == 3
                    ? VerificationStepState.active
                    : VerificationStepState.pending),
        ),
        VerificationStep(
          stepNumber: 4,
          title: 'Verified Studio',
          subtitle: 'Go live on Naiyo consumer search',
          state: currentStep >= 4
              ? VerificationStepState.done
              : VerificationStepState.pending,
        ),
      ],
      selectedServices: rawServices.map((s) => s.toString()).toList(),
    );
  }
}
