import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card for an upcoming arrival with Prepaid status and Scan Chair QR CTA.
class UpcomingBookingCard extends StatelessWidget {
  const UpcomingBookingCard({
    super.key,
    required this.booking,
    required this.isPrimaryCta,
    required this.onScanChairQr,
    this.onCancel,
  });

  final OwnerBooking booking;
  final bool isPrimaryCta;
  final VoidCallback onScanChairQr;
  final VoidCallback? onCancel;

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
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColorConstants.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.isPrepaid ? 'Prepaid · Confirmed' : 'Pay at Studio',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
              ),
              if (onCancel != null) ...[
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColorConstants.textSecondary,
                    minimumSize: const Size(0, 34),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 4),
              ],
              ElevatedButton.icon(
                onPressed: onScanChairQr,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                label: const Text('Scan Chair QR'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPrimaryCta
                      ? AppColorConstants.primary
                      : AppColorConstants.secondaryContainer,
                  foregroundColor: isPrimaryCta
                      ? AppColorConstants.white
                      : AppColorConstants.primary,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
