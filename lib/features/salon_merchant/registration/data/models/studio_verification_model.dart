import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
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
    super.onboardingDetails,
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
    final rawServices =
        json['selectedServices'] ??
        json['selected_services'] ??
        studio['selectedServices'] ??
        studio['selected_services'] ??
        json['services'] ??
        const [];

    final hasStructuredDetails =
        json['businessProfile'] != null ||
        json['location'] != null ||
        json['media'] != null ||
        json['compliance'] != null ||
        json['banking'] != null ||
        json['ownerKyc'] != null;
    final onboardingDetails = hasStructuredDetails
        ? StudioOnboardingDetails.fromJson(json)
        : null;

    final rawSteps = json['steps'] as List<dynamic>? ?? const [];
    final parsedSteps = rawSteps
        .whereType<Map<dynamic, dynamic>>()
        .map((item) {
          final m = Map<String, dynamic>.from(item);
          final stateStr = parseJsonString(m['state'], 'pending').toLowerCase();
          final state = switch (stateStr) {
            'done' => VerificationStepState.done,
            'active' => VerificationStepState.active,
            _ => VerificationStepState.pending,
          };
          return VerificationStep(
            stepNumber: parseJsonInt(m['stepNumber'], 1),
            title: parseJsonString(m['title']),
            subtitle: parseJsonString(m['subtitle']),
            state: state,
          );
        })
        .where((s) => s.title.isNotEmpty)
        .toList();

    return StudioVerificationModel(
      studioName: studioName,
      currentStep: currentStep,
      totalSteps: totalSteps,
      estimatedRemaining: estimatedRemaining,
      steps: parsedSteps.isNotEmpty
          ? parsedSteps
          : [
              VerificationStep(
                stepNumber: 1,
                title: 'Registration',
                subtitle: locationSummary.isNotEmpty
                    ? locationSummary
                    : 'Shop name, opening date, location & banners',
                state: hasStudio
                    ? VerificationStepState.done
                    : VerificationStepState.active,
              ),
              VerificationStep(
                stepNumber: 2,
                title: 'Document Verification',
                subtitle: 'PAN, GST/exemption, licenses & bank IFSC',
                state: currentStep >= 3
                    ? VerificationStepState.done
                    : (currentStep == 2
                          ? VerificationStepState.active
                          : VerificationStepState.pending),
              ),
              VerificationStep(
                stepNumber: 3,
                title: 'Staff & Shop Check',
                subtitle: 'Reviewing banner photos, roster & hygiene',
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
      selectedServices: rawServices is List
          ? rawServices
                .map((service) {
                  if (service is Map) {
                    final item = Map<String, dynamic>.from(service);
                    return parseJsonString(
                      item['name'] ??
                          item['serviceName'] ??
                          item['service_name'] ??
                          item['title'],
                    );
                  }
                  return service.toString();
                })
                .where((service) => service.trim().isNotEmpty)
                .toList()
          : const [],
      onboardingDetails: onboardingDetails,
    );
  }
}
