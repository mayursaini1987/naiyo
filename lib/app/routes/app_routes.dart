/// Centralized GetX named route constants for NAIYO.
abstract final class AppRoutes {
  // Shared
  static const String splash = '/';
  static const String landing = '/landing';
  static const String onboarding = '/onboarding';
  static const String login = '/auth/login';
  static const String phoneLogin = '/auth/phone-login';
  static const String signUp = '/auth/signup';
  static const String verifyCode = '/auth/verify-code';
  static const String newPassword = '/auth/new-password';
  static const String permissions = '/auth/permissions';
  static const String locationAccess = '/auth/location-access';
  static const String userDetails = '/auth/details';
  static const String notifications = '/notifications';

  // End-user (Customer)
  static const String customerShell = '/customer';
  static const String customerLocation = '/customer/location';
  static const String customerSalonDetail = '/customer/salon-detail';
  static const String customerBooking = '/customer/booking';
  static const String customerPaymentSuccess = '/customer/booking/payment-success';
  static const String customerBookingTicket = '/customer/booking/ticket';
  static const String customerServiceSession = '/customer/service-session';
  static const String customerMembership = '/customer/membership';
  static const String customerFavorites = '/customer/favorites';
  static const String customerHelp = '/customer/help';

  // Salon Owner (Barber/Shop)
  static const String ownerRegistration = '/owner/registration';
  static const String ownerShopSetup = '/owner/shop-setup';
  static const String ownerShell = '/owner';
  static const String ownerStaff = '/owner/staff';
  static const String ownerServices = '/owner/services';
  static const String ownerPartnerMembership = '/owner/partner-membership';
  static const String ownerLocalAds = '/owner/local-ads';
  static const String ownerPayouts = '/owner/payouts';
  static const String ownerReferEarn = '/owner/refer-earn';
  static const String ownerHelpPolicies = '/owner/help-policies';
}
