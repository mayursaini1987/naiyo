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
  });

  final List<SalonServiceItem> services;
  final Set<String> selectedServiceIds;
  final ValueChanged<SalonServiceItem> onToggleService;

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

  @override
  void didUpdateWidget(covariant GroupedServicesAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    final grouped = GroupedServicesAccordion.groupBySubCategory(widget.services);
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
    final grouped = GroupedServicesAccordion.groupBySubCategory(widget.services);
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

  static const Color _cardSurface = Color(0xFFF8F9FB);
  static const Color _cardBorder = Color(0xFFE8ECF4);
  static const Color _selectedTint = Color(0xFFF0F4FF);
  static const Color _selectedBlue = Color(0xFF244BCE);

  String? _resolveDescription(SalonServiceItem service, String categoryKey) {
    final tagline = service.shortTagline.trim();
    if (tagline.isNotEmpty &&
        tagline.toLowerCase() != categoryKey.toLowerCase() &&
        tagline.toLowerCase() != 'studio service') {
      return tagline;
    }
    final fullDesc = service.fullDescription.trim();
    if (fullDesc.isNotEmpty &&
        fullDesc.toLowerCase() != categoryKey.toLowerCase() &&
        fullDesc.toLowerCase() != 'precision grooming service by verified stylists.') {
      return fullDesc;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = GroupedServicesAccordion.groupBySubCategory(widget.services);
    final entries = grouped.entries.toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          _buildSubCategoryAccordion(
            subCategory: entries[i].key,
            items: entries[i].value,
          ),
          if (i < entries.length - 1) SizedBox(height: 10.h),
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
    final countLabel = items.length == 1 ? '1 service' : '${items.length} services';
    final collapsedSelectionLabel = selectedInGroup
        .map((item) => item.name)
        .join(', ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColorConstants.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: hasSelection
              ? AppColorConstants.primary.withValues(alpha: 0.45)
              : AppColorConstants.border,
          width: hasSelection ? 1.2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: hasSelection
                ? AppColorConstants.secondaryContainer.withValues(alpha: 0.35)
                : AppColorConstants.sandBackground.withValues(alpha: 0.65),
            child: InkWell(
              onTap: () => _toggleGroup(subCategory),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      width: 34.r,
                      height: 34.r,
                      decoration: BoxDecoration(
                        color: hasSelection
                            ? AppColorConstants.primary
                            : AppColorConstants.secondaryContainer,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.content_cut_rounded,
                        size: 16.r,
                        color: hasSelection
                            ? AppColorConstants.white
                            : AppColorConstants.primary,
                      ),
                    ),
                    SizedBox(width: 10.w),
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
                            fontSize: 10.sp,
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
            firstChild: Padding(
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    _ServiceGroupCard(
                      service: items[i],
                      category: subCategory,
                      description: _resolveDescription(items[i], subCategory),
                      isSelected: widget.selectedServiceIds.contains(items[i].id),
                      onTap: () => widget.onToggleService(items[i]),
                    ),
                    if (i < items.length - 1) SizedBox(height: 12.h),
                  ],
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ServiceGroupCard extends StatelessWidget {
  const _ServiceGroupCard({
    required this.service,
    required this.category,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final SalonServiceItem service;
  final String category;
  final String? description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? _GroupedServicesAccordionState._selectedTint
        : _GroupedServicesAccordionState._cardSurface;
    final borderColor = isSelected
        ? _GroupedServicesAccordionState._selectedBlue
        : _GroupedServicesAccordionState._cardBorder;
    final priceLabel = service.price % 1 == 0
        ? '₹${service.price.toStringAsFixed(0)}'
        : '₹${service.price.toStringAsFixed(2)}';

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: borderColor,
              width: 1.r,
            ),
          ),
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.r,
                          color: AppColorConstants.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            '$category · ${service.durationMinutes} min',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (description != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    priceLabel,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _GroupedServicesAccordionState._selectedBlue
                          : AppColorConstants.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: _GroupedServicesAccordionState._selectedBlue,
                        width: 1.r,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected) ...[
                          Icon(
                            Icons.check_rounded,
                            size: 13.r,
                            color: AppColorConstants.white,
                          ),
                          SizedBox(width: 3.w),
                        ],
                        Text(
                          isSelected ? 'Added' : '+ Add',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColorConstants.white
                                : _GroupedServicesAccordionState._selectedBlue,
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
      ),
    );
  }
}
