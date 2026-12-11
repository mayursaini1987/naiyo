import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card displaying completed or cancelled bookings with time, barber, price, and edit option.
class HistoryBookingCard extends StatelessWidget {
  const HistoryBookingCard({
    super.key,
    required this.booking,
    this.onEdit,
  });

  final OwnerBooking booking;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.timeLabel,
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.customerName,
                      style: const TextStyle(
                        fontSize: AppFontSizes.titleSmall,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${booking.serviceName} · ${booking.barberName}',
                      style: const TextStyle(
                        fontSize: AppFontSizes.label,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '\$${booking.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: AppFontSizes.titleSmall,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColorConstants.border),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.cancelReason ?? '${booking.bookingCode} · Completed',
                  style: TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.w600,
                    color: booking.cancelReason != null
                        ? AppColorConstants.error
                        : AppColorConstants.verifiedGreen,
                  ),
                ),
              ),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
