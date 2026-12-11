import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top bar displaying the current location selector, Refer & Earn, and Membership icons.
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.location,
    required this.onLocationTap,
    required this.onReferTap,
    required this.onMembershipTap,
  });

  final String location;
  final VoidCallback onLocationTap;
  final VoidCallback onReferTap;
  final VoidCallback onMembershipTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onLocationTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColorConstants.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Location',
                          style: TextStyle(
                            fontSize: AppFontSizes.micro,
                            color: AppColorConstants.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                location,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: AppFontSizes.bodyLarge,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColorConstants.textPrimary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _CircleActionButton(
          icon: Icons.card_giftcard_outlined,
          tooltip: 'Refer & Earn',
          onTap: onReferTap,
        ),
        const SizedBox(width: 10),
        _CircleActionButton(
          icon: Icons.workspace_premium_outlined,
          tooltip: 'Membership',
          onTap: onMembershipTap,
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      shape: const CircleBorder(
        side: BorderSide(color: AppColorConstants.border),
      ),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 20, color: AppColorConstants.textPrimary),
          ),
        ),
      ),
    );
  }
}
