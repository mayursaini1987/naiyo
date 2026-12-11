import 'package:flutter/material.dart';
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
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: StudioCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = StudioCategory.values[index];
          final isSelected = category == selectedCategory;

          return InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => onSelect(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected ? AppColorConstants.primary : AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? AppColorConstants.primary : AppColorConstants.border,
                ),
              ),
              child: Text(
                category.label,
                style: TextStyle(
                  fontSize: AppFontSizes.subtitle,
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
