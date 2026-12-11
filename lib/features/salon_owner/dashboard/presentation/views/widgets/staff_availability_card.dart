import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/staff_member_status.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Displays staff avatar circles with floor status indicators and an Add button.
class StaffAvailabilityCard extends StatelessWidget {
  const StaffAvailabilityCard({
    super.key,
    required this.staff,
    required this.onToggleStaff,
    required this.onAddStaff,
  });

  final List<StaffMemberStatus> staff;
  final ValueChanged<String> onToggleStaff;
  final VoidCallback onAddStaff;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ...staff.map(
            (member) => Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onToggleStaff(member.id),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 54,
                      height: 54,
                      child: Stack(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColorConstants.border,
                                width: 1.2,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: Container(
                              width: 11,
                              height: 11,
                              decoration: BoxDecoration(
                                color: member.isOnFloor
                                    ? AppColorConstants.verifiedGreen
                                    : AppColorConstants.textSecondary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColorConstants.white,
                                  width: 1.8,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onAddStaff,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: CustomPaint(
                      painter: _DashedCirclePainter(),
                      child: Container(
                        margin: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(
                          color: AppColorConstants.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 22,
                          color: AppColorConstants.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: AppFontSizes.subtitle,
                      fontWeight: FontWeight.w500,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1;
    final paint = Paint()
      ..color = AppColorConstants.primary.withValues(alpha: 0.45)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const dashCount = 20;
    const sweep = (2 * math.pi) / dashCount;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
