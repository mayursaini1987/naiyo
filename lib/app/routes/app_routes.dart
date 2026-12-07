/// Centralized GetX named route constants for NAIYO.
abstract final class AppRoutes {
  // Shared
  static const String splash = '/';
  static const String landing = '/landing';
  static const String login = '/auth/login';
  static const String signUp = '/auth/signup';
  static const String verifyCode = '/auth/verify-code';
  static const String newPassword = '/auth/new-password';
  static const String permissions = '/auth/permissions';
  static const String userDetails = '/auth/details';
  static const String notifications = '/notifications';

  // End-user (Customer)
  static const String customerShell = '/customer';
  static const String customerBooking = '/customer/booking';
  static const String customerBookingTicket = '/customer/booking/ticket';
  static const String customerServiceSession = '/customer/service-session';

  // Salon Owner (Barber/Shop)
  static const String ownerRegistration = '/owner/registration';
  static const String ownerShell = '/owner';
}
