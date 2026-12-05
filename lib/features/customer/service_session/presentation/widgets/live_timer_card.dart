import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/service_session.dart';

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
        color: AppColors.surface,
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
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.verifiedGreen,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${session.totalMinutes} min total',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            formattedTime,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: AppColors.espresso,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${session.serviceName} · ${session.chairLabel}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.mutedBrown,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: session.progress,
              minHeight: 5,
              backgroundColor: AppColors.dividerWarm,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.verifiedGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.dividerWarm),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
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
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      session.studioName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Paid \$${session.paidAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.verifiedGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
