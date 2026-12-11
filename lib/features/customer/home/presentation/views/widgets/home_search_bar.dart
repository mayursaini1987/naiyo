import 'package:flutter/material.dart';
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
                height: 48,
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColorConstants.border),
                ),
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AppColorConstants.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search salons, fades, beard...',
                    hintStyle: const TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AppColorConstants.textSecondary,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColorConstants.primary,
                      size: 21,
                    ),
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                            onPressed: onClear,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColorConstants.textSecondary,
                            ),
                          )
                        : null,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: AppColorConstants.cardSurface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColorConstants.border),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onFilterTap,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: AppColorConstants.textPrimary,
                      ),
                      if (hasActiveFilters)
                        Positioned(
                          top: 11,
                          right: 11,
                          child: Container(
                            width: 8,
                            height: 8,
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
          const SizedBox(height: 8),
          Material(
            color: AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(18),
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
                  leading: const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: AppColorConstants.textSecondary,
                  ),
                  title: Text(
                    item,
                    style: const TextStyle(
                      fontSize: AppFontSizes.body,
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
