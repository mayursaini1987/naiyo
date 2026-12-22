import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/indian_business_validators.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/onboarding_form_section_card.dart';

/// Optional step 5: Indian bank settlement and owner/signatory identity KYC.
class ShopSetupStepBankingKyc extends StatelessWidget {
  const ShopSetupStepBankingKyc({
    super.key,
    required this.accountHolderNameCtrl,
    required this.bankAccountType,
    required this.bankNameCtrl,
    required this.accountNumberCtrl,
    required this.confirmAccountNumberCtrl,
    required this.ifscCodeCtrl,
    required this.upiIdCtrl,
    required this.bankProofDocUrl,
    required this.existingAccountLast4,
    required this.signatoryNameCtrl,
    required this.signatoryDesignationCtrl,
    required this.kycIdType,
    required this.kycIdNumberCtrl,
    required this.existingKycMasked,
    required this.kycIdFrontUrl,
    required this.kycIdBackUrl,
    required this.ownerSelfieUrl,
    required this.isUploading,
    required this.onAccountTypeChanged,
    required this.onKycIdTypeChanged,
    required this.onUploadDoc,
    required this.onClearDoc,
    this.documentReviews = const {},
    this.restrictToDeclinedOnly = false,
  });

  final TextEditingController accountHolderNameCtrl;
  final String bankAccountType;
  final TextEditingController bankNameCtrl;
  final TextEditingController accountNumberCtrl;
  final TextEditingController confirmAccountNumberCtrl;
  final TextEditingController ifscCodeCtrl;
  final TextEditingController upiIdCtrl;
  final String bankProofDocUrl;
  final String existingAccountLast4;
  final TextEditingController signatoryNameCtrl;
  final TextEditingController signatoryDesignationCtrl;
  final String kycIdType;
  final TextEditingController kycIdNumberCtrl;
  final String existingKycMasked;
  final String kycIdFrontUrl;
  final String kycIdBackUrl;
  final String ownerSelfieUrl;
  final bool isUploading;
  final ValueChanged<String> onAccountTypeChanged;
  final ValueChanged<String?> onKycIdTypeChanged;
  final ValueChanged<String> onUploadDoc;
  final ValueChanged<String> onClearDoc;
  final Map<String, DocumentReviewState> documentReviews;
  final bool restrictToDeclinedOnly;

  @override
  Widget build(BuildContext context) {
    final hasSavedAccount =
        existingAccountLast4.trim().isNotEmpty &&
        accountNumberCtrl.text.trim().isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingFormSectionCard(
          title: 'Indian Bank Settlement Account (Optional for now)',
          subtitle:
              'Add payout details later, before receiving IMPS or NEFT settlements.',
          children: [
            TextFormField(
              controller: accountHolderNameCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Account Holder / Beneficiary Name',
                hintText: 'As printed on bank passbook/cheque',
                prefixIcon: Icon(Icons.account_box_outlined),
              ),
              validator: (v) => IndianBusinessValidators.validateRequired(
                v,
                'Account holder name',
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Current Account'),
                    selected: bankAccountType == 'current',
                    onSelected: (_) => onAccountTypeChanged('current'),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Savings Account'),
                    selected: bankAccountType == 'savings',
                    onSelected: (_) => onAccountTypeChanged('savings'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: bankNameCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Bank Name',
                hintText: 'e.g. HDFC Bank / SBI / ICICI Bank',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              validator: (v) =>
                  IndianBusinessValidators.validateRequired(v, 'Bank name'),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: accountNumberCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: InputDecoration(
                labelText: hasSavedAccount
                    ? 'Account Number (saved ••$existingAccountLast4)'
                    : 'Bank Account Number',
                hintText: hasSavedAccount
                    ? 'Enter to replace saved account'
                    : '9 to 18 digits',
                prefixIcon: const Icon(Icons.numbers_rounded),
              ),
              validator: (v) {
                if (hasSavedAccount && (v == null || v.trim().isEmpty)) {
                  return null;
                }
                return IndianBusinessValidators.validateBankAccount(v);
              },
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: confirmAccountNumberCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Confirm Bank Account Number',
                hintText: 'Re-enter account number',
                prefixIcon: Icon(Icons.verified_user_outlined),
              ),
              validator: (v) {
                if (hasSavedAccount &&
                    accountNumberCtrl.text.trim().isEmpty &&
                    (v == null || v.trim().isEmpty)) {
                  return null;
                }
                return IndianBusinessValidators.validateConfirmBankAccount(
                  v,
                  accountNumberCtrl.text,
                );
              },
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: ifscCodeCtrl,
              textCapitalization: TextCapitalization.characters,
              maxLength: 11,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
              ],
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'IFSC Code (11 Characters)',
                hintText: 'e.g. HDFC0001234',
                counterText: '',
                prefixIcon: Icon(Icons.qr_code_outlined),
              ),
              validator: IndianBusinessValidators.validateIfsc,
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: upiIdCtrl,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Business UPI ID / VPA (Optional)',
                hintText: 'e.g. salonname@okhdfcbank',
                prefixIcon: Icon(Icons.currency_rupee_rounded),
              ),
              validator: IndianBusinessValidators.validateUpiId,
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'Cancelled Cheque / Passbook Front',
              uploadedUrl: bankProofDocUrl,
              isUploading: isUploading,
              reviewState: documentReviews['bank_proof_doc'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('bank_proof_doc'),
              onClearPressed: () => onClearDoc('bank_proof_doc'),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        OnboardingFormSectionCard(
          title: 'Owner / Authorized Signatory KYC (Optional for now)',
          subtitle:
              'Complete identity verification later when setting up payouts.',
          children: [
            TextFormField(
              controller: signatoryNameCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Authorized Signatory Name',
                hintText: 'Full name as on Govt ID',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) => IndianBusinessValidators.validateRequired(
                v,
                'Authorized signatory name',
              ),
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: signatoryDesignationCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: const InputDecoration(
                labelText: 'Designation',
                hintText: 'Proprietor / Partner / Director',
                prefixIcon: Icon(Icons.work_outline_rounded),
              ),
              validator: (v) =>
                  IndianBusinessValidators.validateRequired(v, 'Designation'),
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              initialValue: kycIdType,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Identity Proof Type',
                prefixIcon: Icon(Icons.perm_identity_rounded),
              ),
              items: IndianBusinessValidators.kycIdTypeLabels.entries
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
              onChanged: onKycIdTypeChanged,
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: kycIdNumberCtrl,
              style: TextStyle(fontSize: AppFontSizes.body.sp),
              decoration: InputDecoration(
                labelText: existingKycMasked.isNotEmpty
                    ? 'ID Number (saved $existingKycMasked)'
                    : 'Identity Document Number',
                hintText: kycIdType == 'aadhaar_masked'
                    ? 'Last 4 digits or 12-digit Aadhaar (masked)'
                    : 'Enter document number',
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
              validator: (v) {
                if (existingKycMasked.isNotEmpty &&
                    (v == null || v.trim().isEmpty)) {
                  return null;
                }
                return IndianBusinessValidators.validateKycIdNumber(
                  v,
                  kycIdType,
                );
              },
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'Govt ID Front Side',
              uploadedUrl: kycIdFrontUrl,
              isUploading: isUploading,
              reviewState: documentReviews['kyc_id_front'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('kyc_id_front'),
              onClearPressed: () => onClearDoc('kyc_id_front'),
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'Govt ID Back Side (Optional)',
              uploadedUrl: kycIdBackUrl,
              isUploading: isUploading,
              reviewState: documentReviews['kyc_id_back'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('kyc_id_back'),
              onClearPressed: () => onClearDoc('kyc_id_back'),
            ),
            SizedBox(height: 10.h),
            OnboardingDocUploadRow(
              label: 'Owner Live Selfie',
              uploadedUrl: ownerSelfieUrl,
              isUploading: isUploading,
              reviewState: documentReviews['owner_selfie'],
              restrictToDeclinedOnly: restrictToDeclinedOnly,
              onUploadPressed: () => onUploadDoc('owner_selfie'),
              onClearPressed: () => onClearDoc('owner_selfie'),
            ),
            SizedBox(height: 6.h),
            Text(
              'Note: Only masked ID references are stored; raw Aadhaar numbers are never persisted.',
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
