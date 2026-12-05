import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';

/// NAIYO circular emblem ("N" with green scissor mark) paired with editorial wordmark.
class NaiyoBrandMark extends StatelessWidget {
  const NaiyoBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.espresso,
            shape: BoxShape.circle,
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'N',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Positioned(
                top: 7,
                right: 7,
                child: Icon(
                  Icons.content_cut_rounded,
                  size: 10,
                  color: AppColors.verifiedGreen,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'NAIYO',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontFamilyFallback: ['Times New Roman', 'serif'],
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
            color: AppColors.espresso,
          ),
        ),
      ],
    );
  }
}
