import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_model.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/verification_step.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/merchant_shop_setup_view.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/onboarding_form_section_card.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/shop_setup_step_media.dart';

const String _pngDataUriA =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAACklEQVR4nGMAAQAABQABDQottAAAAABJRU5ErkJggg==';
const String _pngDataUriB =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=';

final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=',
);

Map<String, dynamic> _sampleRejectedPayloadJson() {
  return {
    'studioName': 'Naiyo Flagship Salon',
    'currentStep': 3,
    'totalSteps': 4,
    'estimatedRemaining': 'Action required',
    'selectedServices': ['Haircut', 'Beard Styling'],
    'status': 'rejected',
    'rejectionReason':
        'Please re-upload the declined items: Owner Selfie, Studio Slider #2.',
    'businessProfile': {
      'studioName': 'Naiyo Flagship Salon',
      'salonCategory': 'Unisex Studio',
      'openingDate': '2022-08-15',
      'phoneNumber': '+91 9876543210',
      'totalChairs': 5,
      'openingTime': '09:30 AM',
      'closingTime': '09:30 PM',
      'weeklyOffDays': [],
      'amenities': ['AC', 'UPI/Card'],
      'about': 'Luxury grooming studio.',
    },
    'location': {
      'address': '12 MG Road, Indiranagar, Bengaluru, Karnataka 560038',
      'addressLine1': '12 MG Road',
      'locality': 'Indiranagar',
      'landmark': 'Near Metro',
      'city': 'Bengaluru',
      'state': 'Karnataka',
      'pincode': '560038',
    },
    'media': {
      'primaryBannerUrl': _pngDataUriA,
      'storefrontPhotoUrl': _pngDataUriA,
      'sliderImages': [
        {
          'id': 'slide-1',
          'imageUrl': _pngDataUriA,
          'categoryTag': 'haircutAndFade',
          'sortOrder': 0,
          'documentKey': 'slider:slide-1',
          'reviewStatus': 'approved',
          'locked': true,
        },
        {
          'id': 'slide-2',
          'imageUrl': _pngDataUriA,
          'categoryTag': 'beardRitual',
          'sortOrder': 1,
          'documentKey': 'slider:slide-2',
          'reviewStatus': 'declined',
          'rejectionReason': 'Blurry interior photo',
          'reviewNote': 'Retake in daylight facing the mirrors.',
          'locked': false,
        },
        {
          'id': 'slide-3',
          'imageUrl': _pngDataUriA,
          'categoryTag': 'hotTowel',
          'sortOrder': 2,
          'documentKey': 'slider:slide-3',
          'reviewStatus': 'approved',
          'locked': true,
        },
      ],
      'photosUploaded': true,
    },
    'compliance': {
      'entityType': 'sole_proprietorship',
      'legalBusinessName': 'Naiyo Grooming LLP',
      'panNumber': 'AAACN4920R',
      'panDocUrl': _pngDataUriA,
      'isGstRegistered': false,
      'gstNumber': '',
      'gstDocUrl': '',
      'udyamNumber': '',
      'cinLlpin': '',
      'entityDeedDocUrl': '',
      'shopActNumber': '',
      'shopActState': '',
      'shopActDocUrl': '',
      'tradeLicenseNumber': '',
      'tradeLicenseExpiry': '',
      'tradeLicenseDocUrl': '',
      'hygieneSigned': true,
    },
    'banking': {
      'accountHolderName': 'Rohan Sharma',
      'accountType': 'current',
      'accountNumber': '123456784821',
      'bankName': 'HDFC Bank',
      'ifscCode': 'HDFC0001234',
      'upiId': '',
      'bankProofDocUrl': _pngDataUriA,
      'accountNumberMasked': 'HDFC Bank ••4821',
      'accountLast4': '4821',
    },
    'ownerKyc': {
      'signatoryName': 'Rohan Sharma',
      'signatoryDesignation': 'Proprietor',
      'kycIdType': 'aadhaar_masked',
      'kycIdNumber': 'XXXX-XXXX-4321',
      'kycIdFrontUrl': _pngDataUriA,
      'kycIdBackUrl': '',
      'ownerSelfieUrl': _pngDataUriA,
      'kycIdNumberMasked': 'XXXX-XXXX-4321',
    },
    'documentReviews': {
      'studio_cover': {
        'documentKey': 'studio_cover',
        'label': 'Studio Cover Banner',
        'status': 'approved',
        'locked': true,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'studio_storefront': {
        'documentKey': 'studio_storefront',
        'label': 'Storefront Exterior Photo',
        'status': 'approved',
        'locked': true,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'pan_doc': {
        'documentKey': 'pan_doc',
        'label': 'Business PAN Card',
        'status': 'approved',
        'locked': true,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'kyc_id_front': {
        'documentKey': 'kyc_id_front',
        'label': 'Signatory ID Front',
        'status': 'approved',
        'locked': true,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'owner_selfie': {
        'documentKey': 'owner_selfie',
        'label': 'Owner Live Selfie',
        'status': 'declined',
        'reasonCode': 'blurry_image',
        'reason': 'Blurry or unreadable scan',
        'note': 'Hold camera steady in bright lighting.',
        'locked': false,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'slider:slide-1': {
        'documentKey': 'slider:slide-1',
        'label': 'Studio Slider #1',
        'status': 'approved',
        'locked': true,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'slider:slide-2': {
        'documentKey': 'slider:slide-2',
        'label': 'Studio Slider #2',
        'status': 'declined',
        'reasonCode': 'poor_lighting',
        'reason': 'Blurry interior photo',
        'note': 'Retake in daylight facing the mirrors.',
        'locked': false,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
      'slider:slide-3': {
        'documentKey': 'slider:slide-3',
        'label': 'Studio Slider #3',
        'status': 'approved',
        'locked': true,
        'currentUrl': _pngDataUriA,
        'versionNumber': 1,
      },
    },
  };
}

class _FakeMediaPickerService implements StudioMediaPickerService {
  const _FakeMediaPickerService();

  @override
  Future<List<PickedStudioMedia>> pickMultipleFromGallery() async {
    return [
      PickedStudioMedia(
        bytes: _samplePngBytes,
        filename: 'picked_multi.png',
        mimeType: 'image/png',
      ),
    ];
  }

  @override
  Future<PickedStudioMedia?> pickSingleFromCamera() async {
    return PickedStudioMedia(
      bytes: _samplePngBytes,
      filename: 'picked_cam.png',
      mimeType: 'image/png',
    );
  }

  @override
  Future<PickedStudioMedia?> pickSingleFromGallery() async {
    return PickedStudioMedia(
      bytes: _samplePngBytes,
      filename: 'replacement.png',
      mimeType: 'image/png',
    );
  }
}

class _FakeMerchantRegistrationRepository
    implements MerchantRegistrationRepository {
  _FakeMerchantRegistrationRepository({required this.initialStatus});

  final StudioVerificationStatus initialStatus;
  StudioOnboardingDetails? submittedDetails;
  bool? submittedForVerification;
  final List<String> uploadedRoles = [];

  @override
  Future<Result<StudioVerificationStatus>> getVerificationStatus() async {
    return Success(initialStatus);
  }

  @override
  Future<Result<StudioVerificationStatus>> submitFullOnboarding(
    StudioOnboardingDetails details, {
    bool submitForVerification = true,
  }) async {
    submittedDetails = details;
    submittedForVerification = submitForVerification;
    return Success(
      StudioVerificationStatus(
        studioName: details.businessProfile.studioName,
        currentStep: 3,
        totalSteps: 4,
        estimatedRemaining: 'Under review',
        steps: const [
          VerificationStep(
            stepNumber: 1,
            title: 'Account Created',
            subtitle: 'Done',
            state: VerificationStepState.done,
          ),
        ],
        selectedServices: const ['Haircut'],
        verificationStatus: 'under_review',
        isVerified: false,
        isUnderReview: true,
        isRejected: false,
        onboardingDetails: details,
      ),
    );
  }

  @override
  Future<Result<StudioVerificationStatus>> submitShopSetup({
    required String studioName,
    required String address,
    required String phoneNumber,
    required String gstNumber,
    required String panNumber,
    required String bankAccountMask,
    required bool photosUploaded,
    required bool hygieneSigned,
  }) async {
    return const ResultError(ServerFailure('Not used in test'));
  }

  @override
  Future<Result<List<String>>> updateSelectedServices(
    List<String> services,
  ) async {
    return Success(services);
  }

  @override
  Future<Result<String>> uploadStudioMedia({
    required PickedStudioMedia media,
    required String mediaRole,
    String? categoryTag,
  }) async {
    uploadedRoles.add(mediaRole);
    return const Success(_pngDataUriB);
  }
}

Widget _wrapWithApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(412, 920),
    minTextAdapt: true,
    splitScreenMode: true,
    fontSizeResolver: FontSizeResolvers.radius,
    builder: (_, _) => GetMaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  tearDown(Get.reset);

  group('Document review model & controller state', () {
    test('parses documentReviews, slider IDs, and rejected verification status', () {
      final json = _sampleRejectedPayloadJson();
      final model = StudioVerificationModel.fromJson(json);

      expect(model.verificationStatus, 'rejected');
      expect(model.isRejected, isTrue);
      expect(model.isUnderReview, isFalse);
      expect(model.hasDeclinedDocuments, isTrue);
      expect(model.canContinue, isTrue);

      final details = model.onboardingDetails!;
      expect(details.reviewFor('pan_doc')?.isApproved, isTrue);
      expect(details.reviewFor('pan_doc')?.locked, isTrue);

      final selfieReview = details.reviewFor('owner_selfie')!;
      expect(selfieReview.isDeclined, isTrue);
      expect(
        selfieReview.reasonSummary,
        'Blurry or unreadable scan — Hold camera steady in bright lighting.',
      );

      expect(details.declinedReviews.map((r) => r.documentKey), containsAll([
        'owner_selfie',
        'slider:slide-2',
      ]));
      expect(details.media.sliderImages[1].id, 'slide-2');
      expect(details.media.sliderImages[1].documentKey, 'slider:slide-2');
      expect(details.media.sliderImages[1].reviewStatus, 'declined');
      expect(details.media.sliderImages[1].locked, isFalse);
      expect(details.media.sliderImages[0].locked, isTrue);
    });

    test(
      'controller overlays authoritative server documentReviews onto cached draft and disables dashboard skip',
      () async {
        final storage = InMemoryStorageService();
        await storage.writeString(AppConstants.keyUserId, 'merchant-42');
        await storage.writeBool(
          MerchantRegistrationController.mandatoryDetailsCompleteStorageKey(
            storage,
          ),
          true,
        );
        await storage.writeBool(AppConstants.keyMerchantUnderReview, true);
        // Cached draft before admin review (no documentReviews)
        final cachedJson = Map<String, dynamic>.from(
          _sampleRejectedPayloadJson(),
        )..remove('documentReviews');
        await storage.writeString(
          MerchantRegistrationController.localDraftStorageKey(storage),
          jsonEncode({'details': cachedJson}),
        );
        Get.put<StorageService>(storage);

        final serverStatus = StudioVerificationModel.fromJson(
          _sampleRejectedPayloadJson(),
        );
        final repo = _FakeMerchantRegistrationRepository(
          initialStatus: serverStatus,
        );
        final controller = MerchantRegistrationController(repository: repo);
        controller.onInit();
        await controller.loadVerificationStatus();

        expect(controller.isRejected, isTrue);
        expect(controller.isUnderReview, isFalse);
        expect(controller.shouldSkipToDashboard, isFalse);
        expect(
          controller.effectiveOnboardingDetails?.reviewFor('owner_selfie')?.isDeclined,
          isTrue,
        );
        expect(
          controller.effectiveOnboardingDetails?.reviewFor('pan_doc')?.isApproved,
          isTrue,
        );
      },
    );
  });

  group('OnboardingDocUploadRow & ShopSetupStepMedia customer-side locking', () {
    testWidgets(
      'locks approved rows as read-only with checkmark, disables pending rows during re-upload, and enables declined rows with reason',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var declinedTapped = 0;

        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  OnboardingDocUploadRow(
                    label: 'Business PAN Card',
                    uploadedUrl: _pngDataUriA,
                    isUploading: false,
                    onUploadPressed: () {},
                    onClearPressed: () {},
                    restrictToDeclinedOnly: true,
                    reviewState: const DocumentReviewState(
                      documentKey: 'pan_doc',
                      label: 'Business PAN Card',
                      status: 'approved',
                      locked: true,
                      currentUrl: _pngDataUriA,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OnboardingDocUploadRow(
                    label: 'GST Certificate',
                    uploadedUrl: _pngDataUriA,
                    isUploading: false,
                    onUploadPressed: () {},
                    onClearPressed: () {},
                    restrictToDeclinedOnly: true,
                    reviewState: const DocumentReviewState(
                      documentKey: 'gst_doc',
                      label: 'GST Certificate',
                      status: 'pending',
                      locked: false,
                      currentUrl: _pngDataUriA,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OnboardingDocUploadRow(
                    label: 'Owner Live Selfie',
                    uploadedUrl: _pngDataUriA,
                    isUploading: false,
                    onUploadPressed: () => declinedTapped++,
                    restrictToDeclinedOnly: true,
                    reviewState: const DocumentReviewState(
                      documentKey: 'owner_selfie',
                      label: 'Owner Live Selfie',
                      status: 'declined',
                      reasonCode: 'blurry_image',
                      reason: 'Blurry or unreadable scan',
                      note: 'Take photo in daylight',
                      locked: false,
                      currentUrl: _pngDataUriA,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Approved item is locked read-only with checkmark badge.
        expect(find.text('Approved · Read-only'), findsOneWidget);
        expect(find.text('Approved'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
        expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

        // Pending item is disabled during re-upload mode; declined item has enabled "Re-upload".
        expect(find.text('Locked during re-upload'), findsOneWidget);
        final textButtons = tester
            .widgetList<TextButton>(find.byType(TextButton))
            .toList();
        expect(textButtons.length, 2); // Pending "Replace" (disabled) + Declined "Re-upload" (enabled)
        expect(textButtons[0].onPressed, isNull);
        expect(textButtons[1].onPressed, isNotNull);

        // Declined item displays reason + allows replacement tap.
        expect(find.text('Re-upload requested'), findsOneWidget);
        expect(
          find.text('Reason: Blurry or unreadable scan — Take photo in daylight'),
          findsOneWidget,
        );
        await tester.tap(find.text('Re-upload'));
        await tester.pump();
        expect(declinedTapped, 1);
      },
    );

    testWidgets(
      'ShopSetupStepMedia hides upload on approved cover and enables Re-upload only for declined storefront & slider',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        int? replacedSliderIndex;
        var storefrontPicked = 0;

        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ShopSetupStepMedia(
                primaryBannerUrl: _pngDataUriA,
                storefrontPhotoUrl: _pngDataUriA,
                sliderImages: const [
                  StudioSliderImage(
                    id: 'slide-1',
                    imageUrl: _pngDataUriA,
                    sortOrder: 0,
                    documentKey: 'slider:slide-1',
                    reviewStatus: 'approved',
                    locked: true,
                  ),
                  StudioSliderImage(
                    id: 'slide-2',
                    imageUrl: _pngDataUriA,
                    sortOrder: 1,
                    documentKey: 'slider:slide-2',
                    reviewStatus: 'declined',
                    rejectionReason: 'Blurry interior photo',
                    reviewNote: 'Retake facing mirrors',
                    locked: false,
                  ),
                ],
                isUploading: false,
                restrictToDeclinedOnly: true,
                primaryBannerReview: const DocumentReviewState(
                  documentKey: 'studio_cover',
                  label: 'Studio Cover Banner',
                  status: 'approved',
                  locked: true,
                  currentUrl: _pngDataUriA,
                ),
                storefrontReview: const DocumentReviewState(
                  documentKey: 'studio_storefront',
                  label: 'Storefront Exterior Photo',
                  status: 'declined',
                  reason: 'Signboard cut off',
                  locked: false,
                  currentUrl: _pngDataUriA,
                ),
                documentReviews: const {
                  'studio_cover': DocumentReviewState(
                    documentKey: 'studio_cover',
                    status: 'approved',
                    locked: true,
                    currentUrl: _pngDataUriA,
                  ),
                  'studio_storefront': DocumentReviewState(
                    documentKey: 'studio_storefront',
                    status: 'declined',
                    reason: 'Signboard cut off',
                    locked: false,
                    currentUrl: _pngDataUriA,
                  ),
                  'slider:slide-1': DocumentReviewState(
                    documentKey: 'slider:slide-1',
                    status: 'approved',
                    locked: true,
                    currentUrl: _pngDataUriA,
                  ),
                  'slider:slide-2': DocumentReviewState(
                    documentKey: 'slider:slide-2',
                    status: 'declined',
                    reason: 'Blurry interior photo',
                    note: 'Retake facing mirrors',
                    locked: false,
                    currentUrl: _pngDataUriA,
                  ),
                },
                onPickPrimaryBanner: () {},
                onPickStorefrontPhoto: () => storefrontPicked++,
                onAddSliderFromGallery: () {},
                onAddSliderFromCamera: () {},
                onRemoveSliderAt: (_) {},
                onMoveSlider: (_, _) {},
                onSliderCategoryChanged: (_, _) {},
                onReplaceSliderAt: (idx) => replacedSliderIndex = idx,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Approved · Read-only'), findsNWidgets(2)); // cover + slide-1
        expect(find.text('Change Cover Banner'), findsNothing);
        expect(find.text('Upload Cover Banner *'), findsNothing);
        expect(find.byTooltip('Remove slide'), findsNothing);

        expect(
          find.text(
            'Re-upload requested: Blurry interior photo — Retake facing mirrors',
          ),
          findsOneWidget,
        );
        expect(
          find.text('Re-upload requested: Signboard cut off'),
          findsOneWidget,
        );

        await tester.ensureVisible(find.text('Re-upload'));
        await tester.tap(find.text('Re-upload'));
        await tester.pump();
        expect(replacedSliderIndex, 1);

        await tester.ensureVisible(find.text('Re-upload Storefront Photo'));
        await tester.tap(find.text('Re-upload Storefront Photo'));
        await tester.pump();
        expect(storefrontPicked, 1);
      },
    );
  });

  group('MerchantShopSetupView re-upload submission enforcement', () {
    testWidgets(
      'blocks Submit Re-uploads until declined items are replaced and preserves slider IDs when submitting',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final storage = InMemoryStorageService();
        await storage.writeString(AppConstants.keyUserId, 'merchant-99');
        Get.put<StorageService>(storage);

        final status = StudioVerificationModel.fromJson(
          _sampleRejectedPayloadJson(),
        );
        final repo = _FakeMerchantRegistrationRepository(initialStatus: status);
        final controller = Get.put<MerchantRegistrationController>(
          MerchantRegistrationController(repository: repo),
        );
        controller.status.value = status;
        controller.localDraftDetails.value = status.onboardingDetails;

        const picker = _FakeMediaPickerService();

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(412, 920),
            minTextAdapt: true,
            splitScreenMode: true,
            fontSizeResolver: FontSizeResolvers.radius,
            builder: (_, _) => GetMaterialApp(
              theme: AppTheme.light,
              home: MerchantShopSetupView(
                mediaPickerService: picker,
                initialStep: 4, // Start on final Banking & KYC tab
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Trying to submit before replacing declined owner_selfie and slider:slide-2 must be blocked.
        expect(find.text('Submit Re-uploads'), findsOneWidget);
        await tester.tap(find.text('Submit Re-uploads'));
        await tester.pumpAndSettle();

        expect(repo.submittedDetails, isNull);
        expect(
          find.textContaining('Please re-upload the declined item'),
          findsOneWidget,
        );

        // Replace declined owner_selfie on Banking & KYC tab (step 4).
        await tester.ensureVisible(find.text('5. Bank & KYC (Optional)'));
        await tester.tap(find.text('5. Bank & KYC (Optional)'));
        await tester.pumpAndSettle();

        final reuploadButtons = find.text('Re-upload');
        expect(reuploadButtons, findsOneWidget); // Only declined owner_selfie is unlocked for replacement!
        await tester.ensureVisible(reuploadButtons);
        await tester.tap(reuploadButtons);
        await tester.pumpAndSettle();

        expect(
          find.text('New replacement attached — submit for review'),
          findsOneWidget,
        );

        // Replace declined slider:slide-2 on Photos tab (step 2).
        await tester.ensureVisible(find.text('3. Banners *'));
        await tester.tap(find.text('3. Banners *'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Re-upload'));
        await tester.tap(find.text('Re-upload'));
        await tester.pumpAndSettle();

        // Navigate to final tab and submit re-uploads.
        await tester.ensureVisible(find.text('5. Bank & KYC (Optional)'));
        await tester.tap(find.text('5. Bank & KYC (Optional)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Submit Re-uploads'));
        await tester.pumpAndSettle();

        expect(repo.submittedDetails, isNotNull);
        expect(repo.submittedForVerification, isTrue);
        expect(repo.submittedDetails!.ownerKyc.ownerSelfieUrl, _pngDataUriB);
        expect(repo.submittedDetails!.media.sliderImages[1].id, 'slide-2');
        expect(
          repo.submittedDetails!.media.sliderImages[1].imageUrl,
          _pngDataUriB,
        );
        // Locked approved PAN document remained untouched.
        expect(repo.submittedDetails!.compliance.panDocUrl, _pngDataUriA);
      },
    );
  });
}
