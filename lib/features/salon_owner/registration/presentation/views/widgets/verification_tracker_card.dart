import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/verification_step.dart';

/// Card listing all 4 verification stages with Done, Active, and Pending status indicators.
class VerificationTrackerCard extends StatelessWidget {
  const VerificationTrackerCard({
    super.key,
    required this.steps,
  });

  final List<VerificationStep> steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          return Column(
            children: [
              _TrackerRow(step: step),
              if (index < steps.length - 1)
                const Divider(height: 1, color: AppColors.dividerWarm),
            ],
          );
        }),
      ),
    );
  }
}

class _TrackerRow extends StatelessWidget {
  const _TrackerRow({required this.step});

  final VerificationStep step;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (step.state) {
      VerificationStepState.done => AppColors.verifiedGreen,
      VerificationStepState.active => AppColors.espresso,
      VerificationStepState.pending => AppColors.mutedBrown,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: _StepIndicatorIcon(state: step.state),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${step.stepNumber}. ${step.title}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  step.subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            step.state.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: step.state == VerificationStepState.pending
                  ? FontWeight.w500
                  : FontWeight.w700,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIndicatorIcon extends StatelessWidget {
  const _StepIndicatorIcon({required this.state});

  final VerificationStepState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      VerificationStepState.done => Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.verifiedGreen,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 14,
            color: Colors.white,
          ),
        ),
      VerificationStepState.active => Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.espresso, width: 1.6),
          ),
          child: const Icon(
            Icons.more_horiz_rounded,
            size: 14,
            color: AppColors.espresso,
          ),
        ),
      VerificationStepState.pending => Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.mutedBrown, width: 1.4),
          ),
        ),
    };
  }
}
