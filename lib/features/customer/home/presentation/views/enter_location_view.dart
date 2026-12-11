import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/customer/home/presentation/controllers/customer_home_controller.dart';

/// Location picker screen allowing customers to search or use their current location.
class EnterLocationView extends GetView<CustomerHomeController> {
  const EnterLocationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LocationHeaderBar(onBack: () => Get.back<void>()),
              const SizedBox(height: 22),
              Obx(
                () => _LocationSearchField(
                  controller: controller.locationSearchController,
                  hasText: controller.locationQuery.value.isNotEmpty,
                  onChanged: controller.onLocationSearchChanged,
                  onClear: controller.clearLocationSearch,
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => _CurrentLocationButton(
                  isLoading: controller.isDetectingLocation.value,
                  onTap: controller.useCurrentLocation,
                ),
              ),
              const Divider(height: 1, color: AppColorConstants.border),
              Obx(() {
                final error = controller.locationErrorMessage.value;
                if (error == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error,
                    style: const TextStyle(
                      fontSize: AppFontSizes.label,
                      color: AppColorConstants.error,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 18),
              const Text(
                'SEARCH RESULT',
                style: TextStyle(
                  fontSize: AppFontSizes.micro,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.9,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Obx(() {
                  final results = controller.locationResults;
                  if (results.isEmpty) {
                    return const Center(
                      child: Text(
                        'No matching locations found.',
                        style: TextStyle(
                          fontSize: AppFontSizes.body,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final item = results[index];
                      return _LocationResultTile(
                        suggestion: item,
                        onTap: () => controller.selectLocation(item),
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
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Enter Your Location',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.title,
              fontWeight: FontWeight.w600,
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 42),
      ],
    );
  }
}

class _LocationSearchField extends StatelessWidget {
  const _LocationSearchField({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColorConstants.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          fontSize: AppFontSizes.body,
          color: AppColorConstants.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search area, street name...',
          hintStyle: const TextStyle(
            fontSize: AppFontSizes.body,
            color: AppColorConstants.textSecondary,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 22,
            color: AppColorConstants.textPrimary,
          ),
          suffixIcon: hasText
              ? IconButton(
                  tooltip: 'Clear location search',
                  onPressed: onClear,
                  icon: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColorConstants.primary,
                        width: 1.4,
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 13,
                      color: AppColorConstants.primary,
                    ),
                  ),
                )
              : null,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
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
      borderRadius: BorderRadius.circular(10),
      onTap: isLoading ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColorConstants.primary,
                ),
              )
            else
              const Icon(
                Icons.near_me_rounded,
                size: 20,
                color: AppColorConstants.primary,
              ),
            const SizedBox(width: 12),
            const Text(
              'Use my current location',
              style: TextStyle(
                fontSize: AppFontSizes.bodyLarge,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.textPrimary,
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.near_me_rounded,
                  size: 18,
                  color: AppColorConstants.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    suggestion.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppFontSizes.bodyLarge,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              suggestion.address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppFontSizes.body,
                color: AppColorConstants.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
