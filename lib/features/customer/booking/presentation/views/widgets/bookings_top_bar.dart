import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 10.h),
          child: Row(
            children: [
              _CircleIconButton(
                icon: Icons.arrow_back_rounded,
                semanticLabel: 'Back',
                onTap: onBack,
              ),
              Expanded(
                child: Text(
                  'Bookings',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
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
            padding: EdgeInsets.fromLTRB(18.w, 2.h, 18.w, 12.h),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search salon, address or Service ID',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.r,
                  color: AppColorConstants.textSecondary,
                ),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: onClearSearch,
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18.r,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 10.h,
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
            width: 40.r,
            height: 40.r,
            child: Icon(
              icon,
              size: 20.r,
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
