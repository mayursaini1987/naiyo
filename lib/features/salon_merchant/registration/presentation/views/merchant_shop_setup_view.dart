import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/utils/indian_business_validators.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/core/widgets/places_autocomplete_sheet.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/shop_setup_step_banking_kyc.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/shop_setup_step_business.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/shop_setup_step_compliance.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/shop_setup_step_location.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/shop_setup_step_media.dart';

/// Multi-step salon registration wizard covering core business details,
/// location, mandatory salon photos, and optional tax and payout details.
class MerchantShopSetupView extends StatefulWidget {
  const MerchantShopSetupView({
    super.key,
    this.mediaPickerService,
    this.initialStep,
  });

  final StudioMediaPickerService? mediaPickerService;
  final int? initialStep;

  @override
  State<MerchantShopSetupView> createState() => _MerchantShopSetupViewState();
}

class _MerchantShopSetupViewState extends State<MerchantShopSetupView>
    with WidgetsBindingObserver {
  static const List<String> _stepTitles = [
    '1. Business',
    '2. Location',
    '3. Banners *',
    '4. Tax & Licenses (Optional)',
    '5. Bank & KYC (Optional)',
  ];

  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;
  String? _stepError;
  bool _isDetectingLocation = false;
  bool _isUploadingLocal = false;
  Timer? _draftSaveTimer;
  Future<void> _draftSaveQueue = Future<void>.value();
  bool _draftCleared = false;
  String? _draftStorageKey;

  // Step 1: Business Profile
  late final TextEditingController _studioNameCtrl;
  late final TextEditingController _openingDateCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _aboutCtrl;
  String _salonCategory = 'Unisex Studio';
  int _totalChairs = 2;
  String _openingTime = '09:30 AM';
  String _closingTime = '09:30 PM';
  List<String> _weeklyOffDays = [];
  List<String> _amenities = ['AC', 'UPI/Card'];

  // Step 2: Location
  late final TextEditingController _addressLine1Ctrl;
  late final TextEditingController _localityCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _pincodeCtrl;
  String _selectedState = 'Rajasthan';
  double? _latitude;
  double? _longitude;

  // Step 3: Mandatory Banner Slider & Storefront Media
  String _primaryBannerUrl = '';
  String _storefrontPhotoUrl = '';
  List<StudioSliderImage> _sliderImages = [];

  // Step 4: Optional India Tax & Municipal Licenses
  String _entityType = 'sole_proprietorship';
  late final TextEditingController _legalBusinessNameCtrl;
  late final TextEditingController _panCtrl;
  String _panDocUrl = '';
  bool _isGstRegistered = false;
  late final TextEditingController _gstCtrl;
  String _gstDocUrl = '';
  late final TextEditingController _udyamCtrl;
  late final TextEditingController _cinLlpinCtrl;
  String _entityDeedDocUrl = '';
  late final TextEditingController _shopActCtrl;
  String _shopActState = 'Rajasthan';
  String _shopActDocUrl = '';
  late final TextEditingController _tradeLicenseCtrl;
  late final TextEditingController _tradeLicenseExpiryCtrl;
  String _tradeLicenseDocUrl = '';
  bool _hygieneSigned = false;

  // Step 5: Optional India Bank Settlement & Owner KYC
  late final TextEditingController _accountHolderNameCtrl;
  String _bankAccountType = 'current';
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _accountNumberCtrl;
  late final TextEditingController _confirmAccountNumberCtrl;
  late final TextEditingController _ifscCodeCtrl;
  late final TextEditingController _upiIdCtrl;
  String _bankProofDocUrl = '';
  String _existingAccountLast4 = '';
  String _existingAccountMasked = '';

  late final TextEditingController _signatoryNameCtrl;
  late final TextEditingController _signatoryDesignationCtrl;
  String _kycIdType = 'aadhaar_masked';
  late final TextEditingController _kycIdNumberCtrl;
  String _existingKycMasked = '';
  String _kycIdFrontUrl = '';
  String _kycIdBackUrl = '';
  String _ownerSelfieUrl = '';
  Map<String, DocumentReviewState> _documentReviews = const {};
  bool _isReuploadMode = false;
  bool _isVerifiedLocked = false;
  bool _isRegistrationCompleted = false;
  bool get _restrictToDeclinedOnly => _isReuploadMode || _isVerifiedLocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final controller = Get.isRegistered<MerchantRegistrationController>()
        ? Get.find<MerchantRegistrationController>()
        : null;
    final status = controller?.status.value;
    final storage = Get.isRegistered<StorageService>()
        ? Get.find<StorageService>()
        : null;
    _draftStorageKey = storage == null ? null : _localDraftStorageKey(storage);
    final routeArg = Get.arguments;
    final int? requestedStep =
        widget.initialStep ??
        (routeArg is int
            ? routeArg
            : (routeArg is Map && routeArg['initialStep'] is int
                  ? routeArg['initialStep'] as int
                  : null));
    StudioOnboardingDetails? localDraft;
    var isResumingLocalDraft = false;
    String? localConfirmAccountNumber;
    if (storage != null) {
      final rawDraft = storage.readString(_draftStorageKey!);
      if (rawDraft != null) {
        try {
          final decoded = jsonDecode(rawDraft);
          if (decoded is Map) {
            final details = decoded['details'];
            if (details is Map) {
              localDraft = StudioOnboardingDetails.fromJson(
                Map<String, dynamic>.from(details),
              );
              isResumingLocalDraft = true;
            }
            final rawStep = decoded['currentStep'];
            if (rawStep is num) {
              _currentStep = rawStep
                  .toInt()
                  .clamp(0, _stepTitles.length - 1)
                  .toInt();
            }
            final form = decoded['form'];
            if (form is Map) {
              final confirm = form['confirmAccountNumber'];
              if (confirm is String) localConfirmAccountNumber = confirm;
            }
          }
        } catch (_) {
          // Ignore an unreadable draft and fall back to the server profile.
        }
      }
    }
    final serverDetails = status?.onboardingDetails;
    _documentReviews = serverDetails?.documentReviews ?? const {};
    _isVerifiedLocked = status?.isVerified == true;
    _isReuploadMode =
        (status?.hasDeclinedDocuments ?? false) ||
        _documentReviews.values.any((r) => r.isDeclined);
    _isRegistrationCompleted =
        status?.isVerified == true ||
        status?.isUnderReview == true ||
        (status != null && status.currentStep >= status.totalSteps) ||
        (serverDetails?.areAllMandatoryDetailsComplete ?? false) ||
        (storage?.readBool(
              MerchantRegistrationController.mandatoryDetailsCompleteStorageKey(
                storage,
              ),
            ) ??
            false);

    if (requestedStep != null) {
      _currentStep = requestedStep.clamp(0, _stepTitles.length - 1).toInt();
    } else if (_isReuploadMode) {
      _currentStep = _firstDeclinedStep() ?? _currentStep;
    }
    final existing = localDraft ?? serverDetails;

    final bp = existing?.businessProfile;
    final loc = existing?.location;
    final media = existing?.media;
    final comp = existing?.compliance;
    final bank = existing?.banking;
    final kyc = existing?.ownerKyc;

    final String initialStudioName;
    if (isResumingLocalDraft) {
      initialStudioName = bp?.studioName ?? '';
    } else if (bp != null && bp.studioName.trim().isNotEmpty) {
      initialStudioName = bp.studioName;
    } else if (status != null &&
        status.studioName.trim().isNotEmpty &&
        status.studioName != 'New Studio') {
      initialStudioName = status.studioName;
    } else {
      initialStudioName = '';
    }
    final String initialPhone;
    if (isResumingLocalDraft) {
      initialPhone = bp?.phoneNumber ?? '';
    } else if (bp != null && bp.phoneNumber.isNotEmpty) {
      initialPhone = bp.phoneNumber;
    } else {
      initialPhone = storage?.readString(AppConstants.keyUserPhone) ?? '';
    }
    final String initialCity;
    if (isResumingLocalDraft) {
      initialCity = loc?.city ?? '';
    } else if (loc != null && loc.city.isNotEmpty) {
      initialCity = loc.city;
    } else {
      initialCity = storage?.readString(AppConstants.keyUserLocation) ?? '';
    }

    _studioNameCtrl = TextEditingController(text: initialStudioName);
    _openingDateCtrl = TextEditingController(text: bp?.openingDate ?? '');
    _phoneCtrl = TextEditingController(text: initialPhone);
    _aboutCtrl = TextEditingController(text: bp?.about ?? '');
    if (bp != null) {
      _salonCategory = bp.salonCategory;
      _totalChairs = bp.totalChairs;
      _openingTime = bp.openingTime;
      _closingTime = bp.closingTime;
      _weeklyOffDays = List<String>.from(bp.weeklyOffDays);
      _amenities = List<String>.from(bp.amenities);
    }

    _addressLine1Ctrl = TextEditingController(text: loc?.addressLine1 ?? '');
    _localityCtrl = TextEditingController(text: loc?.locality ?? '');
    _landmarkCtrl = TextEditingController(text: loc?.landmark ?? '');
    _cityCtrl = TextEditingController(text: initialCity);
    _pincodeCtrl = TextEditingController(text: loc?.pincode ?? '');
    if (loc != null && loc.state.isNotEmpty) {
      _selectedState = loc.state;
    }
    _latitude = loc?.latitude;
    _longitude = loc?.longitude;

    if (media != null) {
      final serverMedia = serverDetails?.media;
      _primaryBannerUrl =
          _documentReviews['studio_cover']?.isApproved == true &&
              (serverMedia?.primaryBannerUrl.isNotEmpty ?? false)
          ? serverMedia!.primaryBannerUrl
          : media.primaryBannerUrl;
      _storefrontPhotoUrl =
          _documentReviews['studio_storefront']?.isApproved == true &&
              (serverMedia?.storefrontPhotoUrl.isNotEmpty ?? false)
          ? serverMedia!.storefrontPhotoUrl
          : media.storefrontPhotoUrl;
      _sliderImages = List<StudioSliderImage>.from(
        _restrictToDeclinedOnly &&
                (serverMedia?.sliderImages.isNotEmpty ?? false)
            ? serverMedia!.sliderImages.map((serverSlide) {
                final draftMatch = media.sliderImages.where(
                  (d) => d.id.isNotEmpty && d.id == serverSlide.id,
                );
                if (draftMatch.isNotEmpty &&
                    _documentReviews['slider:${serverSlide.id}']?.isDeclined ==
                        true) {
                  return serverSlide.copyWith(
                    imageUrl: draftMatch.first.imageUrl,
                  );
                }
                return serverSlide;
              })
            : media.sliderImages,
      );
    }

    _entityType = comp?.entityType ?? 'sole_proprietorship';
    _legalBusinessNameCtrl = TextEditingController(
      text: comp?.legalBusinessName ?? '',
    );
    _panCtrl = TextEditingController(text: comp?.panNumber ?? '');
    _panDocUrl =
        _documentReviews['pan_doc']?.isApproved == true &&
            (serverDetails?.compliance.panDocUrl.isNotEmpty ?? false)
        ? serverDetails!.compliance.panDocUrl
        : (comp?.panDocUrl ?? '');
    _isGstRegistered = comp?.isGstRegistered ?? false;
    _gstCtrl = TextEditingController(text: comp?.gstNumber ?? '');
    _gstDocUrl =
        _documentReviews['gst_doc']?.isApproved == true &&
            (serverDetails?.compliance.gstDocUrl.isNotEmpty ?? false)
        ? serverDetails!.compliance.gstDocUrl
        : (comp?.gstDocUrl ?? '');
    _udyamCtrl = TextEditingController(text: comp?.udyamNumber ?? '');
    _cinLlpinCtrl = TextEditingController(text: comp?.cinLlpin ?? '');
    _entityDeedDocUrl =
        _documentReviews['entity_deed_doc']?.isApproved == true &&
            (serverDetails?.compliance.entityDeedDocUrl.isNotEmpty ?? false)
        ? serverDetails!.compliance.entityDeedDocUrl
        : (comp?.entityDeedDocUrl ?? '');
    _shopActCtrl = TextEditingController(text: comp?.shopActNumber ?? '');
    _shopActState = (comp != null && comp.shopActState.isNotEmpty)
        ? comp.shopActState
        : _selectedState;
    _shopActDocUrl =
        _documentReviews['shop_act_doc']?.isApproved == true &&
            (serverDetails?.compliance.shopActDocUrl.isNotEmpty ?? false)
        ? serverDetails!.compliance.shopActDocUrl
        : (comp?.shopActDocUrl ?? '');
    _tradeLicenseCtrl = TextEditingController(
      text: comp?.tradeLicenseNumber ?? '',
    );
    _tradeLicenseExpiryCtrl = TextEditingController(
      text: comp?.tradeLicenseExpiry ?? '',
    );
    _tradeLicenseDocUrl =
        _documentReviews['trade_license_doc']?.isApproved == true &&
            (serverDetails?.compliance.tradeLicenseDocUrl.isNotEmpty ?? false)
        ? serverDetails!.compliance.tradeLicenseDocUrl
        : (comp?.tradeLicenseDocUrl ?? '');
    _hygieneSigned = comp?.hygieneSigned ?? false;

    final ownerName = storage?.readString(AppConstants.keyUserName) ?? '';
    final initialAccountHolderName = isResumingLocalDraft
        ? (bank?.accountHolderName ?? '')
        : (bank != null && bank.accountHolderName.isNotEmpty)
        ? bank.accountHolderName
        : ownerName;
    _accountHolderNameCtrl = TextEditingController(
      text: initialAccountHolderName,
    );
    _bankAccountType = bank?.accountType ?? 'current';
    _bankNameCtrl = TextEditingController(text: bank?.bankName ?? '');
    _accountNumberCtrl = TextEditingController(text: bank?.accountNumber ?? '');
    _confirmAccountNumberCtrl = TextEditingController(
      text: localConfirmAccountNumber ?? bank?.accountNumber ?? '',
    );
    _ifscCodeCtrl = TextEditingController(text: bank?.ifscCode ?? '');
    _upiIdCtrl = TextEditingController(text: bank?.upiId ?? '');
    _bankProofDocUrl =
        _documentReviews['bank_proof_doc']?.isApproved == true &&
            (serverDetails?.banking.bankProofDocUrl.isNotEmpty ?? false)
        ? serverDetails!.banking.bankProofDocUrl
        : (bank?.bankProofDocUrl ?? '');
    _existingAccountLast4 = bank?.accountLast4 ?? '';
    _existingAccountMasked = bank?.accountNumberMasked ?? '';

    final initialSignatoryName = isResumingLocalDraft
        ? (kyc?.signatoryName ?? '')
        : (kyc != null && kyc.signatoryName.isNotEmpty)
        ? kyc.signatoryName
        : ownerName;
    _signatoryNameCtrl = TextEditingController(text: initialSignatoryName);
    _signatoryDesignationCtrl = TextEditingController(
      text: kyc?.signatoryDesignation ?? 'Proprietor',
    );
    _kycIdType = kyc?.kycIdType ?? 'aadhaar_masked';
    _kycIdNumberCtrl = TextEditingController(text: kyc?.kycIdNumber ?? '');
    _existingKycMasked = kyc?.kycIdNumberMasked ?? '';
    _kycIdFrontUrl =
        _documentReviews['kyc_id_front']?.isApproved == true &&
            (serverDetails?.ownerKyc.kycIdFrontUrl.isNotEmpty ?? false)
        ? serverDetails!.ownerKyc.kycIdFrontUrl
        : (kyc?.kycIdFrontUrl ?? '');
    _kycIdBackUrl =
        _documentReviews['kyc_id_back']?.isApproved == true &&
            (serverDetails?.ownerKyc.kycIdBackUrl.isNotEmpty ?? false)
        ? serverDetails!.ownerKyc.kycIdBackUrl
        : (kyc?.kycIdBackUrl ?? '');
    _ownerSelfieUrl =
        _documentReviews['owner_selfie']?.isApproved == true &&
            (serverDetails?.ownerKyc.ownerSelfieUrl.isNotEmpty ?? false)
        ? serverDetails!.ownerKyc.ownerSelfieUrl
        : (kyc?.ownerSelfieUrl ?? '');

    for (final textController in _draftTextControllers) {
      textController.addListener(_scheduleDraftSave);
    }
  }

  List<TextEditingController> get _draftTextControllers => [
    _studioNameCtrl,
    _openingDateCtrl,
    _phoneCtrl,
    _aboutCtrl,
    _addressLine1Ctrl,
    _localityCtrl,
    _landmarkCtrl,
    _cityCtrl,
    _pincodeCtrl,
    _legalBusinessNameCtrl,
    _panCtrl,
    _gstCtrl,
    _udyamCtrl,
    _cinLlpinCtrl,
    _shopActCtrl,
    _tradeLicenseCtrl,
    _tradeLicenseExpiryCtrl,
    _accountHolderNameCtrl,
    _bankNameCtrl,
    _accountNumberCtrl,
    _confirmAccountNumberCtrl,
    _ifscCodeCtrl,
    _upiIdCtrl,
    _signatoryNameCtrl,
    _signatoryDesignationCtrl,
    _kycIdNumberCtrl,
  ];

  String _localDraftStorageKey(StorageService storage) =>
      MerchantRegistrationController.localDraftStorageKey(storage);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_persistLocalDraft());
    }
  }

  void _scheduleDraftSave() {
    if (_draftCleared) return;
    _draftSaveTimer?.cancel();
    _draftSaveTimer = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_persistLocalDraft()),
    );
  }

  Future<void> _persistLocalDraft() async {
    if (_draftCleared) return;
    _draftSaveTimer?.cancel();
    _draftSaveTimer = null;
    if (!Get.isRegistered<StorageService>()) return;

    final storage = Get.find<StorageService>();
    final encoded = jsonEncode({
      'currentStep': _currentStep,
      'details': _buildLocalDraftDetails(),
      'form': {'confirmAccountNumber': _confirmAccountNumberCtrl.text},
    });
    _draftSaveQueue = _draftSaveQueue
        .catchError((_) {})
        .then(
          (_) => storage.writeString(
            _draftStorageKey ?? _localDraftStorageKey(storage),
            encoded,
          ),
        );
    await _draftSaveQueue;
  }

  Map<String, dynamic> _buildLocalDraftDetails() {
    final details = _buildDetails();
    final payload = details.toRegistrationPayload(submitForVerification: false);
    final banking = Map<String, dynamic>.from(payload['banking'] as Map);
    banking['accountNumberMasked'] = details.banking.accountNumberMasked;
    banking['accountLast4'] = details.banking.accountLast4;
    payload['banking'] = banking;
    final ownerKyc = Map<String, dynamic>.from(payload['ownerKyc'] as Map);
    ownerKyc['kycIdNumberMasked'] = details.ownerKyc.kycIdNumberMasked;
    payload['ownerKyc'] = ownerKyc;
    return payload;
  }

  Future<void> _clearLocalDraft() async {
    _draftCleared = true;
    _draftSaveTimer?.cancel();
    _draftSaveTimer = null;
    await _draftSaveQueue.catchError((_) {});
    if (Get.isRegistered<StorageService>()) {
      await Get.find<StorageService>().remove(
        _draftStorageKey ?? _localDraftStorageKey(Get.find<StorageService>()),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _draftSaveTimer?.cancel();
    for (final textController in _draftTextControllers) {
      textController.removeListener(_scheduleDraftSave);
    }
    if (!_draftCleared) unawaited(_persistLocalDraft());
    _studioNameCtrl.dispose();
    _openingDateCtrl.dispose();
    _phoneCtrl.dispose();
    _aboutCtrl.dispose();
    _addressLine1Ctrl.dispose();
    _localityCtrl.dispose();
    _landmarkCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    _legalBusinessNameCtrl.dispose();
    _panCtrl.dispose();
    _gstCtrl.dispose();
    _udyamCtrl.dispose();
    _cinLlpinCtrl.dispose();
    _shopActCtrl.dispose();
    _tradeLicenseCtrl.dispose();
    _tradeLicenseExpiryCtrl.dispose();
    _accountHolderNameCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _confirmAccountNumberCtrl.dispose();
    _ifscCodeCtrl.dispose();
    _upiIdCtrl.dispose();
    _signatoryNameCtrl.dispose();
    _signatoryDesignationCtrl.dispose();
    _kycIdNumberCtrl.dispose();
    super.dispose();
  }

  StudioMediaPickerService _resolveMediaPicker() {
    if (widget.mediaPickerService != null) return widget.mediaPickerService!;
    if (Get.isRegistered<StudioMediaPickerService>()) {
      return Get.find<StudioMediaPickerService>();
    }
    return DefaultStudioMediaPickerService();
  }

  Future<String?> _uploadPickedMedia(
    PickedStudioMedia picked, {
    required String mediaRole,
  }) async {
    setState(() {
      _isUploadingLocal = true;
      _stepError = null;
    });
    String? resultUrl;
    if (Get.isRegistered<MerchantRegistrationController>()) {
      final controller = Get.find<MerchantRegistrationController>();
      resultUrl = await controller.uploadStudioMedia(
        media: picked,
        mediaRole: mediaRole,
      );
      if (resultUrl == null && mounted) {
        setState(() {
          _stepError = controller.errorMessage.value ?? 'Media upload failed.';
        });
      }
    } else {
      resultUrl = picked.toDataUrl();
    }
    if (mounted) {
      setState(() => _isUploadingLocal = false);
    }
    return resultUrl;
  }

  Future<void> _pickSingleAndAssign({
    required String mediaRole,
    required ValueChanged<String> onUploaded,
    bool useCamera = false,
  }) async {
    final picker = _resolveMediaPicker();
    final picked = useCamera
        ? await picker.pickSingleFromCamera()
        : await picker.pickSingleFromGallery();
    if (picked == null) return;
    final url = await _uploadPickedMedia(picked, mediaRole: mediaRole);
    if (url != null && mounted) {
      setState(() => onUploaded(url));
      _scheduleDraftSave();
    }
  }

  Future<void> _addSliderPhotosFromGallery() async {
    final picker = _resolveMediaPicker();
    final remaining = 10 - _sliderImages.length;
    if (remaining <= 0) return;

    final pickedList = await picker.pickMultipleFromGallery();
    if (pickedList.isEmpty) return;

    for (final picked in pickedList.take(remaining)) {
      final url = await _uploadPickedMedia(picked, mediaRole: 'slider');
      if (url != null && mounted) {
        setState(() {
          _sliderImages.add(
            StudioSliderImage(imageUrl: url, sortOrder: _sliderImages.length),
          );
        });
        _scheduleDraftSave();
      }
    }
  }

  Future<void> _addSliderPhotoFromCamera() async {
    if (_sliderImages.length >= 10) return;
    await _pickSingleAndAssign(
      mediaRole: 'slider',
      useCamera: true,
      onUploaded: (url) {
        _sliderImages.add(
          StudioSliderImage(imageUrl: url, sortOrder: _sliderImages.length),
        );
      },
    );
  }

  Future<void> _pickDate({
    required TextEditingController controller,
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime initialDate,
  }) async {
    final existing = DateTime.tryParse(controller.text.trim());
    final picked = await showDatePicker(
      context: context,
      initialDate: existing ?? initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null && mounted) {
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      setState(() {
        controller.text = '${picked.year}-$mm-$dd';
      });
    }
  }

  Future<void> _pickTime({
    required String currentLabel,
    required ValueChanged<String> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 30),
    );
    if (picked != null && mounted) {
      final hour12 = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final minute = picked.minute.toString().padLeft(2, '0');
      final suffix = picked.period == DayPeriod.am ? 'AM' : 'PM';
      setState(() {
        onSelected('${hour12.toString().padLeft(2, '0')}:$minute $suffix');
      });
      _scheduleDraftSave();
    }
  }

  Future<void> _detectGpsLocation() async {
    setState(() {
      _isDetectingLocation = true;
      _stepError = null;
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _stepError = 'Enable device GPS/location services to pin your salon.';
        });
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _stepError =
              'Location permission denied. Enter address and PIN manually.';
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _latitude = pos.latitude;
      _longitude = pos.longitude;
      final placemarks = await Geocoding().placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        if ((p.street ?? '').trim().isNotEmpty &&
            _addressLine1Ctrl.text.trim().isEmpty) {
          _addressLine1Ctrl.text = p.street!.trim();
        }
        if ((p.subLocality ?? '').trim().isNotEmpty) {
          _localityCtrl.text = p.subLocality!.trim();
        }
        if ((p.locality ?? '').trim().isNotEmpty) {
          _cityCtrl.text = p.locality!.trim();
        }
        if ((p.postalCode ?? '').trim().isNotEmpty &&
            IndianBusinessValidators.validatePincode(p.postalCode) == null) {
          _pincodeCtrl.text = p.postalCode!.trim();
        }
        final adminArea = (p.administrativeArea ?? '').trim();
        if (IndianBusinessValidators.indianStates.contains(adminArea)) {
          _selectedState = adminArea;
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _stepError = 'Unable to detect GPS coordinates right now. Fill address manually.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isDetectingLocation = false);
        _scheduleDraftSave();
      }
    }
  }

  Future<void> _openPlacesAddressSearch() async {
    if (!Get.isRegistered<GooglePlacesService>()) return;
    final placesService = Get.find<GooglePlacesService>();
    final bias =
        CurrentLocationService.areValidCoordinates(_latitude, _longitude)
        ? LocationCoordinates(latitude: _latitude!, longitude: _longitude!)
        : (Get.isRegistered<CurrentLocationService>()
              ? Get.find<CurrentLocationService>().rememberedCoordinates
              : null);

    final selected = await showPlacesAddressSearchSheet(
      context,
      placesService: placesService,
      biasCoordinates: bias,
    );
    if (selected == null || !mounted) return;

    final addr = selected.details.address;
    final title = selected.suggestion.title.trim();
    setState(() {
      _latitude = selected.details.coordinates.latitude;
      _longitude = selected.details.coordinates.longitude;
      if (addr.addressLine1.isNotEmpty) {
        _addressLine1Ctrl.text = addr.addressLine1;
      } else if (_addressLine1Ctrl.text.trim().isEmpty && title.isNotEmpty) {
        _addressLine1Ctrl.text = title;
      }
      if (addr.locality.isNotEmpty) {
        _localityCtrl.text = addr.locality;
      } else if (_localityCtrl.text.trim().isEmpty &&
          title.isNotEmpty &&
          title.toLowerCase() != addr.city.toLowerCase()) {
        _localityCtrl.text = title;
      }
      if (addr.city.isNotEmpty) {
        _cityCtrl.text = addr.city;
      }
      if (addr.pincode.isNotEmpty &&
          IndianBusinessValidators.validatePincode(addr.pincode) == null) {
        _pincodeCtrl.text = addr.pincode;
      }
      final matchedState = _matchIndianState(addr.state);
      if (matchedState != null) {
        _selectedState = matchedState;
        _shopActState = matchedState;
      }
      _stepError = null;
    });
    _scheduleDraftSave();
  }

  static String? _matchIndianState(String rawState) {
    final normalized = rawState.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    const aliases = <String, String>{
      'national capital territory of delhi': 'Delhi',
      'nct of delhi': 'Delhi',
      'new delhi': 'Delhi',
      'jammu and kashmir': 'Jammu & Kashmir',
      'orissa': 'Odisha',
      'pondicherry': 'Puducherry',
      'uttaranchal': 'Uttarakhand',
    };
    final aliased = aliases[normalized];
    if (aliased != null &&
        IndianBusinessValidators.indianStates.contains(aliased)) {
      return aliased;
    }

    for (final state in IndianBusinessValidators.indianStates) {
      if (state.toLowerCase() == normalized) {
        return state;
      }
    }
    return null;
  }

  bool _isDocKeyLocked(String docKey) {
    final review = _documentReviews[docKey];
    if (review?.isApproved == true) return true;
    if (_restrictToDeclinedOnly && review?.isDeclined != true) return true;
    return false;
  }

  int _stepForDocKey(String docKey) {
    if (docKey == 'studio_cover' ||
        docKey == 'studio_storefront' ||
        docKey.startsWith('slider:')) {
      return 2;
    }
    if (const [
      'bank_proof_doc',
      'kyc_id_front',
      'kyc_id_back',
      'owner_selfie',
    ].contains(docKey)) {
      return 4;
    }
    return 3;
  }

  int? _firstDeclinedStep() {
    final declined = _documentReviews.values.where((r) => r.isDeclined);
    if (declined.isEmpty) return null;
    var minStep = 4;
    for (final item in declined) {
      final step = _stepForDocKey(item.documentKey);
      if (step < minStep) minStep = step;
    }
    return minStep;
  }

  String _currentUrlForDocKey(String docKey) {
    if (docKey == 'studio_cover') return _primaryBannerUrl;
    if (docKey == 'studio_storefront') return _storefrontPhotoUrl;
    if (docKey.startsWith('slider:')) {
      final targetId = docKey.substring(7);
      final hit = _sliderImages.where((s) => s.id == targetId);
      return hit.isNotEmpty ? hit.first.imageUrl : '';
    }
    return switch (docKey) {
      'pan_doc' => _panDocUrl,
      'gst_doc' => _gstDocUrl,
      'entity_deed_doc' => _entityDeedDocUrl,
      'shop_act_doc' => _shopActDocUrl,
      'trade_license_doc' => _tradeLicenseDocUrl,
      'bank_proof_doc' => _bankProofDocUrl,
      'kyc_id_front' => _kycIdFrontUrl,
      'kyc_id_back' => _kycIdBackUrl,
      'owner_selfie' => _ownerSelfieUrl,
      _ => '',
    };
  }

  Future<void> _replaceDeclinedSliderAt(int index) async {
    if (index < 0 || index >= _sliderImages.length) return;
    final slide = _sliderImages[index];
    final key = slide.id.isNotEmpty ? 'slider:${slide.id}' : '';
    if (key.isNotEmpty && _isDocKeyLocked(key)) return;
    await _pickSingleAndAssign(
      mediaRole: 'slider',
      onUploaded: (url) {
        _sliderImages[index] = _sliderImages[index].copyWith(imageUrl: url);
      },
    );
  }

  void _assignDocUrl(String docType, String url) {
    if (_isDocKeyLocked(docType)) return;
    switch (docType) {
      case 'pan_doc':
        _panDocUrl = url;
      case 'gst_doc':
        _gstDocUrl = url;
      case 'entity_deed_doc':
        _entityDeedDocUrl = url;
      case 'shop_act_doc':
        _shopActDocUrl = url;
      case 'trade_license_doc':
        _tradeLicenseDocUrl = url;
      case 'bank_proof_doc':
        _bankProofDocUrl = url;
      case 'kyc_id_front':
        _kycIdFrontUrl = url;
      case 'kyc_id_back':
        _kycIdBackUrl = url;
      case 'owner_selfie':
        _ownerSelfieUrl = url;
    }
    _scheduleDraftSave();
  }

  String? _validateStep(int step) {
    switch (step) {
      case 0:
        if (!(_formKey.currentState?.validate() ?? false)) {
          return 'Please complete all required Salon Business details.';
        }
        return null;
      case 1:
        if (!(_formKey.currentState?.validate() ?? false)) {
          return 'Please complete the Indian salon address and 6-digit PIN code.';
        }
        return null;
      case 2:
        if (_primaryBannerUrl.trim().isEmpty) {
          return 'Primary cover banner photo is mandatory.';
        }
        if (_sliderImages.length < StudioBannerMedia.minMandatorySliderPhotos) {
          return 'Please upload at least ${StudioBannerMedia.minMandatorySliderPhotos} salon banner slider photos.';
        }
        if (_storefrontPhotoUrl.trim().isEmpty) {
          return 'Storefront exterior signboard photo is mandatory.';
        }
        return null;
      case 4:
      case 3:
        // Tax, licenses, banking, and KYC can be added after registration.
        return null;
      default:
        return null;
    }
  }

  /// Cross-checks required business, location, and photo steps before submission.
  int? _findFirstIncompleteStepForSubmission() {
    if (_studioNameCtrl.text.trim().isEmpty ||
        IndianBusinessValidators.validateOpeningDate(_openingDateCtrl.text) !=
            null ||
        IndianBusinessValidators.validateIndianPhone(_phoneCtrl.text) != null) {
      return 0;
    }
    if (_addressLine1Ctrl.text.trim().isEmpty ||
        _localityCtrl.text.trim().isEmpty ||
        _cityCtrl.text.trim().isEmpty ||
        IndianBusinessValidators.validatePincode(_pincodeCtrl.text) != null) {
      return 1;
    }
    if (_primaryBannerUrl.trim().isEmpty ||
        _storefrontPhotoUrl.trim().isEmpty ||
        _sliderImages.length < StudioBannerMedia.minMandatorySliderPhotos) {
      return 2;
    }
    return null;
  }

  StudioOnboardingDetails _buildDetails() {
    return StudioOnboardingDetails(
      businessProfile: StudioBusinessProfile(
        studioName: _studioNameCtrl.text.trim(),
        salonCategory: _salonCategory,
        openingDate: _openingDateCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        totalChairs: _totalChairs,
        openingTime: _openingTime,
        closingTime: _closingTime,
        weeklyOffDays: _weeklyOffDays,
        amenities: _amenities,
        about: _aboutCtrl.text.trim(),
      ),
      location: StudioLocationDetails(
        addressLine1: _addressLine1Ctrl.text.trim(),
        locality: _localityCtrl.text.trim(),
        landmark: _landmarkCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _selectedState,
        pincode: _pincodeCtrl.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
      ),
      media: StudioBannerMedia(
        primaryBannerUrl: _primaryBannerUrl.trim(),
        storefrontPhotoUrl: _storefrontPhotoUrl.trim(),
        sliderImages: _sliderImages,
        photosUploaded:
            _primaryBannerUrl.trim().isNotEmpty &&
            _storefrontPhotoUrl.trim().isNotEmpty &&
            _sliderImages.length >= StudioBannerMedia.minMandatorySliderPhotos,
      ),
      compliance: IndianBusinessCompliance(
        entityType: _entityType,
        legalBusinessName: _legalBusinessNameCtrl.text.trim(),
        panNumber: _panCtrl.text.trim().toUpperCase(),
        panDocUrl: _panDocUrl,
        isGstRegistered: _isGstRegistered,
        gstNumber: _gstCtrl.text.trim().toUpperCase(),
        gstDocUrl: _gstDocUrl,
        udyamNumber: _udyamCtrl.text.trim().toUpperCase(),
        cinLlpin: _cinLlpinCtrl.text.trim().toUpperCase(),
        entityDeedDocUrl: _entityDeedDocUrl,
        shopActNumber: _shopActCtrl.text.trim(),
        shopActState: _shopActState,
        shopActDocUrl: _shopActDocUrl,
        tradeLicenseNumber: _tradeLicenseCtrl.text.trim(),
        tradeLicenseExpiry: _tradeLicenseExpiryCtrl.text.trim(),
        tradeLicenseDocUrl: _tradeLicenseDocUrl,
        hygieneSigned: _hygieneSigned,
      ),
      banking: IndianBankSettlementDetails(
        accountHolderName: _accountHolderNameCtrl.text.trim(),
        accountType: _bankAccountType,
        accountNumber: _accountNumberCtrl.text.trim(),
        accountNumberMasked: _existingAccountMasked,
        accountLast4: _existingAccountLast4,
        bankName: _bankNameCtrl.text.trim(),
        ifscCode: _ifscCodeCtrl.text.trim().toUpperCase(),
        upiId: _upiIdCtrl.text.trim(),
        bankProofDocUrl: _bankProofDocUrl,
      ),
      ownerKyc: OwnerIdentityKyc(
        signatoryName: _signatoryNameCtrl.text.trim(),
        signatoryDesignation: _signatoryDesignationCtrl.text.trim(),
        kycIdType: _kycIdType,
        kycIdNumber: _kycIdNumberCtrl.text.trim(),
        kycIdNumberMasked: _existingKycMasked,
        kycIdFrontUrl: _kycIdFrontUrl,
        kycIdBackUrl: _kycIdBackUrl,
        ownerSelfieUrl: _ownerSelfieUrl,
      ),
    );
  }

  Future<void> _onNextStep() async {
    await _persistLocalDraft();
    if (!mounted) return;
    final err = _validateStep(_currentStep);
    if (err != null) {
      setState(() => _stepError = err);
      return;
    }
    setState(() {
      _stepError = null;
      if (_currentStep < _stepTitles.length - 1) {
        _currentStep++;
      }
    });
    await _persistLocalDraft();
  }

  Future<void> _submit({required bool submitForVerification}) async {
    await _persistLocalDraft();
    if (!mounted) return;
    if (submitForVerification) {
      final currentErr = _validateStep(_currentStep);
      if (currentErr != null) {
        setState(() => _stepError = currentErr);
        return;
      }
      final incompleteStep = _findFirstIncompleteStepForSubmission();
      if (incompleteStep != null) {
        setState(() {
          _currentStep = incompleteStep;
          _stepError =
              'Please complete Step ${incompleteStep + 1} (${_stepTitles[incompleteStep]}) before submitting.';
        });
        _scheduleDraftSave();
        return;
      }
      if (_isReuploadMode) {
        for (final review in _documentReviews.values.where(
          (r) => r.isDeclined,
        )) {
          final currentUrl = _currentUrlForDocKey(review.documentKey).trim();
          if (currentUrl.isEmpty || currentUrl == review.currentUrl.trim()) {
            final targetStep = _stepForDocKey(review.documentKey);
            final label = review.label.isNotEmpty
                ? review.label
                : review.documentKey;
            setState(() {
              _currentStep = targetStep;
              _stepError =
                  'Please re-upload the declined item "$label" before submitting.';
            });
            _scheduleDraftSave();
            return;
          }
        }
      }
    } else if (_studioNameCtrl.text.trim().isEmpty) {
      setState(() {
        _currentStep = 0;
        _stepError = 'Enter at least your Salon / Brand Name to save a draft.';
      });
      _scheduleDraftSave();
      return;
    }

    setState(() => _stepError = null);
    final details = _buildDetails();
    if (Get.isRegistered<MerchantRegistrationController>()) {
      final controller = Get.find<MerchantRegistrationController>();
      final ok = await controller.submitFullOnboarding(
        details,
        submitForVerification: submitForVerification,
      );
      if (!mounted) return;
      if (ok) {
        final successMessage = submitForVerification
            ? (_isRegistrationCompleted && !_isReuploadMode
                  ? 'Salon profile details updated.'
                  : 'Salon registration submitted. Tax and payout details can be added later.')
            : 'Studio onboarding draft saved.';
        if (submitForVerification) {
          await _clearLocalDraft();
          if (!mounted) return;
          Navigator.of(context).pop();
        }
        AppToast.success(successMessage);
      } else {
        final message =
            controller.errorMessage.value ?? 'Unable to save studio details.';
        AppToast.error(message);
        setState(() {
          _stepError = message;
        });
      }
    } else {
      Get.back<void>();
    }
  }

  String get _primaryButtonLabel {
    if (_currentStep != _stepTitles.length - 1) return 'Continue';
    if (_isReuploadMode) return 'Submit Re-uploads';
    if (_isRegistrationCompleted) return 'Update';
    return 'Complete Registration';
  }

  Widget _buildActiveStepBody() {
    return switch (_currentStep) {
      0 => ShopSetupStepBusiness(
        studioNameCtrl: _studioNameCtrl,
        openingDateCtrl: _openingDateCtrl,
        phoneCtrl: _phoneCtrl,
        aboutCtrl: _aboutCtrl,
        salonCategory: _salonCategory,
        totalChairs: _totalChairs,
        openingTime: _openingTime,
        closingTime: _closingTime,
        weeklyOffDays: _weeklyOffDays,
        amenities: _amenities,
        onCategoryChanged: (val) {
          setState(() => _salonCategory = val);
          _scheduleDraftSave();
        },
        onPickOpeningDate: () => _pickDate(
          controller: _openingDateCtrl,
          firstDate: DateTime(1950),
          lastDate: DateTime.now().add(const Duration(days: 90)),
          initialDate: DateTime.now(),
        ),
        onChairsChanged: (count) {
          setState(() => _totalChairs = count);
          _scheduleDraftSave();
        },
        onPickOpeningTime: () => _pickTime(
          currentLabel: _openingTime,
          onSelected: (val) => _openingTime = val,
        ),
        onPickClosingTime: () => _pickTime(
          currentLabel: _closingTime,
          onSelected: (val) => _closingTime = val,
        ),
        onToggleWeekOff: (day) => setState(() {
          if (_weeklyOffDays.contains(day)) {
            _weeklyOffDays.remove(day);
          } else {
            _weeklyOffDays.add(day);
          }
          _scheduleDraftSave();
        }),
        onToggleAmenity: (item) => setState(() {
          if (_amenities.contains(item)) {
            _amenities.remove(item);
          } else {
            _amenities.add(item);
          }
          _scheduleDraftSave();
        }),
      ),
      1 => ShopSetupStepLocation(
        addressLine1Ctrl: _addressLine1Ctrl,
        localityCtrl: _localityCtrl,
        landmarkCtrl: _landmarkCtrl,
        cityCtrl: _cityCtrl,
        pincodeCtrl: _pincodeCtrl,
        selectedState: _selectedState,
        latitude: _latitude,
        longitude: _longitude,
        isDetectingLocation: _isDetectingLocation,
        onStateChanged: (val) {
          if (val != null) {
            setState(() {
              _selectedState = val;
              _shopActState = val;
            });
            _scheduleDraftSave();
          }
        },
        onDetectLocation: _detectGpsLocation,
        onSearchAddress: Get.isRegistered<GooglePlacesService>()
            ? _openPlacesAddressSearch
            : null,
      ),
      2 => ShopSetupStepMedia(
        primaryBannerUrl: _primaryBannerUrl,
        storefrontPhotoUrl: _storefrontPhotoUrl,
        sliderImages: _sliderImages,
        isUploading: _isUploadingLocal,
        primaryBannerReview: _documentReviews['studio_cover'],
        storefrontReview: _documentReviews['studio_storefront'],
        documentReviews: _documentReviews,
        restrictToDeclinedOnly: _restrictToDeclinedOnly,
        onPickPrimaryBanner: () {
          if (_isDocKeyLocked('studio_cover')) return;
          _pickSingleAndAssign(
            mediaRole: 'cover',
            onUploaded: (url) => _primaryBannerUrl = url,
          );
        },
        onPickStorefrontPhoto: () {
          if (_isDocKeyLocked('studio_storefront')) return;
          _pickSingleAndAssign(
            mediaRole: 'storefront',
            onUploaded: (url) => _storefrontPhotoUrl = url,
          );
        },
        onAddSliderFromGallery: _addSliderPhotosFromGallery,
        onAddSliderFromCamera: _addSliderPhotoFromCamera,
        onReplaceSliderAt: _replaceDeclinedSliderAt,
        onRemoveSliderAt: (index) {
          final slide = _sliderImages[index];
          final key = slide.id.isNotEmpty ? 'slider:${slide.id}' : '';
          if (_restrictToDeclinedOnly ||
              (key.isNotEmpty && _isDocKeyLocked(key))) {
            return;
          }
          setState(() => _sliderImages.removeAt(index));
          _scheduleDraftSave();
        },
        onMoveSlider: (oldIndex, newIndex) {
          if (_restrictToDeclinedOnly) return;
          setState(() {
            final item = _sliderImages.removeAt(oldIndex);
            _sliderImages.insert(newIndex, item);
            _scheduleDraftSave();
          });
        },
        onSliderCategoryChanged: (index, tag) {
          final slide = _sliderImages[index];
          final key = slide.id.isNotEmpty ? 'slider:${slide.id}' : '';
          if (_restrictToDeclinedOnly ||
              (key.isNotEmpty && _isDocKeyLocked(key))) {
            return;
          }
          setState(() {
            _sliderImages[index] = _sliderImages[index].copyWith(
              categoryTag: tag,
              clearCategoryTag: tag == null,
            );
            _scheduleDraftSave();
          });
        },
      ),
      3 => ShopSetupStepCompliance(
        entityType: _entityType,
        legalBusinessNameCtrl: _legalBusinessNameCtrl,
        panCtrl: _panCtrl,
        panDocUrl: _panDocUrl,
        isGstRegistered: _isGstRegistered,
        gstCtrl: _gstCtrl,
        gstDocUrl: _gstDocUrl,
        udyamCtrl: _udyamCtrl,
        cinLlpinCtrl: _cinLlpinCtrl,
        entityDeedDocUrl: _entityDeedDocUrl,
        shopActCtrl: _shopActCtrl,
        shopActState: _shopActState,
        shopActDocUrl: _shopActDocUrl,
        tradeLicenseCtrl: _tradeLicenseCtrl,
        tradeLicenseExpiryCtrl: _tradeLicenseExpiryCtrl,
        tradeLicenseDocUrl: _tradeLicenseDocUrl,
        hygieneSigned: _hygieneSigned,
        isUploading: _isUploadingLocal,
        documentReviews: _documentReviews,
        restrictToDeclinedOnly: _restrictToDeclinedOnly,
        onEntityTypeChanged: (val) {
          if (val != null) {
            setState(() => _entityType = val);
            _scheduleDraftSave();
          }
        },
        onGstRegisteredChanged: (val) {
          setState(() => _isGstRegistered = val);
          _scheduleDraftSave();
        },
        onShopActStateChanged: (val) {
          if (val != null) {
            setState(() => _shopActState = val);
            _scheduleDraftSave();
          }
        },
        onPickTradeLicenseExpiry: () => _pickDate(
          controller: _tradeLicenseExpiryCtrl,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 3650)),
          initialDate: DateTime.now().add(const Duration(days: 365)),
        ),
        onHygieneChanged: (val) {
          setState(() => _hygieneSigned = val);
          _scheduleDraftSave();
        },
        onUploadDoc: (docType) {
          if (_isDocKeyLocked(docType)) return;
          _pickSingleAndAssign(
            mediaRole: 'kyc_doc',
            onUploaded: (url) => _assignDocUrl(docType, url),
          );
        },
        onClearDoc: (docType) {
          if (_isDocKeyLocked(docType)) return;
          setState(() => _assignDocUrl(docType, ''));
        },
      ),
      _ => ShopSetupStepBankingKyc(
        accountHolderNameCtrl: _accountHolderNameCtrl,
        bankAccountType: _bankAccountType,
        bankNameCtrl: _bankNameCtrl,
        accountNumberCtrl: _accountNumberCtrl,
        confirmAccountNumberCtrl: _confirmAccountNumberCtrl,
        ifscCodeCtrl: _ifscCodeCtrl,
        upiIdCtrl: _upiIdCtrl,
        bankProofDocUrl: _bankProofDocUrl,
        existingAccountLast4: _existingAccountLast4,
        signatoryNameCtrl: _signatoryNameCtrl,
        signatoryDesignationCtrl: _signatoryDesignationCtrl,
        kycIdType: _kycIdType,
        kycIdNumberCtrl: _kycIdNumberCtrl,
        existingKycMasked: _existingKycMasked,
        kycIdFrontUrl: _kycIdFrontUrl,
        kycIdBackUrl: _kycIdBackUrl,
        ownerSelfieUrl: _ownerSelfieUrl,
        isUploading: _isUploadingLocal,
        documentReviews: _documentReviews,
        restrictToDeclinedOnly: _restrictToDeclinedOnly,
        onAccountTypeChanged: (val) {
          setState(() => _bankAccountType = val);
          _scheduleDraftSave();
        },
        onKycIdTypeChanged: (val) {
          if (val != null) {
            setState(() => _kycIdType = val);
            _scheduleDraftSave();
          }
        },
        onUploadDoc: (docType) {
          if (_isDocKeyLocked(docType)) return;
          _pickSingleAndAssign(
            mediaRole: 'kyc_doc',
            useCamera: docType == 'owner_selfie',
            onUploaded: (url) => _assignDocUrl(docType, url),
          );
        },
        onClearDoc: (docType) {
          if (_isDocKeyLocked(docType)) return;
          setState(() => _assignDocUrl(docType, ''));
        },
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MerchantRegistrationController>()
        ? Get.find<MerchantRegistrationController>()
        : null;

    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Studio & KYC Setup'),
        actions: [
          TextButton(
            onPressed: _isUploadingLocal
                ? null
                : () => _submit(submitForVerification: false),
            child: const Text('Save Draft'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_stepTitles.length, (index) {
                  final selected = index == _currentStep;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index < _stepTitles.length - 1 ? 8.w : 0,
                    ),
                    child: ChoiceChip(
                      label: Text(_stepTitles[index]),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _stepError = null;
                          _currentStep = index;
                        });
                        _scheduleDraftSave();
                      },
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 24.h),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _stepError != null
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildActiveStepBody(),
                      if (_stepError != null) ...[
                        SizedBox(height: 14.h),
                        Container(
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: AppColorConstants.error.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(color: AppColorConstants.error),
                          ),
                          child: Text(
                            _stepError!,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColorConstants.error,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 14.h),
              decoration: const BoxDecoration(
                color: AppColorConstants.surface,
                border: Border(
                  top: BorderSide(color: AppColorConstants.border),
                ),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isUploadingLocal
                            ? null
                            : () {
                                setState(() {
                                  _stepError = null;
                                  _currentStep--;
                                });
                                _scheduleDraftSave();
                              },
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size.fromHeight(50.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26.r),
                          ),
                        ),
                        child: const Text('Previous'),
                      ),
                    ),
                    SizedBox(width: 12.w),
                  ],
                  Expanded(
                    flex: 2,
                    child: controller != null
                        ? Obx(() {
                            final busy =
                                controller.isLoading.value ||
                                controller.isUploadingMedia.value ||
                                _isUploadingLocal;
                            final isLast =
                                _currentStep == _stepTitles.length - 1;
                            return ElevatedButton(
                              onPressed: busy
                                  ? null
                                  : (isLast
                                        ? () => _submit(
                                            submitForVerification: true,
                                          )
                                        : _onNextStep),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColorConstants.primary,
                                foregroundColor: AppColorConstants.white,
                                minimumSize: Size.fromHeight(50.h),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26.r),
                                ),
                              ),
                              child: Text(_primaryButtonLabel),
                            );
                          })
                        : ElevatedButton(
                            onPressed: _currentStep == _stepTitles.length - 1
                                ? () => _submit(submitForVerification: true)
                                : _onNextStep,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColorConstants.primary,
                              foregroundColor: AppColorConstants.white,
                              minimumSize: Size.fromHeight(50.h),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26.r),
                              ),
                            ),
                            child: Text(_primaryButtonLabel),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
