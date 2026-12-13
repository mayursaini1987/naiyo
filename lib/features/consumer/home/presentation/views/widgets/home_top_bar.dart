import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top bar displaying the current location selector, Refer & Earn, and Membership icons.
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.location,
    required this.onLocationTap,
    required this.onReferTap,
    required this.onMembershipTap,
  });

  final String location;
  final VoidCallback onLocationTap;
  final VoidCallback onReferTap;
  final VoidCallback onMembershipTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: onLocationTap,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColorConstants.primary,
                    size: 22.r,
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Location',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                location,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18.r,
                              color: AppColorConstants.textPrimary,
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
        SizedBox(width: 12.w),
        _CircleActionButton(
          icon: Icons.card_giftcard_outlined,
          tooltip: 'Refer & Earn',
          onTap: onReferTap,
        ),
        SizedBox(width: 10.w),
        _CircleActionButton(
          icon: Icons.workspace_premium_outlined,
          tooltip: 'Membership',
          onTap: onMembershipTap,
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      shape: const CircleBorder(
        side: BorderSide(color: AppColorConstants.border),
      ),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42.r,
            height: 42.r,
            child: Icon(icon, size: 20.r, color: AppColorConstants.textPrimary),
          ),
        ),
      ),
    );
  }
}
