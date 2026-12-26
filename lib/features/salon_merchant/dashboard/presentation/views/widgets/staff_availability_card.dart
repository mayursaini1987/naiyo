import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/staff_member_status.dart';

/// Displays each staff member's floor availability with a clear status badge
/// and a switch to change it, plus an Add action to manage the roster.
class StaffAvailabilityCard extends StatelessWidget {
  const StaffAvailabilityCard({
    super.key,
    required this.staff,
    required this.onToggleStaff,
    required this.onAddStaff,
  });

  final List<StaffMemberStatus> staff;
  final ValueChanged<String> onToggleStaff;
  final VoidCallback onAddStaff;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (staff.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              child: Text(
                'No staff added yet. Add a team member to start taking bookings.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            )
          else
            for (var i = 0; i < staff.length; i++) ...[
              _StaffAvailabilityRow(
                member: staff[i],
                onToggle: () => onToggleStaff(staff[i].id),
              ),
              if (i < staff.length - 1)
                const Divider(height: 1, color: AppColorConstants.border),
            ],
          const Divider(height: 1, color: AppColorConstants.border),
          Material(
            color: AppColorConstants.transparent,
            child: InkWell(
              key: const Key('staff_add_button'),
              onTap: onAddStaff,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                child: Row(
                  children: [
                    Container(
                      width: 30.r,
                      height: 30.r,
                      decoration: const BoxDecoration(
                        color: AppColorConstants.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 16.r,
                        color: AppColorConstants.primary,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'Add',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.primary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18.r,
                      color: AppColorConstants.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaffAvailabilityRow extends StatelessWidget {
  const _StaffAvailabilityRow({required this.member, required this.onToggle});

  final StaffMemberStatus member;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isOnFloor = member.isOnFloor;
    final role = (member.roleDesignation ?? '').trim();
    final trimmedName = member.name.trim();
    final initial = trimmedName.isNotEmpty ? trimmedName[0].toUpperCase() : 'S';
    final statusColor = isOnFloor
        ? AppColorConstants.verifiedGreen
        : AppColorConstants.textSecondary;
    final statusBackground = isOnFloor
        ? AppColorConstants.verifiedBg
        : AppColorConstants.sandBackground;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: Key('staff_availability_row_${member.id}'),
              borderRadius: BorderRadius.circular(14.r),
              onTap: onToggle,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: Row(
                  children: [
                    SizedBox(
                      width: 42.r,
                      height: 42.r,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 42.r,
                            height: 42.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOnFloor
                                  ? AppColorConstants.verifiedBg
                                  : AppColorConstants.sandBackground,
                              border: Border.all(
                                color: isOnFloor
                                    ? AppColorConstants.verifiedGreen
                                    : AppColorConstants.border,
                                width: isOnFloor ? 2.r : 1.5.r,
                              ),
                            ),
                            child: Text(
                              initial,
                              style: TextStyle(
                                fontSize: AppFontSizes.body.sp,
                                fontWeight: FontWeight.w700,
                                color: isOnFloor
                                    ? AppColorConstants.verifiedGreen
                                    : AppColorConstants.textSecondary,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -1.r,
                            bottom: -1.r,
                            child: Container(
                              width: 16.r,
                              height: 16.r,
                              decoration: BoxDecoration(
                                color: isOnFloor
                                    ? AppColorConstants.verifiedGreen
                                    : AppColorConstants.textSecondary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColorConstants.white,
                                  width: 2.r,
                                ),
                              ),
                              child: Icon(
                                isOnFloor
                                    ? Icons.check_rounded
                                    : Icons.remove_rounded,
                                size: 10.r,
                                color: AppColorConstants.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              if (role.isNotEmpty) ...[
                                Flexible(
                                  child: Text(
                                    role,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: AppFontSizes.caption.sp,
                                      color: AppColorConstants.textSecondary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6.w),
                              ],
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: statusBackground,
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: isOnFloor
                                        ? AppColorConstants.verifiedGreen
                                              .withValues(alpha: 0.35)
                                        : AppColorConstants.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5.r,
                                      height: 5.r,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 3.w),
                                    Text(
                                      isOnFloor ? 'On Floor' : 'Off Floor',
                                      style: TextStyle(
                                        fontSize: AppFontSizes.caption.sp,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Semantics(
            toggled: isOnFloor,
            button: true,
            label: 'Toggle floor availability for ${member.name}',
            child: Switch.adaptive(
              key: Key('staff_availability_toggle_${member.id}'),
              value: isOnFloor,
              activeTrackColor: AppColorConstants.verifiedGreen,
              inactiveTrackColor: AppColorConstants.border,
              onChanged: (_) => onToggle(),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
