import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';

/// Segmented pill tab selector for Upcoming, Requests, History, and Cancelled bookings.
///
/// Uses a tinted track, an animated selection pill, and text-weighted segment
/// widths so labels keep comfortable breathing room instead of being squashed.
class BookingsSegmentedTabs extends StatelessWidget {
  const BookingsSegmentedTabs({
    super.key,
    required this.selectedTab,
    required this.upcomingCount,
    required this.onSelect,
    this.requestsCount = 0,
  });

  final MerchantBookingsTab selectedTab;
  final int upcomingCount;
  final int requestsCount;
  final ValueChanged<MerchantBookingsTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final tabs = MerchantBookingsTab.values;
    final entries = tabs.map((tab) {
      final baseLabel = switch (tab) {
        MerchantBookingsTab.upcoming => 'Upcoming',
        MerchantBookingsTab.requests => 'Requests',
        MerchantBookingsTab.history => 'History',
        MerchantBookingsTab.cancelled => 'Cancelled',
      };
      final count = switch (tab) {
        MerchantBookingsTab.upcoming => upcomingCount,
        MerchantBookingsTab.requests => requestsCount,
        MerchantBookingsTab.history || MerchantBookingsTab.cancelled => 0,
      };
      // Hide zero counts to keep the tabs uncluttered.
      final label = count > 0
          ? '$baseLabel (${count > 99 ? '99+' : count})'
          : baseLabel;
      return _TabEntry(
        tab: tab,
        baseLabel: baseLabel,
        count: count,
        flex: _measureLabelFlex(context, label),
      );
    }).toList();

    final totalFlex = entries.fold<int>(0, (sum, entry) => sum + entry.flex);
    final selectedIndex = tabs.indexOf(selectedTab);

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColorConstants.sandBackground,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.espresso.withValues(alpha: 0.05),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final widths = entries
              .map((entry) => availableWidth * entry.flex / totalFlex)
              .toList();
          var indicatorLeft = 0.0;
          for (var i = 0; i < selectedIndex; i++) {
            indicatorLeft += widths[i];
          }

          return SizedBox(
            height: 42.h,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  left: indicatorLeft,
                  top: 0,
                  bottom: 0,
                  width: widths[selectedIndex],
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColorConstants.primary,
                      borderRadius: BorderRadius.circular(22.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColorConstants.primary.withValues(
                            alpha: 0.28,
                          ),
                          blurRadius: 10.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: entries.map((entry) {
                    final isSelected = entry.tab == selectedTab;
                    return Expanded(
                      flex: entry.flex,
                      child: Semantics(
                        button: true,
                        selected: isSelected,
                        child: Material(
                          color: AppColorConstants.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22.r),
                            onTap: () => onSelect(entry.tab),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 2.w),
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: _TabLabel(
                                    entry: entry,
                                    isSelected: isSelected,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Measures the rendered label so each segment gets room proportional to its
  /// actual text width, avoiding squashed labels when counts are shown.
  int _measureLabelFlex(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return painter.width.ceil() + 10;
  }
}

class _TabEntry {
  const _TabEntry({
    required this.tab,
    required this.baseLabel,
    required this.count,
    required this.flex,
  });

  final MerchantBookingsTab tab;
  final String baseLabel;
  final int count;
  final int flex;
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.entry, required this.isSelected});

  final _TabEntry entry;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final countLabel = entry.count > 99 ? '99+' : '${entry.count}';
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: entry.baseLabel),
          if (entry.count > 0)
            TextSpan(
              text: ' ($countLabel)',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? AppColorConstants.white
                    : AppColorConstants.primary,
              ),
            ),
        ],
      ),
      maxLines: 1,
      softWrap: false,
      style: TextStyle(
        fontSize: AppFontSizes.caption.sp,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        color: isSelected
            ? AppColorConstants.white
            : AppColorConstants.textSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
