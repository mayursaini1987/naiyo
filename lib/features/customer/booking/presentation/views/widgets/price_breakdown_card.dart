import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Transparent upfront price summary card displayed before checkout.
class PriceBreakdownCard extends StatelessWidget {
  const PriceBreakdownCard({
    super.key,
    required this.serviceName,
    required this.price,
    this.discountAmount = 0.0,
    this.totalAmount,
  });

  final String serviceName;
  final double price;
  final double discountAmount;
  final double? totalAmount;

  @override
  Widget build(BuildContext context) {
    final formattedPrice = '\$${price.toStringAsFixed(2)}';
    final resolvedTotal = totalAmount ?? (price - discountAmount).clamp(0.0, price);
    final formattedTotal = '\$${resolvedTotal.toStringAsFixed(2)}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  serviceName,
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              Text(
                formattedPrice,
                style: const TextStyle(
                  fontSize: AppFontSizes.body,
                  fontWeight: FontWeight.w500,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Hygiene & Tool Kit',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              Text(
                'Included',
                style: TextStyle(
                  fontSize: AppFontSizes.label,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.verifiedGreen,
                ),
              ),
            ],
          ),
          if (discountAmount > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Promo & Coins Savings',
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AppColorConstants.verifiedGreen,
                    ),
                  ),
                ),
                Text(
                  '-\$${discountAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: AppFontSizes.label,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColorConstants.border),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Upfront',
                  style: TextStyle(
                    fontSize: AppFontSizes.button,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              Text(
                formattedTotal,
                style: const TextStyle(
                  fontSize: AppFontSizes.title,
                  fontWeight: FontWeight.w800,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
