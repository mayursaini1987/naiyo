/// Progress state for each stage in the 24-hour studio verification flow.
enum VerificationStepState {
  done('Done'),
  active('Active'),
  pending('Pending');

  const VerificationStepState(this.label);

  final String label;
}

/// Single verification milestone in the studio onboarding tracker.
class VerificationStep {
  const VerificationStep({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final int stepNumber;
  final String title;
  final String subtitle;
  final VerificationStepState state;
}
