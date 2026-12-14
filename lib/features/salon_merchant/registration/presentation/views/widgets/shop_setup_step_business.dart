import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/indian_business_validators.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/onboarding_form_section_card.dart';

/// Step 1: Salon business identity, opening date, chairs, shift timings, and amenities.
class ShopSetupStepBusiness extends StatelessWidget {
  const ShopSetupStepBusiness({
    super.key,
    required this.studioNameCtrl,
    required this.openingDateCtrl,
    required this.phoneCtrl,
    required this.aboutCtrl,
    required this.salonCategory,
    required this.totalChairs,
    required this.openingTime,
    required this.closingTime,
    required this.weeklyOffDays,
    required this.amenities,
    required this.onCategoryChanged,
    required this.onPickOpeningDate,
    required this.onChairsChanged,
    required this.onPickOpeningTime,
    required this.onPickClosingTime,
    required this.onToggleWeekOff,
    required this.onToggleAmenity,
  });

  final TextEditingController studioNameCtrl;
  final TextEditingController openingDateCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController aboutCtrl;
  final String salonCategory;
  final int totalChairs;
  final String openingTime;
  final String closingTime;
  final List<String> weeklyOffDays;
  final List<String> amenities;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onPickOpeningDate;
  final ValueChanged<int> onChairsChanged;
  final VoidCallback onPickOpeningTime;
  final VoidCallback onPickClosingTime;
  final ValueChanged<String> onToggleWeekOff;
  final ValueChanged<String> onToggleAmenity;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingFormSectionCard(
          title: 'Salon Business Profile',
          subtitle:
              'Customer-facing salon details (separate from your personal owner profile).',
          children: [
            TextFormField(
              controller: studioNameCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Salon / Brand Name *',
                hintText: 'e.g. Royal Scissors Studio',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
              validator: (v) =>
                  IndianBusinessValidators.validateRequired(v, 'Salon name'),
            ),
            SizedBox(height: 14.h),
            Text(
              'Salon Category *',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: IndianBusinessValidators.salonCategories.map((cat) {
                final selected = salonCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => onCategoryChanged(cat),
                );
              }).toList(),
            ),
            SizedBox(height: 14.h),
            TextFormField(
              controller: openingDateCtrl,
              readOnly: true,
              onTap: onPickOpeningDate,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Salon Opening / Est. Date *',
                hintText: 'YYYY-MM-DD',
                prefixIcon: Icon(Icons.calendar_today_outlined),
                suffixIcon: Icon(Icons.arrow_drop_down_rounded),
              ),
              validator: IndianBusinessValidators.validateOpeningDate,
            ),
            SizedBox(height: 14.h),
            TextFormField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
              ],
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Salon Contact Phone (+91) *',
                hintText: '+91 9876543210',
                prefixIcon: Icon(Icons.call_outlined),
              ),
              validator: IndianBusinessValidators.validateIndianPhone,
            ),
            SizedBox(height: 14.h),
            TextFormField(
              controller: aboutCtrl,
              maxLines: 3,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'About Salon & Specialties (Optional)',
                hintText:
                    'Describe your studio ambience, grooming specialties, or hygiene standards',
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        OnboardingFormSectionCard(
          title: 'Chairs, Timings & Amenities',
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Active Chairs / Stations *',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: totalChairs > 1
                      ? () => onChairsChanged(totalChairs - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                Text(
                  '$totalChairs',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.primary,
                  ),
                ),
                IconButton(
                  onPressed: totalChairs < 50
                      ? () => onChairsChanged(totalChairs + 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPickOpeningTime,
                    icon: const Icon(Icons.schedule_outlined),
                    label: Text('Opens: $openingTime'),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPickClosingTime,
                    icon: const Icon(Icons.nights_stay_outlined),
                    label: Text('Closes: $closingTime'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Text(
              'Weekly Off Days (Optional)',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: IndianBusinessValidators.weekDays.map((day) {
                final isOff = weeklyOffDays.contains(day);
                return FilterChip(
                  label: Text(day),
                  selected: isOff,
                  onSelected: (_) => onToggleWeekOff(day),
                );
              }).toList(),
            ),
            SizedBox(height: 14.h),
            Text(
              'Salon Amenities',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: IndianBusinessValidators.amenityOptions.map((item) {
                final active = amenities.contains(item);
                return FilterChip(
                  label: Text(item),
                  selected: active,
                  onSelected: (_) => onToggleAmenity(item),
                );
              }).toList(),
            ),
          ],
        ),
      ],
    );
  }
}
