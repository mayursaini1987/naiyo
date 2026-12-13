import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Zomato-style search bar with live suggestions and a circular filter trigger.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.suggestions,
    required this.hasActiveFilters,
    required this.onChanged,
    required this.onClear,
    required this.onSuggestionTap,
    required this.onFilterTap,
  });

  final TextEditingController controller;
  final List<String> suggestions;
  final bool hasActiveFilters;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final ValueChanged<String> onSuggestionTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: AppColorConstants.border),
                ),
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search salons, fades, beard...',
                    hintStyle: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColorConstants.primary,
                      size: 21.r,
                    ),
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                            onPressed: onClear,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18.r,
                              color: AppColorConstants.textSecondary,
                            ),
                          )
                        : null,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 13.h),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Material(
              color: AppColorConstants.cardSurface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColorConstants.border),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onFilterTap,
                child: SizedBox(
                  width: 48.r,
                  height: 48.r,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 20.r,
                        color: AppColorConstants.textPrimary,
                      ),
                      if (hasActiveFilters)
                        Positioned(
                          top: 11.r,
                          right: 11.r,
                          child: Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: AppColorConstants.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (suggestions.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Material(
            color: AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(18.r),
            elevation: 3,
            shadowColor: AppColorConstants.shadowMedium,
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                color: AppColorConstants.border,
              ),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.search_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                  title: Text(
                    item,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () => onSuggestionTap(item),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
