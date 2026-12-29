/// Global application constants and storage keys.
abstract final class AppConstants {
  static const String appName = 'NAIYO';
  static const String tagline = 'Smart Grooming & Salon Booking';
  static const int merchantVerificationSlaHours = 24;

  // Storage keys
  static const String keyAuthToken = 'auth_token';
  static const String keyRememberMe = 'remember_me';
  static const String keyRememberedEmail = 'remembered_email';
  static const String keyRememberedPassword = 'remembered_password';
  static const String keyRememberedRole = 'remembered_role';
  static const String keyUserRole = 'user_role';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyMerchantMandatoryDetailsComplete =
      'merchant_mandatory_details_complete';
  static const String keyMerchantUnderReview = 'merchant_under_review';
  static const String keyMerchantRejected = 'merchant_verification_rejected';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserLocation = 'user_location';
  static const String keyUserCurrentLocation = 'user_current_location';
  static const String keyUserLatitude = 'user_latitude';
  static const String keyUserLongitude = 'user_longitude';
  static const String keyUserGender = 'user_gender';
  static const String keyUserAge = 'user_age';
  static const String keyUserPhoto = 'user_photo';
  static const String keyMerchantOnboardingDraft = 'merchant_onboarding_draft';
  static const String keyNotificationPermissionGranted =
      'notification_permission_granted';
  static const String keyLocationPermissionGranted =
      'location_permission_granted';
}
