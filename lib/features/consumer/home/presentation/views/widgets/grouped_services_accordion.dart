import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';

/// Displays salon services grouped by sub-category inside expandable accordions.
///
/// Customers can select any number of services, including multiple services
/// from the same sub-category.
class GroupedServicesAccordion extends StatefulWidget {
  const GroupedServicesAccordion({
    super.key,
    required this.services,
    required this.selectedServiceIds,
    required this.onToggleService,
    this.singleGroupTitle,
  });

  final List<SalonServiceItem> services;
  final Set<String> selectedServiceIds;
  final ValueChanged<SalonServiceItem> onToggleService;

  /// When non-null, all [services] are rendered inside a single expandable
  /// accordion with this title instead of being segregated by sub-category.
  final String? singleGroupTitle;

  /// Returns the normalized sub-category key used for grouping.
  ///
  /// Falls back to [SalonServiceItem.category] (then `'Other Services'`) when
  /// a service does not provide an explicit sub-category.
  static String subCategoryKeyOf(SalonServiceItem service) {
    final sub = service.subCategory.trim();
    if (sub.isNotEmpty) return sub;
    final cat = service.category.trim();
    return cat.isNotEmpty ? cat : 'Other Services';
  }

  /// Groups [services] by sub-category while preserving insertion order.
  static Map<String, List<SalonServiceItem>> groupBySubCategory(
    List<SalonServiceItem> services,
  ) {
    final grouped = <String, List<SalonServiceItem>>{};
    for (final service in services) {
      final key = subCategoryKeyOf(service);
      grouped.putIfAbsent(key, () => <SalonServiceItem>[]).add(service);
    }
    return grouped;
  }

  @override
  State<GroupedServicesAccordion> createState() =>
      _GroupedServicesAccordionState();
}

class _GroupedServicesAccordionState extends State<GroupedServicesAccordion> {
  final Set<String> _expandedGroups = <String>{};

  @override
  void initState() {
    super.initState();
    _ensureInitialExpansion();
  }

  Map<String, List<SalonServiceItem>> _buildGroupedEntries() {
    final singleTitle = widget.singleGroupTitle;
    if (singleTitle != null) {
      if (widget.services.isEmpty) {
        return const <String, List<SalonServiceItem>>{};
      }
      return <String, List<SalonServiceItem>>{singleTitle: widget.services};
    }
    return GroupedServicesAccordion.groupBySubCategory(widget.services);
  }

  @override
  void didUpdateWidget(covariant GroupedServicesAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    final grouped = _buildGroupedEntries();
    if (grouped.isEmpty) {
      _expandedGroups.clear();
      return;
    }
    final hasAnyVisible = _expandedGroups.any(grouped.containsKey);
    if (!hasAnyVisible) {
      _expandedGroups
        ..clear()
        ..add(grouped.keys.first);
    }
  }

  void _ensureInitialExpansion() {
    final grouped = _buildGroupedEntries();
    if (grouped.isNotEmpty && _expandedGroups.isEmpty) {
      _expandedGroups.add(grouped.keys.first);
    }
  }

  void _toggleGroup(String groupKey) {
    setState(() {
      if (!_expandedGroups.add(groupKey)) {
        _expandedGroups.remove(groupKey);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _buildGroupedEntries();
    final entries = grouped.entries.toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          _buildSubCategoryAccordion(
            subCategory: entries[i].key,
            items: entries[i].value,
          ),
          if (i < entries.length - 1) SizedBox(height: 12.h),
        ],
      ],
    );
  }

  Widget _buildSubCategoryAccordion({
    required String subCategory,
    required List<SalonServiceItem> items,
  }) {
    final isExpanded = _expandedGroups.contains(subCategory);
    final selectedInGroup = items
        .where((item) => widget.selectedServiceIds.contains(item.id))
        .toList(growable: false);
    final selectedCount = selectedInGroup.length;
    final hasSelection = selectedCount > 0;
    final countLabel = items.length == 1
        ? '1 service'
        : '${items.length} services';
    final collapsedSelectionLabel = selectedInGroup
        .map((item) => item.name)
        .join(', ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: hasSelection
              ? AppColorConstants.primary.withValues(alpha: 0.45)
              : AppColorConstants.border,
          width: hasSelection ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: AppColorConstants.creamBadge,
            child: InkWell(
              onTap: () => _toggleGroup(subCategory),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      width: 38.r,
                      height: 38.r,
                      decoration: BoxDecoration(
                        color: hasSelection
                            ? AppColorConstants.primary
                            : AppColorConstants.secondaryContainer,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.content_cut_rounded,
                        size: 18.r,
                        color: hasSelection
                            ? AppColorConstants.white
                            : AppColorConstants.espresso,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subCategory,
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
                            !isExpanded && hasSelection
                                ? '$countLabel · $collapsedSelectionLabel'
                                : countLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: !isExpanded && hasSelection
                                  ? AppColorConstants.primary
                                  : AppColorConstants.textSecondary,
                              fontWeight: !isExpanded && hasSelection
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasSelection) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.primary,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          '$selectedCount selected',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColorConstants.white,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(width: 6.w),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 22.r,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _ServiceGroupRow(
                    service: items[i],
                    category: GroupedServicesAccordion.subCategoryKeyOf(
                      items[i],
                    ),
                    isSelected: widget.selectedServiceIds.contains(items[i].id),
                    onTap: () => widget.onToggleService(items[i]),
                  ),
                  if (i < items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 14.w,
                      endIndent: 14.w,
                      color: AppColorConstants.dividerWarm,
                    ),
                ],
              ],
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ServiceGroupRow extends StatelessWidget {
  const _ServiceGroupRow({
    required this.service,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final SalonServiceItem service;
  final String category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final priceLabel = service.price % 1 == 0
        ? '₹${service.price.toStringAsFixed(0)}'
        : '₹${service.price.toStringAsFixed(2)}';
    final bgColor = isSelected
        ? AppColorConstants.secondaryContainer.withValues(alpha: 0.35)
        : AppColorConstants.cardSurface;

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '$priceLabel • ${service.durationMinutes} min • $category',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColorConstants.primary
                      : AppColorConstants.white,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: AppColorConstants.primary,
                    width: 1.r,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      Icon(
                        Icons.check_rounded,
                        size: 14.r,
                        color: AppColorConstants.white,
                      ),
                      SizedBox(width: 4.w),
                    ],
                    Text(
                      isSelected ? 'Added' : '+ Add',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColorConstants.white
                            : AppColorConstants.primary,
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
