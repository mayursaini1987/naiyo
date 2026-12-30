/// Route paths for all NAIYO backend folder endpoints.
abstract final class ApiEndpoints {
  // Auth
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authSendOtp = '/auth/send_otp';
  static const String authVerifyOtp = '/auth/verify_otp';
  static const String authCompleteProfile = '/auth/complete_profile';
  static const String authResetPassword = '/auth/reset_password';
  static const String authSocial = '/auth/social';
  static const String authLogout = '/auth/logout';

  // Home & Studios
  static const String home = '/home';
  static const String homeSuggestions = '/home/suggestions';
  static const String offers = '/offers';
  static const String studios = '/studios';
  static const String serviceCatalog = '/service-catalog';
  static const String staffCatalog = '/staff-catalog';

  // Bookings
  static const String bookings = '/bookings';
  static const String bookingsAvailability = '/bookings/availability';
  static const String bookingsConfirm = '/bookings/confirm';
  static const String bookingsRequest = '/bookings/request';
  static const String bookingsAccept = '/bookings/accept';
  static const String bookingsReject = '/bookings/reject';
  static const String bookingsProposeTime = '/bookings/propose-time';
  static const String bookingsRespondProposal = '/bookings/proposal/respond';
  static const String bookingsRemind = '/bookings/remind';
  static const String bookingsSendReminder = '/bookings/send-reminder';
  static const String bookingsReschedule = '/bookings/reschedule';
  static const String bookingsCancel = '/bookings/cancel';
  static const String bookingsStart = '/bookings/start';
  static const String bookingsEnd = '/bookings/end';
  static const String bookingsCheckIn = '/bookings/check-in';
  static const String bookingsNoShow = '/bookings/no-show';
  static const String bookingsUpdate = '/bookings/update';
  static const String bookingsWalkIn = '/bookings/walkin';
  static const String bookingsClientByPhone = '/bookings/getClientByPhoneNumber';

  // Staff & Services
  static const String staff = '/staff';
  static const String staffToggle = '/staff/toggle';
  static const String staffDelete = '/staff/delete';
  static const String services = '/services';
  static const String servicesPrice = '/services/price';
  static const String servicesToggle = '/services/toggle';
  static const String servicesDelete = '/services/delete';

  // Consumer Profile, Membership, Rewards, Session
  static const String profile = '/profile';
  static const String profilePhoto = '/profile/photo';
  static const String profilePayment = '/profile/payment';
  static const String membership = '/membership';
  static const String membershipSubscribe = '/membership/subscribe';
  static const String membershipCancel = '/membership/cancel';
  static const String rewards = '/rewards';
  static const String rewardsSpin = '/rewards/spin';
  static const String serviceSession = '/service_session';
  static const String serviceSessionFeedback = '/service_session/feedback';

  // Notifications
  static const String notifications = '/notifications';
  static const String notificationsMarkRead = '/notifications/mark_read';
  static const String notificationsMarkAllRead = '/notifications/mark_all_read';
  static const String notificationsRegisterToken =
      '/notifications/register_token';
  static const String notificationsUnregisterToken =
      '/notifications/unregister_token';

  // Merchant Dashboard, Insights, Registration, Account
  static const String dashboard = '/dashboard';
  static const String dashboardToggle = '/dashboard/toggle';
  static const String insights = '/insights';
  static const String registration = '/registration';
  static const String registrationServices = '/registration/services';
  static const String registrationMedia = '/registration/media';
  static const String merchantAccount = '/merchant_account';
  static const String merchantAccountBank = '/merchant_account/bank';
  static const String merchantAccountWithdraw = '/merchant_account/withdraw';

  // Places (Google Places API New proxy)
  static const String placesAutocomplete = '/places/autocomplete';
  static const String placesDetails = '/places/details';
}
