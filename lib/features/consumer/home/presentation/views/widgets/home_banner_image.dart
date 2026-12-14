import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Displays an editorial banner image from either a bundled asset path or
/// remote URL, with smooth crossfade transitions and a warm fallback state.
class HomeBannerImage extends StatelessWidget {
  const HomeBannerImage({
    super.key,
    required this.imagePath,
    this.height,
    this.borderRadius,
    this.fallbackIcon = Icons.content_cut_rounded,
    this.fallbackLabel,
    this.showBottomScrim = true,
  });

  final String? imagePath;
  final double? height;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final String? fallbackLabel;
  final bool showBottomScrim;

  @override
  Widget build(BuildContext context) {
    final normalized = imagePath?.trim() ?? '';
    final resolvedHeight = height ?? 140.h;
    final resolvedBorderRadius =
        borderRadius ?? BorderRadius.vertical(top: Radius.circular(26.r));

    return ClipRRect(
      borderRadius: resolvedBorderRadius,
      child: SizedBox(
        height: resolvedHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _buildImageContent(normalized, resolvedHeight),
            ),
            if (showBottomScrim)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColorConstants.textPrimary.withValues(alpha: 0.14),
                        AppColorConstants.transparent,
                        AppColorConstants.textPrimary.withValues(alpha: 0.24),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageContent(String path, double resolvedHeight) {
    if (path.isEmpty) {
      return _EditorialFallbackBanner(
        key: const ValueKey<String>('fallback_empty'),
        icon: fallbackIcon,
        label: fallbackLabel,
      );
    }

    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        path,
        key: ValueKey<String>(path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: resolvedHeight,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _EditorialLoadingPlaceholder(icon: fallbackIcon);
        },
        errorBuilder: (_, _, _) => _EditorialFallbackBanner(
          key: ValueKey<String>('fallback_net_$path'),
          icon: fallbackIcon,
          label: fallbackLabel,
        ),
      );
    }

    if (path.startsWith('data:image/')) {
      final commaIndex = path.indexOf(',');
      if (commaIndex > 0 && commaIndex + 1 < path.length) {
        try {
          final bytes = base64Decode(path.substring(commaIndex + 1));
          if (bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              key: ValueKey<String>(path.substring(0, commaIndex)),
              fit: BoxFit.cover,
              width: double.infinity,
              height: resolvedHeight,
            );
          }
        } catch (_) {
          // Fall through to editorial fallback below.
        }
      }
      return _EditorialFallbackBanner(
        key: const ValueKey<String>('fallback_data_uri'),
        icon: fallbackIcon,
        label: fallbackLabel,
      );
    }

    return Image.asset(
      path,
      key: ValueKey<String>(path),
      fit: BoxFit.cover,
      width: double.infinity,
      height: resolvedHeight,
      errorBuilder: (_, _, _) => _EditorialFallbackBanner(
        key: ValueKey<String>('fallback_asset_$path'),
        icon: fallbackIcon,
        label: fallbackLabel,
      ),
    );
  }
}

class _EditorialLoadingPlaceholder extends StatelessWidget {
  const _EditorialLoadingPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColorConstants.surface,
            AppColorConstants.border,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 28.r,
          color: AppColorConstants.textSecondary.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _EditorialFallbackBanner extends StatelessWidget {
  const _EditorialFallbackBanner({
    super.key,
    required this.icon,
    this.label,
  });

  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2B2D33),
            AppColorConstants.textPrimary,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 30.r,
              color: AppColorConstants.white.withValues(alpha: 0.9),
            ),
            if (label != null && label!.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
