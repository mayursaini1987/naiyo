import 'package:naiyo/core/network/json_parsers.dart';

/// Per-document or per-photo review outcome returned by the backend verification workflow.
class DocumentReviewState {
  const DocumentReviewState({
    required this.documentKey,
    this.label = '',
    this.status = 'pending',
    this.reasonCode = '',
    this.reason = '',
    this.note = '',
    this.locked = false,
    this.currentUrl = '',
    this.versionNumber = 1,
  });

  final String documentKey;
  final String label;
  final String status;
  final String reasonCode;
  final String reason;
  final String note;
  final bool locked;
  final String currentUrl;
  final int versionNumber;

  bool get isApproved => status == 'approved' || locked;
  bool get isDeclined => status == 'declined';
  bool get isPending => !isApproved && !isDeclined;

  String get reasonSummary {
    final base = reason.trim().isNotEmpty ? reason.trim() : 'Re-upload requested';
    final extra = note.trim();
    return extra.isNotEmpty ? '$base — $extra' : base;
  }

  factory DocumentReviewState.fromJson(
    Map<String, dynamic> json, {
    String fallbackKey = '',
  }) {
    final status = parseJsonString(
      json['status'] ?? json['reviewStatus'],
      'pending',
    ).toLowerCase();
    final key = parseJsonString(
      json['documentKey'] ?? json['key'],
      fallbackKey,
    );
    return DocumentReviewState(
      documentKey: key,
      label: parseJsonString(json['label'] ?? json['documentLabel'], key),
      status: status,
      reasonCode: parseJsonString(json['reasonCode']),
      reason: parseJsonString(json['reason'] ?? json['reasonLabel']),
      note: parseJsonString(json['note'] ?? json['reviewNote']),
      locked: parseJsonBool(json['locked']) || status == 'approved',
      currentUrl: parseJsonString(json['currentUrl'] ?? json['documentUrl']),
      versionNumber: parseJsonInt(json['versionNumber'], 1),
    );
  }

  Map<String, dynamic> toJson() => {
    'documentKey': documentKey,
    'label': label,
    'status': status,
    'reasonCode': reasonCode,
    'reason': reason,
    'note': note,
    'locked': locked,
    'currentUrl': currentUrl,
    'versionNumber': versionNumber,
  };
}

/// Single slide in the mandatory salon banner carousel.
class StudioSliderImage {
  const StudioSliderImage({
    this.id = '',
    required this.imageUrl,
    this.categoryTag,
    this.sortOrder = 0,
    this.documentKey = '',
    this.reviewStatus = 'pending',
    this.rejectionReason = '',
    this.reviewNote = '',
    this.locked = false,
  });

  final String id;
  final String imageUrl;
  final String? categoryTag;
  final int sortOrder;
  final String documentKey;
  final String reviewStatus;
  final String rejectionReason;
  final String reviewNote;
  final bool locked;

  factory StudioSliderImage.fromJson(Map<String, dynamic> json) {
    final tag = parseJsonString(json['categoryTag'] ?? json['category_tag']);
    final id = parseJsonString(json['id']);
    final reviewStatus = parseJsonString(
      json['reviewStatus'] ?? json['review_status'],
      'pending',
    ).toLowerCase();
    return StudioSliderImage(
      id: id,
      imageUrl: parseJsonString(json['imageUrl'] ?? json['image_url']),
      categoryTag: tag.isNotEmpty ? tag : null,
      sortOrder: parseJsonInt(json['sortOrder'] ?? json['sort_order']),
      documentKey: parseJsonString(
        json['documentKey'],
        id.isNotEmpty ? 'slider:$id' : '',
      ),
      reviewStatus: reviewStatus,
      rejectionReason: parseJsonString(json['rejectionReason']),
      reviewNote: parseJsonString(json['reviewNote']),
      locked: parseJsonBool(json['locked']) || reviewStatus == 'approved',
    );
  }

  Map<String, dynamic> toJson(int index) => {
    if (id.isNotEmpty) 'id': id,
    'imageUrl': imageUrl,
    if (categoryTag != null && categoryTag!.isNotEmpty)
      'categoryTag': categoryTag,
    'sortOrder': index,
  };

  StudioSliderImage copyWith({
    String? id,
    String? imageUrl,
    String? categoryTag,
    bool clearCategoryTag = false,
    int? sortOrder,
    String? documentKey,
    String? reviewStatus,
    String? rejectionReason,
    String? reviewNote,
    bool? locked,
  }) {
    return StudioSliderImage(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryTag: clearCategoryTag ? null : (categoryTag ?? this.categoryTag),
      sortOrder: sortOrder ?? this.sortOrder,
      documentKey: documentKey ?? this.documentKey,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      reviewNote: reviewNote ?? this.reviewNote,
      locked: locked ?? this.locked,
    );
  }
}

/// Core salon business profile (distinct from the owner's personal profile).
class StudioBusinessProfile {
  const StudioBusinessProfile({
    this.studioName = '',
    this.salonCategory = 'Unisex Studio',
    this.openingDate = '',
    this.phoneNumber = '',
    this.totalChairs = 2,
    this.openingTime = '09:30 AM',
    this.closingTime = '09:30 PM',
    this.weeklyOffDays = const [],
    this.amenities = const ['AC', 'UPI/Card'],
    this.about = '',
  });

  final String studioName;
  final String salonCategory;
  final String openingDate;
  final String phoneNumber;
  final int totalChairs;
  final String openingTime;
  final String closingTime;
  final List<String> weeklyOffDays;
  final List<String> amenities;
  final String about;

  factory StudioBusinessProfile.fromJson(Map<String, dynamic> json) {
    return StudioBusinessProfile(
      studioName: parseJsonString(json['studioName'] ?? json['name']),
      salonCategory: parseJsonString(
        json['salonCategory'] ?? json['salon_category'],
        'Unisex Studio',
      ),
      openingDate: parseJsonString(
        json['openingDate'] ?? json['opening_date'],
      ),
      phoneNumber: parseJsonString(
        json['phoneNumber'] ?? json['studio_phone'],
      ),
      totalChairs: parseJsonInt(json['totalChairs'] ?? json['total_chairs'], 2),
      openingTime: parseJsonString(
        json['openingTime'] ?? json['opening_time'],
        '09:30 AM',
      ),
      closingTime: parseJsonString(
        json['closingTime'] ?? json['closing_time'],
        '09:30 PM',
      ),
      weeklyOffDays: (json['weeklyOffDays'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      amenities: (json['amenities'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      about: parseJsonString(json['about']),
    );
  }

  Map<String, dynamic> toJson() => {
    'studioName': studioName.trim(),
    'salonCategory': salonCategory,
    'openingDate': openingDate.trim(),
    'phoneNumber': phoneNumber.trim(),
    'totalChairs': totalChairs,
    'openingTime': openingTime.trim(),
    'closingTime': closingTime.trim(),
    'weeklyOffDays': weeklyOffDays,
    'amenities': amenities,
    'about': about.trim(),
  };

  bool get isComplete =>
      studioName.trim().isNotEmpty &&
      openingDate.trim().isNotEmpty &&
      phoneNumber.trim().isNotEmpty &&
      totalChairs >= 1;
}

/// Structured Indian salon physical address and optional GPS coordinates.
class StudioLocationDetails {
  const StudioLocationDetails({
    this.address = '',
    this.addressLine1 = '',
    this.locality = '',
    this.landmark = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.latitude,
    this.longitude,
  });

  final String address;
  final String addressLine1;
  final String locality;
  final String landmark;
  final String city;
  final String state;
  final String pincode;
  final double? latitude;
  final double? longitude;

  String get formattedSummary {
    final parts = [
      addressLine1.trim(),
      locality.trim(),
      city.trim(),
      state.trim(),
      pincode.trim(),
    ].where((p) => p.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.join(', ') : address.trim();
  }

  factory StudioLocationDetails.fromJson(Map<String, dynamic> json) {
    final lat = json['latitude'];
    final lng = json['longitude'];
    return StudioLocationDetails(
      address: parseJsonString(json['address']),
      addressLine1: parseJsonString(
        json['addressLine1'] ?? json['address_line_1'],
      ),
      locality: parseJsonString(json['locality']),
      landmark: parseJsonString(json['landmark']),
      city: parseJsonString(json['city']),
      state: parseJsonString(json['state']),
      pincode: parseJsonString(json['pincode']),
      latitude: lat is num ? lat.toDouble() : double.tryParse('$lat'),
      longitude: lng is num ? lng.toDouble() : double.tryParse('$lng'),
    );
  }

  Map<String, dynamic> toJson() => {
    'address': formattedSummary,
    'addressLine1': addressLine1.trim(),
    'locality': locality.trim(),
    'landmark': landmark.trim(),
    'city': city.trim(),
    'state': state.trim(),
    'pincode': pincode.trim(),
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };

  bool get isComplete =>
      addressLine1.trim().isNotEmpty &&
      locality.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      state.trim().isNotEmpty &&
      pincode.trim().length == 6;
}

/// Mandatory salon banner slider photos, cover image, and storefront signboard photo.
class StudioBannerMedia {
  const StudioBannerMedia({
    this.primaryBannerUrl = '',
    this.storefrontPhotoUrl = '',
    this.sliderImages = const [],
    this.photosUploaded = false,
  });

  static const int minMandatorySliderPhotos = 3;

  final String primaryBannerUrl;
  final String storefrontPhotoUrl;
  final List<StudioSliderImage> sliderImages;
  final bool photosUploaded;

  bool get hasMandatoryMedia =>
      primaryBannerUrl.trim().isNotEmpty &&
      storefrontPhotoUrl.trim().isNotEmpty &&
      sliderImages.length >= minMandatorySliderPhotos;

  factory StudioBannerMedia.fromJson(Map<String, dynamic> json) {
    final rawSlides =
        (json['sliderImages'] ?? json['slider_images']) as List<dynamic>? ??
            const [];
    final slides = rawSlides
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => StudioSliderImage.fromJson(Map<String, dynamic>.from(m)))
        .where((s) => s.imageUrl.isNotEmpty)
        .toList();

    return StudioBannerMedia(
      primaryBannerUrl: parseJsonString(
        json['primaryBannerUrl'] ?? json['primary_banner_url'],
      ),
      storefrontPhotoUrl: parseJsonString(
        json['storefrontPhotoUrl'] ?? json['storefront_photo_url'],
      ),
      sliderImages: slides,
      photosUploaded: parseJsonBool(json['photosUploaded']),
    );
  }

  Map<String, dynamic> toJson() => {
    'primaryBannerUrl': primaryBannerUrl.trim(),
    'storefrontPhotoUrl': storefrontPhotoUrl.trim(),
    'sliderImages': [
      for (var i = 0; i < sliderImages.length; i++) sliderImages[i].toJson(i),
    ],
    'photosUploaded': hasMandatoryMedia,
  };
}

/// Formal Indian business entity, tax registrations (PAN/GST/Udyam/CIN), and local licenses.
class IndianBusinessCompliance {
  const IndianBusinessCompliance({
    this.entityType = 'sole_proprietorship',
    this.legalBusinessName = '',
    this.panNumber = '',
    this.panDocUrl = '',
    this.isGstRegistered = false,
    this.gstNumber = '',
    this.gstDocUrl = '',
    this.udyamNumber = '',
    this.cinLlpin = '',
    this.entityDeedDocUrl = '',
    this.shopActNumber = '',
    this.shopActState = '',
    this.shopActDocUrl = '',
    this.tradeLicenseNumber = '',
    this.tradeLicenseExpiry = '',
    this.tradeLicenseDocUrl = '',
    this.hygieneSigned = false,
    this.verificationStatus = 'draft',
    this.rejectionReason,
  });

  final String entityType;
  final String legalBusinessName;
  final String panNumber;
  final String panDocUrl;
  final bool isGstRegistered;
  final String gstNumber;
  final String gstDocUrl;
  final String udyamNumber;
  final String cinLlpin;
  final String entityDeedDocUrl;
  final String shopActNumber;
  final String shopActState;
  final String shopActDocUrl;
  final String tradeLicenseNumber;
  final String tradeLicenseExpiry;
  final String tradeLicenseDocUrl;
  final bool hygieneSigned;
  final String verificationStatus;
  final String? rejectionReason;

  factory IndianBusinessCompliance.fromJson(Map<String, dynamic> json) {
    final reason = parseJsonString(json['rejectionReason']);
    return IndianBusinessCompliance(
      entityType: parseJsonString(json['entityType'], 'sole_proprietorship'),
      legalBusinessName: parseJsonString(json['legalBusinessName']),
      panNumber: parseJsonString(json['panNumber']),
      panDocUrl: parseJsonString(json['panDocUrl']),
      isGstRegistered: parseJsonBool(json['isGstRegistered']),
      gstNumber: parseJsonString(json['gstNumber']),
      gstDocUrl: parseJsonString(json['gstDocUrl']),
      udyamNumber: parseJsonString(json['udyamNumber']),
      cinLlpin: parseJsonString(json['cinLlpin']),
      entityDeedDocUrl: parseJsonString(json['entityDeedDocUrl']),
      shopActNumber: parseJsonString(json['shopActNumber']),
      shopActState: parseJsonString(json['shopActState']),
      shopActDocUrl: parseJsonString(json['shopActDocUrl']),
      tradeLicenseNumber: parseJsonString(json['tradeLicenseNumber']),
      tradeLicenseExpiry: parseJsonString(json['tradeLicenseExpiry']),
      tradeLicenseDocUrl: parseJsonString(json['tradeLicenseDocUrl']),
      hygieneSigned: parseJsonBool(json['hygieneSigned']),
      verificationStatus: parseJsonString(json['verificationStatus'], 'draft'),
      rejectionReason: reason.isNotEmpty ? reason : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'entityType': entityType,
    'legalBusinessName': legalBusinessName.trim(),
    'panNumber': panNumber.trim().toUpperCase(),
    'panDocUrl': panDocUrl.trim(),
    'isGstRegistered': isGstRegistered,
    'gstNumber': isGstRegistered ? gstNumber.trim().toUpperCase() : '',
    'gstDocUrl': isGstRegistered ? gstDocUrl.trim() : '',
    'udyamNumber': udyamNumber.trim().toUpperCase(),
    'cinLlpin': cinLlpin.trim().toUpperCase(),
    'entityDeedDocUrl': entityDeedDocUrl.trim(),
    'shopActNumber': shopActNumber.trim(),
    'shopActState': shopActState.trim(),
    'shopActDocUrl': shopActDocUrl.trim(),
    'tradeLicenseNumber': tradeLicenseNumber.trim(),
    'tradeLicenseExpiry': tradeLicenseExpiry.trim(),
    'tradeLicenseDocUrl': tradeLicenseDocUrl.trim(),
    'hygieneSigned': hygieneSigned,
  };

  bool get isComplete =>
      legalBusinessName.trim().isNotEmpty &&
      panNumber.trim().isNotEmpty &&
      (!isGstRegistered || gstNumber.trim().isNotEmpty) &&
      shopActNumber.trim().isNotEmpty &&
      hygieneSigned;
}

/// Indian bank settlement details for payouts (IMPS/NEFT/UPI).
class IndianBankSettlementDetails {
  const IndianBankSettlementDetails({
    this.accountHolderName = '',
    this.accountType = 'current',
    this.accountNumber = '',
    this.accountNumberMasked = '',
    this.accountLast4 = '',
    this.bankName = '',
    this.ifscCode = '',
    this.upiId = '',
    this.bankProofDocUrl = '',
    this.isPennyDropVerified = false,
  });

  final String accountHolderName;
  final String accountType;
  final String accountNumber;
  final String accountNumberMasked;
  final String accountLast4;
  final String bankName;
  final String ifscCode;
  final String upiId;
  final String bankProofDocUrl;
  final bool isPennyDropVerified;

  factory IndianBankSettlementDetails.fromJson(Map<String, dynamic> json) {
    return IndianBankSettlementDetails(
      accountHolderName: parseJsonString(json['accountHolderName']),
      accountType: parseJsonString(json['accountType'], 'current'),
      accountNumber: parseJsonString(json['accountNumber']),
      accountNumberMasked: parseJsonString(json['accountNumberMasked']),
      accountLast4: parseJsonString(json['accountLast4']),
      bankName: parseJsonString(json['bankName']),
      ifscCode: parseJsonString(json['ifscCode']),
      upiId: parseJsonString(json['upiId']),
      bankProofDocUrl: parseJsonString(json['bankProofDocUrl']),
      isPennyDropVerified: parseJsonBool(json['isPennyDropVerified']),
    );
  }

  Map<String, dynamic> toJson() => {
    'accountHolderName': accountHolderName.trim(),
    'accountType': accountType,
    if (accountNumber.trim().isNotEmpty) 'accountNumber': accountNumber.trim(),
    'bankName': bankName.trim(),
    'ifscCode': ifscCode.trim().toUpperCase(),
    'upiId': upiId.trim(),
    'bankProofDocUrl': bankProofDocUrl.trim(),
  };

  bool get isComplete =>
      accountHolderName.trim().isNotEmpty &&
      bankName.trim().isNotEmpty &&
      ifscCode.trim().isNotEmpty &&
      (accountNumber.trim().isNotEmpty || accountLast4.trim().isNotEmpty);
}

/// Authorized signatory / salon owner KYC identity verification details.
class OwnerIdentityKyc {
  const OwnerIdentityKyc({
    this.signatoryName = '',
    this.signatoryDesignation = 'Proprietor',
    this.kycIdType = 'aadhaar_masked',
    this.kycIdNumber = '',
    this.kycIdNumberMasked = '',
    this.kycIdFrontUrl = '',
    this.kycIdBackUrl = '',
    this.ownerSelfieUrl = '',
  });

  final String signatoryName;
  final String signatoryDesignation;
  final String kycIdType;
  final String kycIdNumber;
  final String kycIdNumberMasked;
  final String kycIdFrontUrl;
  final String kycIdBackUrl;
  final String ownerSelfieUrl;

  factory OwnerIdentityKyc.fromJson(Map<String, dynamic> json) {
    return OwnerIdentityKyc(
      signatoryName: parseJsonString(json['signatoryName']),
      signatoryDesignation: parseJsonString(
        json['signatoryDesignation'],
        'Proprietor',
      ),
      kycIdType: parseJsonString(json['kycIdType'], 'aadhaar_masked'),
      kycIdNumber: parseJsonString(json['kycIdNumber']),
      kycIdNumberMasked: parseJsonString(json['kycIdNumberMasked']),
      kycIdFrontUrl: parseJsonString(json['kycIdFrontUrl']),
      kycIdBackUrl: parseJsonString(json['kycIdBackUrl']),
      ownerSelfieUrl: parseJsonString(json['ownerSelfieUrl']),
    );
  }

  Map<String, dynamic> toJson() => {
    'signatoryName': signatoryName.trim(),
    'signatoryDesignation': signatoryDesignation.trim(),
    'kycIdType': kycIdType,
    if (kycIdNumber.trim().isNotEmpty) 'kycIdNumber': kycIdNumber.trim(),
    'kycIdFrontUrl': kycIdFrontUrl.trim(),
    'kycIdBackUrl': kycIdBackUrl.trim(),
    'ownerSelfieUrl': ownerSelfieUrl.trim(),
  };

  bool get isComplete =>
      signatoryName.trim().isNotEmpty &&
      (kycIdNumber.trim().isNotEmpty || kycIdNumberMasked.trim().isNotEmpty);
}

/// Combined salon onboarding payload covering business, location, mandatory banners, and India KYC.
class StudioOnboardingDetails {
  const StudioOnboardingDetails({
    this.businessProfile = const StudioBusinessProfile(),
    this.location = const StudioLocationDetails(),
    this.media = const StudioBannerMedia(),
    this.compliance = const IndianBusinessCompliance(),
    this.banking = const IndianBankSettlementDetails(),
    this.ownerKyc = const OwnerIdentityKyc(),
    this.documentReviews = const {},
  });

  final StudioBusinessProfile businessProfile;
  final StudioLocationDetails location;
  final StudioBannerMedia media;
  final IndianBusinessCompliance compliance;
  final IndianBankSettlementDetails banking;
  final OwnerIdentityKyc ownerKyc;
  final Map<String, DocumentReviewState> documentReviews;

  DocumentReviewState? reviewFor(String documentKey) =>
      documentReviews[documentKey];

  List<DocumentReviewState> get declinedReviews =>
      documentReviews.values.where((r) => r.isDeclined).toList();

  int get approvedReviewCount =>
      documentReviews.values.where((r) => r.isApproved).length;

  bool get hasReviewedDocuments =>
      documentReviews.values.any((r) => r.isApproved || r.isDeclined);

  StudioOnboardingDetails copyWith({
    StudioBusinessProfile? businessProfile,
    StudioLocationDetails? location,
    StudioBannerMedia? media,
    IndianBusinessCompliance? compliance,
    IndianBankSettlementDetails? banking,
    OwnerIdentityKyc? ownerKyc,
    Map<String, DocumentReviewState>? documentReviews,
  }) {
    return StudioOnboardingDetails(
      businessProfile: businessProfile ?? this.businessProfile,
      location: location ?? this.location,
      media: media ?? this.media,
      compliance: compliance ?? this.compliance,
      banking: banking ?? this.banking,
      ownerKyc: ownerKyc ?? this.ownerKyc,
      documentReviews: documentReviews ?? this.documentReviews,
    );
  }

  /// True once all 5 mandatory onboarding sections (Step 1 + Step 3) are complete.
  bool get areAllMandatoryDetailsComplete =>
      businessProfile.isComplete &&
      location.isComplete &&
      media.hasMandatoryMedia &&
      compliance.isComplete &&
      banking.isComplete &&
      ownerKyc.isComplete;

  factory StudioOnboardingDetails.fromJson(Map<String, dynamic> json) {
    final bp = json['businessProfile'];
    final loc = json['location'];
    final med = json['media'];
    final comp = json['compliance'];
    final bank = json['banking'];
    final kyc = json['ownerKyc'];
    final rawReviews = json['documentReviews'];
    final parsedReviews = <String, DocumentReviewState>{};
    if (rawReviews is Map) {
      rawReviews.forEach((key, value) {
        if (value is Map) {
          final parsed = DocumentReviewState.fromJson(
            Map<String, dynamic>.from(value),
            fallbackKey: key.toString(),
          );
          if (parsed.documentKey.isNotEmpty) {
            parsedReviews[parsed.documentKey] = parsed;
          }
        }
      });
    } else if (rawReviews is List) {
      for (final item in rawReviews) {
        if (item is Map) {
          final parsed = DocumentReviewState.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (parsed.documentKey.isNotEmpty) {
            parsedReviews[parsed.documentKey] = parsed;
          }
        }
      }
    }

    return StudioOnboardingDetails(
      businessProfile: bp is Map
          ? StudioBusinessProfile.fromJson(Map<String, dynamic>.from(bp))
          : const StudioBusinessProfile(),
      location: loc is Map
          ? StudioLocationDetails.fromJson(Map<String, dynamic>.from(loc))
          : const StudioLocationDetails(),
      media: med is Map
          ? StudioBannerMedia.fromJson(Map<String, dynamic>.from(med))
          : const StudioBannerMedia(),
      compliance: comp is Map
          ? IndianBusinessCompliance.fromJson(Map<String, dynamic>.from(comp))
          : const IndianBusinessCompliance(),
      banking: bank is Map
          ? IndianBankSettlementDetails.fromJson(Map<String, dynamic>.from(bank))
          : const IndianBankSettlementDetails(),
      ownerKyc: kyc is Map
          ? OwnerIdentityKyc.fromJson(Map<String, dynamic>.from(kyc))
          : const OwnerIdentityKyc(),
      documentReviews: Map<String, DocumentReviewState>.unmodifiable(
        parsedReviews,
      ),
    );
  }

  Map<String, dynamic> toRegistrationPayload({
    bool submitForVerification = true,
  }) {
    return {
      'studioName': businessProfile.studioName.trim(),
      'name': businessProfile.studioName.trim(),
      'address': location.formattedSummary,
      'city': location.city.trim(),
      'phoneNumber': businessProfile.phoneNumber.trim(),
      'gstNumber': compliance.isGstRegistered
          ? compliance.gstNumber.trim().toUpperCase()
          : '',
      'panNumber': compliance.panNumber.trim().toUpperCase(),
      'bankAccountMask': banking.accountNumberMasked.isNotEmpty
          ? banking.accountNumberMasked
          : (banking.accountLast4.isNotEmpty
                ? '${banking.bankName} ••${banking.accountLast4}'.trim()
                : ''),
      'photosUploaded': media.hasMandatoryMedia,
      'hygieneSigned': compliance.hygieneSigned,
      'submitForVerification': submitForVerification,
      'businessProfile': businessProfile.toJson(),
      'location': location.toJson(),
      'media': media.toJson(),
      'compliance': compliance.toJson(),
      'banking': banking.toJson(),
      'ownerKyc': ownerKyc.toJson(),
    };
  }
}
