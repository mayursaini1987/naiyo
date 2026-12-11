import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/service_session/data/models/service_session.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Live synchronized timer card showing remaining chair time, progress, and barber info.
class LiveTimerCard extends StatelessWidget {
  const LiveTimerCard({
    super.key,
    required this.session,
    required this.formattedTime,
  });

  final ServiceSession session;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Live Timer · Synced with Barber',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${session.totalMinutes} min total',
                style: const TextStyle(
                  fontSize: AppFontSizes.caption,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            formattedTime,
            style: const TextStyle(
              fontSize: AppFontSizes.displayMedium,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: AppColorConstants.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${session.serviceName} · ${session.chairLabel}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppFontSizes.label,
              color: AppColorConstants.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: session.progress,
              minHeight: 5,
              backgroundColor: AppColorConstants.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColorConstants.verifiedGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColorConstants.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColorConstants.surface,
                  border: Border.all(color: AppColorConstants.border),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.barberName,
                      style: const TextStyle(
                        fontSize: AppFontSizes.body,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      session.studioName,
                      style: const TextStyle(
                        fontSize: AppFontSizes.caption,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Paid \$${session.paidAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: AppFontSizes.label,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.verifiedGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
