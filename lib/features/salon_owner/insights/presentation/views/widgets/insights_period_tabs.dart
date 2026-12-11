import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/insights_period.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Segmented period switcher for Daily, Weekly, and Monthly studio stats.
class InsightsPeriodTabs extends StatelessWidget {
  const InsightsPeriodTabs({
    super.key,
    required this.selectedPeriod,
    required this.onSelect,
  });

  final InsightsPeriod selectedPeriod;
  final ValueChanged<InsightsPeriod> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Row(
        children: InsightsPeriod.values.map((period) {
          final isSelected = period == selectedPeriod;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => onSelect(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: isSelected ? AppColorConstants.primary : AppColorConstants.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  period.label,
                  style: TextStyle(
                    fontSize: AppFontSizes.label,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColorConstants.white : AppColorConstants.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
