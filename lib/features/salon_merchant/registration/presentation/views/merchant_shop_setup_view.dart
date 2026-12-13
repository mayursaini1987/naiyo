import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';

/// Studio Onboarding & KYC Setup form for entering shop info, bank/GST/PAN, and studio checks.
class MerchantShopSetupView extends StatefulWidget {
  const MerchantShopSetupView({super.key});

  @override
  State<MerchantShopSetupView> createState() => _MerchantShopSetupViewState();
}

class _MerchantShopSetupViewState extends State<MerchantShopSetupView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _studioNameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _gstCtrl;
  late final TextEditingController _panCtrl;
  late final TextEditingController _bankCtrl;
  bool _photosUploaded = true;
  bool _hygieneSigned = true;

  @override
  void initState() {
    super.initState();
    final currentName = Get.isRegistered<MerchantRegistrationController>()
        ? Get.find<MerchantRegistrationController>().status.value?.studioName
        : null;
    _studioNameCtrl = TextEditingController(
      text: (currentName != null && currentName.trim().isNotEmpty)
          ? currentName.trim()
          : 'Maison Noir Grooming',
    );
    _addressCtrl = TextEditingController(
      text: '142 Mercer St, SoHo, New York',
    );
    _phoneCtrl = TextEditingController(text: '+1 (212) 555-0194');
    _gstCtrl = TextEditingController(text: '27AAACN4920R1ZV');
    _panCtrl = TextEditingController(text: 'AAACN4920R');
    _bankCtrl = TextEditingController(text: 'HDFC ••4821');
  }

  @override
  void dispose() {
    _studioNameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _gstCtrl.dispose();
    _panCtrl.dispose();
    _bankCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (Get.isRegistered<MerchantRegistrationController>()) {
      final ok = await Get.find<MerchantRegistrationController>().submitShopSetup(
        studioName: _studioNameCtrl.text,
        address: _addressCtrl.text,
        phoneNumber: _phoneCtrl.text,
        gstNumber: _gstCtrl.text,
        panNumber: _panCtrl.text,
        bankAccountMask: _bankCtrl.text,
        photosUploaded: _photosUploaded,
        hygieneSigned: _hygieneSigned,
      );
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Studio details & KYC saved')),
          );
        Get.back<void>();
      } else {
        final message =
            Get.find<MerchantRegistrationController>().errorMessage.value ??
            'Unable to save studio details.';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    } else {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Studio & KYC Setup'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
            children: [
              _FormSectionCard(
                title: '1. Studio Profile',
                children: [
                  TextFormField(
                    controller: _studioNameCtrl,
                    decoration: const InputDecoration(labelText: 'Studio Name'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Street Address & Neighborhood',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Studio Contact Phone',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _FormSectionCard(
                title: '2. Bank & Tax KYC',
                children: [
                  TextFormField(
                    controller: _bankCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Payout Bank Account / Mask',
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _gstCtrl,
                    decoration: const InputDecoration(labelText: 'GST Number'),
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _panCtrl,
                    decoration: const InputDecoration(labelText: 'PAN Number'),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _FormSectionCard(
                title: '3. Photos & Compliance',
                children: [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _photosUploaded,
                    activeColor: AppColorConstants.primary,
                    onChanged: (v) =>
                        setState(() => _photosUploaded = v ?? false),
                    title: const Text('3 Studio Interior & Chair Photos'),
                    subtitle: const Text('Verified resolution & lighting'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _hygieneSigned,
                    activeColor: AppColorConstants.primary,
                    onChanged: (v) =>
                        setState(() => _hygieneSigned = v ?? false),
                    title: const Text('Single-Use Blade & Hygiene Pledge'),
                    subtitle: const Text('Required for Verified Studio badge'),
                  ),
                ],
              ),
              SizedBox(height: 22.h),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(50.h),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                ),
                child: const Text('Save & Submit for Verification'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22.r),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(18.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 14.h),
            ...children,
          ],
        ),
      ),
    );
  }
}
