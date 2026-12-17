import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Segmented role selector allowing choice between Consumer and Salon Merchant flows.
class RoleSelectorTile extends StatelessWidget {
  const RoleSelectorTile({
    super.key,
    required this.selectedRole,
    required this.onSelect,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onSelect;

  static const Color _primaryCoral = AppColorConstants.primary;
  static const Color _primaryTint = AppColorConstants.secondaryContainer;
  static const Color _textDark = AppColorConstants.textPrimary;
  static const Color _textGrey = AppColorConstants.textSecondary;
  static const Color _borderGrey = AppColorConstants.border;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: UserRole.values.map((role) {
        final isSelected = role == selectedRole;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: role == UserRole.consumer ? 6.w : 0,
              left: role == UserRole.merchant ? 6.w : 0,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10.r),
              onTap: () => onSelect(role),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 10.w),
                decoration: BoxDecoration(
                  color: isSelected ? _primaryTint : Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isSelected ? _primaryCoral : _borderGrey,
                    width: isSelected ? 1.4.r : 1.0.r,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      role == UserRole.consumer
                          ? Icons.person_outline_rounded
                          : Icons.storefront_outlined,
                      size: 18.r,
                      color: isSelected ? _primaryCoral : _textGrey,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        role.label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? _primaryCoral : _textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
