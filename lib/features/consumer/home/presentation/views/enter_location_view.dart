import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';

/// Location picker screen allowing customers to search or use their current location.
class EnterLocationView extends GetView<CustomerHomeController> {
  const EnterLocationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LocationHeaderBar(onBack: () => Get.back<void>()),
              SizedBox(height: 22.h),
              Obx(
                () => _LocationSearchField(
                  controller: controller.locationSearchController,
                  hasText: controller.locationQuery.value.isNotEmpty,
                  onChanged: controller.onLocationSearchChanged,
                  onSubmitted: controller.submitTypedLocation,
                  onClear: controller.clearLocationSearch,
                ),
              ),
              SizedBox(height: 10.h),
              Obx(
                () => _CurrentLocationButton(
                  isLoading: controller.isDetectingLocation.value,
                  onTap: controller.useCurrentLocation,
                ),
              ),
              const Divider(height: 1, color: AppColorConstants.border),
              Obx(() {
                final isBusy = controller.isSearchingLocations.value ||
                    controller.isResolvingLocation.value;
                if (!isBusy) return const SizedBox.shrink();
                return const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColorConstants.primary,
                  backgroundColor: AppColorConstants.border,
                );
              }),
              Obx(() {
                final error = controller.locationErrorMessage.value;
                if (error == null) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: Text(
                    error,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.error,
                    ),
                  ),
                );
              }),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'SEARCH RESULT',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.9,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ),
                  Obx(() {
                    final hasGoogleResults = controller.locationResults.any(
                      (item) => item.isGooglePlace,
                    );
                    if (!hasGoogleResults) return const SizedBox.shrink();
                    return Text(
                      'Powered by Google',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    );
                  }),
                ],
              ),
              SizedBox(height: 8.h),
              Expanded(
                child: Obx(() {
                  final results = controller.locationResults;
                  final query = controller.locationQuery.value.trim();
                  final isBusy = controller.isResolvingLocation.value;
                  if (results.isEmpty) {
                    if (controller.isSearchingLocations.value) {
                      return Center(
                        child: Text(
                          'Searching locations...',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      );
                    }
                    if (query.isNotEmpty) {
                      return ListView(
                        children: [
                          _LocationResultTile(
                            suggestion: LocationSuggestion(
                              id: 'typed_query',
                              title: 'Search studios near "$query"',
                              address: 'Resolve coordinates for this location',
                              displayLabel: query,
                            ),
                            onTap: isBusy
                                ? null
                                : () => controller.submitTypedLocation(query),
                          ),
                        ],
                      );
                    }
                    return Center(
                      child: Text(
                        'No matching locations found.',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => SizedBox(height: 4.h),
                    itemBuilder: (context, index) {
                      final item = results[index];
                      return _LocationResultTile(
                        suggestion: item,
                        onTap: isBusy
                            ? null
                            : () => controller.selectLocation(item),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationHeaderBar extends StatelessWidget {
  const _LocationHeaderBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          label: 'Back',
          button: true,
          child: Material(
            color: AppColorConstants.white,
            shape: const CircleBorder(
              side: BorderSide(color: AppColorConstants.border),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox(
                width: 42.r,
                height: 42.r,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20.r,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Enter Your Location',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w600,
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
        SizedBox(width: 42.w),
      ],
    );
  }
}

class _LocationSearchField extends StatelessWidget {
  const _LocationSearchField({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: AppColorConstants.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search area, street name...',
          hintStyle: TextStyle(
            fontSize: AppFontSizes.body.sp,
            color: AppColorConstants.textSecondary,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 22.r,
            color: AppColorConstants.textPrimary,
          ),
          suffixIcon: hasText
              ? IconButton(
                  tooltip: 'Clear location search',
                  onPressed: onClear,
                  icon: Container(
                    width: 22.r,
                    height: 22.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColorConstants.primary,
                        width: 1.4.r,
                      ),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 13.r,
                      color: AppColorConstants.primary,
                    ),
                  ),
                )
              : null,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        ),
      ),
    );
  }
}

class _CurrentLocationButton extends StatelessWidget {
  const _CurrentLocationButton({
    required this.isLoading,
    required this.onTap,
  });

  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: isLoading ? null : onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 4.w),
        child: Row(
          children: [
            if (isLoading)
              SizedBox(
                width: 20.r,
                height: 20.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColorConstants.primary,
                ),
              )
            else
              Icon(
                Icons.near_me_rounded,
                size: 20.r,
                color: AppColorConstants.primary,
              ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Use my current location',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationResultTile extends StatelessWidget {
  const _LocationResultTile({
    required this.suggestion,
    required this.onTap,
  });

  final LocationSuggestion suggestion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  suggestion.isGooglePlace
                      ? Icons.location_on_outlined
                      : Icons.near_me_rounded,
                  size: 18.r,
                  color: AppColorConstants.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    suggestion.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                ),
                if (suggestion.distanceMeters != null) ...[
                  SizedBox(width: 8.w),
                  Text(
                    _formatDistanceMeters(suggestion.distanceMeters!),
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              suggestion.address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDistanceMeters(int meters) {
    if (meters < 1000) return '$meters m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
