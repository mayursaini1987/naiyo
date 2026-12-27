import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/verification_step.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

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
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          return Column(
            children: [
              _TrackerRow(step: step),
              if (index < steps.length - 1)
                const Divider(height: 1, color: AppColorConstants.border),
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
      VerificationStepState.done => AppColorConstants.verifiedGreen,
      VerificationStepState.active => AppColorConstants.primary,
      VerificationStepState.pending => AppColorConstants.textSecondary,
    };

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 15.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: _StepIndicatorIcon(state: step.state),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${step.stepNumber}. ${step.title}',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  step.subtitle,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    height: 1.35,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            step.state.label,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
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
          width: 22.r,
          height: 22.r,
          decoration: const BoxDecoration(
            color: AppColorConstants.verifiedGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            size: 14.r,
            color: AppColorConstants.white,
          ),
        ),
      VerificationStepState.active => Container(
          width: 22.r,
          height: 22.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColorConstants.primary,
              width: 1.6.r,
            ),
          ),
          child: Icon(
            Icons.more_horiz_rounded,
            size: 14.r,
            color: AppColorConstants.primary,
          ),
        ),
      VerificationStepState.pending => Container(
          width: 22.r,
          height: 22.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColorConstants.textSecondary,
              width: 1.4.r,
            ),
          ),
        ),
    };
  }
}
