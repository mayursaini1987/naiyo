import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';

/// Salon Merchant Local Studio Ads campaign builder and live reach estimator.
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
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
          children: [
            const DummyDataBanner(
              reason: 'No Local Studio Ads API endpoint available.',
            ),
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: AppColorConstants.border),
                boxShadow: const [
                  BoxShadow(
                    color: AppColorConstants.shadowLight,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: _campaignLive
                              ? AppColorConstants.verifiedBg
                              : AppColorConstants.secondaryContainer,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Text(
                          _campaignLive ? 'Campaign Live' : 'Draft Campaign',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: _campaignLive
                                ? AppColorConstants.verifiedGreen
                                : AppColorConstants.primary,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          '~$_estimatedReach local views/wk',
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    'Ad Headline',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: _headlineCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Enter offer or studio highlight',
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'Daily Budget',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 10.w,
                    children: [10, 25, 50].map((budget) {
                      final selected = _dailyBudget == budget;
                      return ChoiceChip(
                        label: Text('₹$budget/day'),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _dailyBudget = budget),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'Target Radius around SoHo',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 10.w,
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
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(color: AppColorConstants.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ad Preview',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Maison Noir Grooming · Sponsored',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    _headlineCtrl.text.trim().isEmpty
                        ? 'Book same-day grooming in SoHo'
                        : _headlineCtrl.text.trim(),
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              onPressed: () {
                setState(() => _campaignLive = !_campaignLive);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        _campaignLive
                            ? 'Local Ads campaign launched (₹$_dailyBudget/day)'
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
                minimumSize: Size.fromHeight(50.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26.r),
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
