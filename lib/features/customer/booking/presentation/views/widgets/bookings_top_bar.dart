import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top navigation bar for the Bookings screen with circular back/search buttons and expandable search input.
class BookingsTopBar extends StatelessWidget {
  const BookingsTopBar({
    super.key,
    required this.onBack,
    required this.isSearching,
    required this.onToggleSearch,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final VoidCallback onBack;
  final bool isSearching;
  final VoidCallback onToggleSearch;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: Row(
            children: [
              _CircleIconButton(
                icon: Icons.arrow_back_rounded,
                semanticLabel: 'Back',
                onTap: onBack,
              ),
              const Expanded(
                child: Text(
                  'Bookings',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              _CircleIconButton(
                icon: isSearching ? Icons.close_rounded : Icons.search_rounded,
                semanticLabel: isSearching ? 'Close search' : 'Search bookings',
                onTap: onToggleSearch,
              ),
            ],
          ),
        ),
        if (isSearching)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search salon, address or Service ID',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColorConstants.textSecondary,
                ),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: onClearSearch,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: Material(
        color: AppColorConstants.white,
        shape: const CircleBorder(
          side: BorderSide(color: AppColorConstants.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
