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

  // End-user (Consumer)
  static const String customerShell = '/consumer';
  static const String customerLocation = '/consumer/location';
  static const String customerSalonDetail = '/consumer/salon-detail';
  static const String customerSalonBarbers = '/consumer/salon-barbers';
  static const String customerBarberProfile = '/consumer/barber-profile';
  static const String customerBooking = '/consumer/booking';
  static const String customerPaymentSuccess = '/consumer/booking/payment-success';
  static const String customerBookingTicket = '/consumer/booking/ticket';
  static const String customerServiceSession = '/consumer/service-session';
  static const String customerMembership = '/consumer/membership';
  static const String customerFavorites = '/consumer/favorites';
  static const String customerHelp = '/consumer/help';

  // Salon Merchant (Barber/Shop)
  static const String merchantRegistration = '/merchant/registration';
  static const String merchantShopSetup = '/merchant/shop-setup';
  static const String merchantShell = '/merchant';
  static const String merchantStaff = '/merchant/staff';
  static const String merchantServices = '/merchant/services';
  static const String merchantPartnerMembership = '/merchant/partner-membership';
  static const String merchantLocalAds = '/merchant/local-ads';
  static const String merchantPayouts = '/merchant/payouts';
  static const String merchantReferEarn = '/merchant/refer-earn';
  static const String merchantHelpPolicies = '/merchant/help-policies';
}
