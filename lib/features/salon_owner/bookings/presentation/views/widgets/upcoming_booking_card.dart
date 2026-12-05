import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';

/// Card for an upcoming arrival with Prepaid status and Scan Chair QR CTA.
class UpcomingBookingCard extends StatelessWidget {
  const UpcomingBookingCard({
    super.key,
    required this.booking,
    required this.isPrimaryCta,
    required this.onScanChairQr,
  });

  final OwnerBooking booking;
  final bool isPrimaryCta;
  final VoidCallback onScanChairQr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
                        fontSize: 12.5,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.customerName,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${booking.serviceName} · ${booking.barberName}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '\$${booking.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.dividerWarm),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.isPrepaid ? 'Prepaid · Confirmed' : 'Pay at Studio',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.verifiedGreen,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onScanChairQr,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                label: const Text('Scan Chair QR'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isPrimaryCta ? AppColors.espresso : AppColors.creamBadge,
                  foregroundColor:
                      isPrimaryCta ? Colors.white : AppColors.espresso,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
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
