import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/indian_business_validators.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/onboarding_form_section_card.dart';

/// Optional step 4: Indian tax registrations, local licenses, and hygiene pledge.
class ShopSetupStepCompliance extends StatelessWidget {
  const ShopSetupStepCompliance({
    super.key,
    required this.entityType,
    required this.legalBusinessNameCtrl,
    required this.panCtrl,
    required this.panDocUrl,
    required this.isGstRegistered,
    required this.gstCtrl,
    required this.gstDocUrl,
    required this.udyamCtrl,
    required this.cinLlpinCtrl,
    required this.entityDeedDocUrl,
    required this.shopActCtrl,
    required this.shopActState,
    required this.shopActDocUrl,
    required this.tradeLicenseCtrl,
    required this.tradeLicenseExpiryCtrl,
    required this.tradeLicenseDocUrl,
    required this.hygieneSigned,
    required this.isUploading,
    required this.onEntityTypeChanged,
    required this.onGstRegisteredChanged,
    required this.onShopActStateChanged,
    required this.onPickTradeLicenseExpiry,
    required this.onHygieneChanged,
    required this.onUploadDoc,
    required this.onClearDoc,
    this.documentReviews = const {},
    this.restrictToDeclinedOnly = false,
  });

  final String entityType;
  final TextEditingController legalBusinessNameCtrl;
  final TextEditingController panCtrl;
  final String panDocUrl;
  final bool isGstRegistered;
  final TextEditingController gstCtrl;
  final String gstDocUrl;
  final TextEditingController udyamCtrl;
  final TextEditingController cinLlpinCtrl;
  final String entityDeedDocUrl;
  final TextEditingController shopActCtrl;
  final String shopActState;
  final String shopActDocUrl;
  final TextEditingController tradeLicenseCtrl;
  final TextEditingController tradeLicenseExpiryCtrl;
  final String tradeLicenseDocUrl;
  final bool hygieneSigned;
  final bool isUploading;
  final ValueChanged<String?> onEntityTypeChanged;
  final ValueChanged<bool> onGstRegisteredChanged;
  final ValueChanged<String?> onShopActStateChanged;
  final VoidCallback onPickTradeLicenseExpiry;
  final ValueChanged<bool> onHygieneChanged;
  final ValueChanged<String> onUploadDoc;
  final ValueChanged<String> onClearDoc;
  final Map<String, DocumentReviewState> documentReviews;
  final bool restrictToDeclinedOnly;

  bool get _needsCinOrLlpin =>
      entityType == 'llp' ||
      entityType == 'private_limited' ||
      entityType == 'opc';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingFormSectionCard(
          title: 'Indian Business Entity & Tax (Optional for now)',
          subtitle:
              'Add tax registration details now or later when they are available.',
          children: [
            DropdownButtonFormField<String>(
              initialValue: entityType,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Business Entity Type',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
              items: IndianBusinessValidators.entityTypeLabels.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(
                        e.value,
                        style: TextStyle(fontSize: AppFontSizes.body.sp),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onEntityTypeChanged,
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: legalBusinessNameCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Legal Registered Business Name',
                hintText: 'As on PAN / Registration Certificate',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) => IndianBusinessValidators.validateRequired(
                v,
                'Legal business name',
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: panCtrl,
              textCapitalization: TextCapitalization.characters,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
              ],
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Business / Proprietor PAN',
                hintText: 'e.g. AAACN4920R',
                counterText: '',
                prefixIcon: Icon(Icons.credit_card_outlined),
              ),
              validator: IndianBusinessValidators.validatePan,
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'PAN Card Copy',
              uploadedUrl: panDocUrl,
              isUploading: isUploading,
              reviewState: documentReviews['pan_doc'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('pan_doc'),
              onClearPressed: () => onClearDoc('pan_doc'),
            ),
            SizedBox(height: 12.h),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: isGstRegistered,
              activeTrackColor: AppColorConstants.primary,
              onChanged: documentReviews['gst_doc']?.isApproved == true
                  ? null
                  : onGstRegisteredChanged,
              title: Text(
                'GST Registered Business',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                isGstRegistered
                    ? 'Enter your 15-character GSTIN below'
                    : 'Below ₹20L / ₹10L threshold (GST Exempt)',
                style: TextStyle(fontSize: AppFontSizes.caption.sp),
              ),
            ),
            if (isGstRegistered) ...[
              SizedBox(height: 8.h),
              TextFormField(
                controller: gstCtrl,
                textCapitalization: TextCapitalization.characters,
                maxLength: 15,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                ],
                style: TextStyle(fontSize: AppFontSizes.body.sp),
                decoration: const InputDecoration(
                  labelText: 'GSTIN (15 Characters)',
                  hintText: 'e.g. 08AAACN4920R1ZV',
                  counterText: '',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
                validator: (v) => IndianBusinessValidators.validateGst(
                  v,
                  isGstRegistered: isGstRegistered,
                ),
              ),
              SizedBox(height: 10.h),
              OnboardingDocUploadRow(
                label: 'GST Registration Certificate',
                uploadedUrl: gstDocUrl,
                isUploading: isUploading,
                reviewState: documentReviews['gst_doc'],
                restrictToDeclinedOnly: restrictToDeclinedOnly,
                onUploadPressed: () => onUploadDoc('gst_doc'),
                onClearPressed: () => onClearDoc('gst_doc'),
              ),
            ],
            SizedBox(height: 12.h),
            TextFormField(
              controller: udyamCtrl,
              textCapitalization: TextCapitalization.characters,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Udyam / MSME Number (Optional)',
                hintText: 'UDYAM-RJ-17-0012345',
                prefixIcon: Icon(Icons.verified_outlined),
              ),
              validator: IndianBusinessValidators.validateUdyam,
            ),
            if (_needsCinOrLlpin || entityType == 'partnership') ...[
              SizedBox(height: 12.h),
              if (_needsCinOrLlpin)
                TextFormField(
                  controller: cinLlpinCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: TextStyle(fontSize: AppFontSizes.body.sp),
                  decoration: const InputDecoration(
                    labelText: 'CIN / LLPIN',
                    hintText: 'Company / LLP Identification Number',
                    prefixIcon: Icon(Icons.domain_verification_outlined),
                  ),
                  validator: (v) => _needsCinOrLlpin
                      ? IndianBusinessValidators.validateRequired(v, 'CIN/LLPIN')
                      : null,
                ),
              SizedBox(height: 10.h),
              OnboardingDocUploadRow(
                label: entityType == 'partnership'
                    ? 'Partnership Deed'
                    : 'Incorporation Certificate (COI)',
                uploadedUrl: entityDeedDocUrl,
                isUploading: isUploading,
                reviewState: documentReviews['entity_deed_doc'],
                restrictToDeclinedOnly: restrictToDeclinedOnly,
                onUploadPressed: () => onUploadDoc('entity_deed_doc'),
                onClearPressed: () => onClearDoc('entity_deed_doc'),
              ),
            ],
          ],
        ),
        SizedBox(height: 16.h),
        OnboardingFormSectionCard(
          title: 'Local Municipal Licenses & Hygiene',
          subtitle:
              'Add local licenses and the hygiene pledge now or later.',
          children: [
            TextFormField(
              controller: shopActCtrl,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Shop & Establishment / Gumasta No.',
                hintText: 'e.g. RJ/JPR/SHOP/2023/4481',
                prefixIcon: Icon(Icons.assignment_outlined),
              ),
              validator: (v) => IndianBusinessValidators.validateRequired(
                v,
                'Shop & Establishment license number',
              ),
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              initialValue: IndianBusinessValidators.indianStates.contains(shopActState)
                  ? shopActState
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'License Issuing State',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: IndianBusinessValidators.indianStates
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        s,
                        style: TextStyle(fontSize: AppFontSizes.body.sp),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onShopActStateChanged,
              validator: (v) => IndianBusinessValidators.validateRequired(
                v,
                'License issuing state',
              ),
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'Shop & Establishment Certificate',
              uploadedUrl: shopActDocUrl,
              isUploading: isUploading,
              reviewState: documentReviews['shop_act_doc'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('shop_act_doc'),
              onClearPressed: () => onClearDoc('shop_act_doc'),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: tradeLicenseCtrl,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Municipal Trade / Health NOC (Optional)',
                hintText: 'e.g. JMC/TRD/2024/9912',
                prefixIcon: Icon(Icons.health_and_safety_outlined),
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: tradeLicenseExpiryCtrl,
              readOnly: true,
              onTap: onPickTradeLicenseExpiry,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Trade License Expiry Date (Optional)',
                hintText: 'YYYY-MM-DD',
                prefixIcon: Icon(Icons.event_outlined),
              ),
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'Municipal Trade License Copy',
              uploadedUrl: tradeLicenseDocUrl,
              isUploading: isUploading,
              reviewState: documentReviews['trade_license_doc'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('trade_license_doc'),
              onClearPressed: () => onClearDoc('trade_license_doc'),
            ),
            SizedBox(height: 8.h),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: hygieneSigned,
              activeColor: AppColorConstants.primary,
              onChanged: (v) => onHygieneChanged(v ?? false),
              title: Text(
                'Single-Use Blade, Sanitization & Sharp-Waste Pledge',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Can be completed later when preparing for verified status.',
                style: TextStyle(fontSize: AppFontSizes.caption.sp),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
