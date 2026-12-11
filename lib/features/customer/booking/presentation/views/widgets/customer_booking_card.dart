import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/data/models/customer_booking_item.dart';

/// Booking card matching the Upcoming / Completed / Cancelled design with date header,
/// Remind me switch, studio thumbnail, Service ID, and dual pill action buttons.
class CustomerBookingCard extends StatelessWidget {
  const CustomerBookingCard({
    super.key,
    required this.booking,
    required this.onToggleRemindMe,
    required this.onCancel,
    required this.onViewReceipt,
    required this.onRebook,
  });

  final CustomerBookingItem booking;
  final ValueChanged<bool> onToggleRemindMe;
  final VoidCallback onCancel;
  final VoidCallback onViewReceipt;
  final VoidCallback onRebook;

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.status == CustomerBookingStatus.upcoming;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColorConstants.border.withValues(alpha: 0.7),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.dateTimeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.label,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              if (isUpcoming) ...[
                const SizedBox(width: 8),
                const Text(
                  'Remind me',
                  style: TextStyle(
                    fontSize: AppFontSizes.micro,
                    fontWeight: FontWeight.w500,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                _RemindMeSwitch(
                  value: booking.remindMe,
                  onChanged: onToggleRemindMe,
                ),
              ] else ...[
                const SizedBox(width: 8),
                _StatusBadge(status: booking.status),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColorConstants.border),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  booking.imageAsset,
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 82,
                    height: 82,
                    color: AppColorConstants.secondaryContainer,
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: AppColorConstants.primary,
                      size: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.studioName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppFontSizes.bodyLarge,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: AppColorConstants.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            booking.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: AppFontSizes.subtitle,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.document_scanner_outlined,
                          size: 15,
                          color: AppColorConstants.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Service ID : ',
                                  style: TextStyle(
                                    fontSize: AppFontSizes.subtitle,
                                    color: AppColorConstants.textSecondary,
                                  ),
                                ),
                                TextSpan(
                                  text: booking.serviceId,
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.subtitle,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.primary,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isUpcoming ? onCancel : onViewReceipt,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    backgroundColor: AppColorConstants.white,
                    side: const BorderSide(
                      color: AppColorConstants.primary,
                      width: 1.2,
                    ),
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(42),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: AppFontSizes.label,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(isUpcoming ? 'Cancel' : 'View E-Receipt'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: isUpcoming ? onViewReceipt : onRebook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(42),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: AppFontSizes.label,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(isUpcoming ? 'View E-Receipt' : 'Re-Book'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RemindMeSwitch extends StatelessWidget {
  const _RemindMeSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Remind me',
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 42,
          height: 24,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: value
                ? AppColorConstants.primary
                : const Color(0xFFD5D7DC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 19,
              height: 19,
              decoration: const BoxDecoration(
                color: AppColorConstants.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final CustomerBookingStatus status;

  @override
  Widget build(BuildContext context) {
    final isCompleted = status == CustomerBookingStatus.completed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColorConstants.verifiedBg
            : AppColorConstants.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isCompleted ? 'Completed' : 'Cancelled',
        style: TextStyle(
          fontSize: AppFontSizes.micro,
          fontWeight: FontWeight.w600,
          color: isCompleted
              ? AppColorConstants.verifiedGreen
              : AppColorConstants.primary,
        ),
      ),
    );
  }
}
