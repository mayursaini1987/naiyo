import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card with ON/OFF toggle controlling whether the studio is accepting bookings.
class StudioAvailabilityCard extends StatelessWidget {
  const StudioAvailabilityCard({
    super.key,
    required this.isAcceptingBookings,
    required this.activeChairsCount,
    required this.nextSlot,
    required this.onToggle,
  });

  final bool isAcceptingBookings;
  final int activeChairsCount;
  final String nextSlot;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAcceptingBookings ? 'Studio Online' : 'Studio Offline',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w600,
                    color: isAcceptingBookings
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isAcceptingBookings
                      ? 'Accepting Bookings'
                      : 'Bookings Paused',
                  style: const TextStyle(
                    fontSize: AppFontSizes.heading,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isAcceptingBookings
                      ? '$activeChairsCount chairs active · Next slot $nextSlot'
                      : 'Toggle on to receive new bookings',
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            toggled: isAcceptingBookings,
            button: true,
            label: 'Toggle studio availability',
            child: GestureDetector(
              key: const Key('studio_availability_toggle'),
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56,
                height: 32,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isAcceptingBookings
                      ? AppColorConstants.verifiedGreen
                      : AppColorConstants.border,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: isAcceptingBookings
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
