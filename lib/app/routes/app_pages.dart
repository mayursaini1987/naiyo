import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/customer/booking/presentation/bindings/customer_booking_binding.dart';
import 'package:naiyo/features/customer/booking/presentation/views/booking_qr_ticket_view.dart';
import 'package:naiyo/features/customer/booking/presentation/views/customer_booking_view.dart';
import 'package:naiyo/features/customer/booking/presentation/views/payment_success_view.dart';
import 'package:naiyo/features/customer/home/presentation/bindings/customer_home_binding.dart';
import 'package:naiyo/features/customer/home/presentation/views/enter_location_view.dart';
import 'package:naiyo/features/customer/home/presentation/views/salon_detail_view.dart';
import 'package:naiyo/features/customer/membership/presentation/bindings/customer_membership_binding.dart';
import 'package:naiyo/features/customer/membership/presentation/views/customer_membership_view.dart';
import 'package:naiyo/features/customer/profile/presentation/views/customer_help_view.dart';
import 'package:naiyo/features/customer/profile/presentation/views/favorite_studios_view.dart';
import 'package:naiyo/features/customer/service_session/presentation/bindings/service_session_binding.dart';
import 'package:naiyo/features/customer/service_session/presentation/views/customer_service_session_view.dart';
import 'package:naiyo/features/customer/shell/presentation/bindings/customer_shell_binding.dart';
import 'package:naiyo/features/customer/shell/presentation/views/customer_shell_view.dart';
import 'package:naiyo/features/salon_owner/account/presentation/bindings/owner_account_binding.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/owner_help_policies_view.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/owner_payouts_view.dart';
import 'package:naiyo/features/salon_owner/account/presentation/views/owner_refer_earn_view.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/views/local_studio_ads_view.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/views/partner_membership_view.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/bindings/owner_registration_binding.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/owner_registration_view.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/owner_shop_setup_view.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/bindings/owner_shell_binding.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/views/owner_shell_view.dart';
import 'package:naiyo/features/salon_owner/staff_services/presentation/bindings/owner_staff_services_binding.dart';
import 'package:naiyo/features/salon_owner/staff_services/presentation/views/owner_services_view.dart';
import 'package:naiyo/features/salon_owner/staff_services/presentation/views/owner_staff_view.dart';
import 'package:naiyo/features/shared/auth/presentation/bindings/auth_binding.dart';
import 'package:naiyo/features/shared/auth/presentation/views/location_access_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/login_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/new_password_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/permissions_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/phone_login_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/sign_up_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/user_details_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/verify_code_view.dart';
import 'package:naiyo/features/shared/landing/presentation/views/landing_view.dart';
import 'package:naiyo/features/shared/notifications/presentation/bindings/notifications_binding.dart';
import 'package:naiyo/features/shared/notifications/presentation/views/notifications_view.dart';
import 'package:naiyo/features/shared/onboarding/presentation/bindings/onboarding_binding.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/onboarding_view.dart';
import 'package:naiyo/features/shared/splash/presentation/bindings/splash_binding.dart';
import 'package:naiyo/features/shared/splash/presentation/views/splash_view.dart';

/// Registers all GetX pages and feature bindings for NAIYO.
abstract final class AppPages {
  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.splash,
      page: SplashView.new,
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.landing,
      page: LandingView.new,
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: OnboardingView.new,
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: LoginView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.phoneLogin,
      page: PhoneLoginView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.signUp,
      page: SignUpView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.verifyCode,
      page: VerifyCodeView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.newPassword,
      page: NewPasswordView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.permissions,
      page: PermissionsView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.locationAccess,
      page: LocationAccessView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.userDetails,
      page: UserDetailsView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: NotificationsView.new,
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: AppRoutes.customerShell,
      page: CustomerShellView.new,
      binding: CustomerShellBinding(),
    ),
    GetPage(
      name: AppRoutes.customerLocation,
      page: EnterLocationView.new,
      binding: CustomerHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.customerSalonDetail,
      page: SalonDetailView.new,
      binding: CustomerHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.customerBooking,
      page: CustomerBookingView.new,
      binding: CustomerBookingBinding(),
    ),
    GetPage(
      name: AppRoutes.customerPaymentSuccess,
      page: PaymentSuccessView.new,
      binding: CustomerBookingBinding(),
    ),
    GetPage(
      name: AppRoutes.customerBookingTicket,
      page: BookingQrTicketView.new,
      binding: CustomerBookingBinding(),
    ),
    GetPage(
      name: AppRoutes.customerServiceSession,
      page: CustomerServiceSessionView.new,
      binding: ServiceSessionBinding(),
    ),
    GetPage(
      name: AppRoutes.customerMembership,
      page: CustomerMembershipView.new,
      binding: CustomerMembershipBinding(),
    ),
    GetPage(
      name: AppRoutes.customerFavorites,
      page: FavoriteStudiosView.new,
      binding: CustomerHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.customerHelp,
      page: CustomerHelpView.new,
    ),
    GetPage(
      name: AppRoutes.ownerRegistration,
      page: OwnerRegistrationView.new,
      binding: OwnerRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerShopSetup,
      page: OwnerShopSetupView.new,
      binding: OwnerRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerShell,
      page: OwnerShellView.new,
      binding: OwnerShellBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerStaff,
      page: OwnerStaffView.new,
      binding: OwnerStaffServicesBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerServices,
      page: OwnerServicesView.new,
      binding: OwnerStaffServicesBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerPartnerMembership,
      page: PartnerMembershipView.new,
    ),
    GetPage(
      name: AppRoutes.ownerLocalAds,
      page: LocalStudioAdsView.new,
    ),
    GetPage(
      name: AppRoutes.ownerPayouts,
      page: OwnerPayoutsView.new,
      binding: OwnerAccountBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerReferEarn,
      page: OwnerReferEarnView.new,
    ),
    GetPage(
      name: AppRoutes.ownerHelpPolicies,
      page: OwnerHelpPoliciesView.new,
    ),
  ];
}
