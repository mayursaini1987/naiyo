import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Shared bottom navigation bar for the Customer shell and booking screen.
class CustomerBottomNavBar extends StatelessWidget {
  const CustomerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.roundedTop = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool roundedTop;

  @override
  Widget build(BuildContext context) {
    final borderRadius = roundedTop
        ? BorderRadius.vertical(top: Radius.circular(24.r))
        : BorderRadius.zero;

    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: borderRadius,
        border: const Border(
          top: BorderSide(color: AppColorConstants.border, width: 1),
        ),
        boxShadow: roundedTop
            ? [
                BoxShadow(
                  color: AppColorConstants.shadowLight,
                  blurRadius: 12.r,
                  offset: Offset(0, -3.h),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColorConstants.cardSurface,
          elevation: 0,
          selectedItemColor: AppColorConstants.primary,
          unselectedItemColor: AppColorConstants.textSecondary,
          selectedLabelStyle: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.card_giftcard_outlined),
              activeIcon: Icon(Icons.card_giftcard_rounded),
              label: 'Reward',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Booking',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
