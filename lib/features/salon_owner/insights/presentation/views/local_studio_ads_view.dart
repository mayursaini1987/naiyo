import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Local Studio Ads campaign builder and live reach estimator.
class LocalStudioAdsView extends StatefulWidget {
  const LocalStudioAdsView({super.key});

  @override
  State<LocalStudioAdsView> createState() => _LocalStudioAdsViewState();
}

class _LocalStudioAdsViewState extends State<LocalStudioAdsView> {
  final _headlineCtrl = TextEditingController(
    text: '15% Off First Visit · Precision Fade & Beard',
  );
  int _dailyBudget = 25;
  int _radiusMiles = 3;
  bool _campaignLive = false;

  @override
  void dispose() {
    _headlineCtrl.dispose();
    super.dispose();
  }

  int get _estimatedReach => _dailyBudget * _radiusMiles * 18;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Local Studio Ads'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _campaignLive
                              ? AppColorConstants.verifiedBg
                              : AppColorConstants.secondaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _campaignLive ? 'Campaign Live' : 'Draft Campaign',
                          style: TextStyle(
                            fontSize: AppFontSizes.micro,
                            fontWeight: FontWeight.w700,
                            color: _campaignLive
                                ? AppColorConstants.verifiedGreen
                                : AppColorConstants.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '~$_estimatedReach local views/wk',
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: AppFontSizes.caption,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ad Headline',
                    style: TextStyle(
                      fontSize: AppFontSizes.label,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _headlineCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Enter offer or studio highlight',
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Daily Budget',
                    style: TextStyle(
                      fontSize: AppFontSizes.label,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: [10, 25, 50].map((budget) {
                      final selected = _dailyBudget == budget;
                      return ChoiceChip(
                        label: Text('\$$budget/day'),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _dailyBudget = budget),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Target Radius around SoHo',
                    style: TextStyle(
                      fontSize: AppFontSizes.label,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: [1, 3, 5].map((miles) {
                      final selected = _radiusMiles == miles;
                      return ChoiceChip(
                        label: Text('$miles mi'),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _radiusMiles = miles),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColorConstants.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ad Preview',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Maison Noir Grooming · Sponsored',
                    style: TextStyle(
                      fontSize: AppFontSizes.bodyLarge,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _headlineCtrl.text.trim().isEmpty
                        ? 'Book same-day grooming in SoHo'
                        : _headlineCtrl.text.trim(),
                    style: const TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () {
                setState(() => _campaignLive = !_campaignLive);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        _campaignLive
                            ? 'Local Ads campaign launched (\$$_dailyBudget/day)'
                            : 'Campaign paused',
                      ),
                    ),
                  );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _campaignLive
                    ? AppColorConstants.espresso
                    : AppColorConstants.primary,
                foregroundColor: AppColorConstants.white,
                minimumSize: const Size.fromHeight(50),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: Text(
                _campaignLive ? 'Pause Campaign' : 'Launch Local Ads Campaign',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
