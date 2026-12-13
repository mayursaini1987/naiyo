import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Horizontal scrollable grooming category chips.
class CategoryChipsRow extends StatelessWidget {
  const CategoryChipsRow({
    super.key,
    required this.selectedCategory,
    required this.onSelect,
  });

  final StudioCategory selectedCategory;
  final ValueChanged<StudioCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: StudioCategory.values.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final category = StudioCategory.values[index];
          final isSelected = category == selectedCategory;

          return InkWell(
            borderRadius: BorderRadius.circular(22.r),
            onTap: () => onSelect(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected ? AppColorConstants.primary : AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(
                  color: isSelected ? AppColorConstants.primary : AppColorConstants.border,
                ),
              ),
              child: Text(
                category.label,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColorConstants.white : AppColorConstants.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
