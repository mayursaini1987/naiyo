import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Descriptor for a mandatory pre-verification studio or compliance step.
class MandatoryStepSpec {
  const MandatoryStepSpec({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.isNextAction,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isNextAction;
  final String actionLabel;
  final VoidCallback onTap;
}

/// Segmented multi-bar progress indicator for mandatory studio & KYC launch steps.
class SegmentedLaunchProgressBar extends StatelessWidget {
  const SegmentedLaunchProgressBar({
    super.key,
    required this.completedSteps,
  });

  final List<bool> completedSteps;

  @override
  Widget build(BuildContext context) {
    final firstIncomplete = completedSteps.indexWhere((done) => !done);

    return Row(
      children: List.generate(completedSteps.length, (index) {
        final done = completedSteps[index];
        final isCurrent = !done && index == firstIncomplete;
        final color = done
            ? AppColorConstants.success
            : (isCurrent
                  ? AppColorConstants.primary
                  : AppColorConstants.dividerWarm);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < completedSteps.length - 1 ? 6.w : 0,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 5.h,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999.r),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Compact pill badge used for section status labels across the launch overview.
class OverviewStatusPill extends StatelessWidget {
  const OverviewStatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

/// Section header row pairing an uppercase label with a status pill or hint.
class OverviewSectionHeader extends StatelessWidget {
  const OverviewSectionHeader({
    super.key,
    required this.title,
    required this.trailing,
  });

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppColorConstants.espresso,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        trailing,
      ],
    );
  }
}

/// Highlighted card housing mandatory steps required for studio review submission.
class MandatoryStepsCard extends StatelessWidget {
  const MandatoryStepsCard({
    super.key,
    required this.steps,
  });

  final List<MandatoryStepSpec> steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: AppColorConstants.primary.withValues(alpha: 0.35),
          width: 1.4.r,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index < steps.length - 1 ? 8.h : 0),
            child: _MandatoryStepRow(step: step),
          );
        }),
      ),
    );
  }
}

class _MandatoryStepRow extends StatelessWidget {
  const _MandatoryStepRow({required this.step});

  final MandatoryStepSpec step;

  @override
  Widget build(BuildContext context) {
    final rowBg = step.isNextAction
        ? AppColorConstants.creamBadge
        : AppColorConstants.sandBackground;
    final rowBorder = step.isNextAction
        ? AppColorConstants.primary
        : AppColorConstants.transparent;
    final iconBg = step.isDone
        ? AppColorConstants.verifiedBg
        : (step.isNextAction
              ? AppColorConstants.primary
              : AppColorConstants.secondaryContainer);
    final iconColor = step.isDone
        ? AppColorConstants.verifiedGreen
        : (step.isNextAction
              ? AppColorConstants.white
              : AppColorConstants.primary);

    return Material(
      color: rowBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.r),
        side: BorderSide(color: rowBorder, width: 1.2.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: step.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  step.isDone ? Icons.check_rounded : step.icon,
                  size: 20.r,
                  color: iconColor,
                ),
              ),
              SizedBox(width: 11.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      step.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              if (step.isNextAction)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.primary,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    step.actionLabel,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.white,
                    ),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  child: Text(
                    step.actionLabel,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      color: step.isDone
                          ? AppColorConstants.verifiedGreen
                          : AppColorConstants.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact two-column tile for quick Services and Barbers setup.
class QuickFloorActionTile extends StatelessWidget {
  const QuickFloorActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlightSubtitle = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlightSubtitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: const BorderSide(color: AppColorConstants.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: AppColorConstants.secondaryContainer,
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  icon,
                  size: 19.r,
                  color: AppColorConstants.primary,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: highlightSubtitle
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: highlightSubtitle
                            ? AppColorConstants.primary
                            : AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reassurance strip summarizing automatic draft persistence and 24-hour verification SLA.
class VerificationSlaStrip extends StatelessWidget {
  const VerificationSlaStrip({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: AppColorConstants.verifiedBg,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: AppColorConstants.verifiedGreen.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 18.r,
            color: AppColorConstants.verifiedGreen,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: AppColorConstants.verifiedGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
