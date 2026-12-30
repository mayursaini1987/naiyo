import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/navigation/root_route_back_scope.dart';
import 'package:naiyo/features/consumer/booking/presentation/bindings/customer_booking_binding.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/booking_qr_ticket_view.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/customer_booking_view.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/payment_success_view.dart';
import 'package:naiyo/features/consumer/home/presentation/bindings/customer_home_binding.dart';
import 'package:naiyo/features/consumer/home/presentation/views/barber_profile_view.dart';
import 'package:naiyo/features/consumer/home/presentation/views/enter_location_view.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_barbers_view.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_detail_view.dart';
import 'package:naiyo/features/consumer/membership/presentation/bindings/customer_membership_binding.dart';
import 'package:naiyo/features/consumer/membership/presentation/views/customer_membership_view.dart';
import 'package:naiyo/features/consumer/profile/presentation/views/customer_help_view.dart';
import 'package:naiyo/features/consumer/profile/presentation/views/favorite_studios_view.dart';
import 'package:naiyo/features/consumer/service_session/presentation/bindings/service_session_binding.dart';
import 'package:naiyo/features/consumer/service_session/presentation/views/customer_service_session_view.dart';
import 'package:naiyo/features/consumer/shell/presentation/bindings/customer_shell_binding.dart';
import 'package:naiyo/features/consumer/shell/presentation/views/customer_shell_view.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/bindings/merchant_account_binding.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/merchant_help_policies_view.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/merchant_payouts_view.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/merchant_refer_earn_view.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/local_studio_ads_view.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/partner_membership_view.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/bindings/merchant_registration_binding.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/merchant_registration_view.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/merchant_shop_setup_view.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/bindings/merchant_shell_binding.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/views/merchant_shell_view.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/bindings/merchant_staff_services_binding.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/views/merchant_services_view.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/views/merchant_staff_view.dart';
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
  static final List<GetPage<dynamic>> routes = _pages.map((route) {
    if (route.name == AppRoutes.customerShell ||
        route.name == AppRoutes.merchantShell) {
      return route;
    }
    return route.copy(
      page: () => RootRouteBackScope(
        routeName: route.name,
        child: route.page(),
      ),
    );
  }).toList();

  static final List<GetPage<dynamic>> _pages = [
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
      name: AppRoutes.customerSalonBarbers,
      page: SalonBarbersView.new,
    ),
    GetPage(
      name: AppRoutes.customerBarberProfile,
      page: BarberProfileView.new,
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
      name: AppRoutes.merchantRegistration,
      page: MerchantRegistrationView.new,
      binding: MerchantRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.merchantShopSetup,
      page: MerchantShopSetupView.new,
      binding: MerchantRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.merchantShell,
      page: MerchantShellView.new,
      binding: MerchantShellBinding(),
    ),
    GetPage(
      name: AppRoutes.merchantStaff,
      page: MerchantStaffView.new,
      binding: MerchantStaffServicesBinding(),
    ),
    GetPage(
      name: AppRoutes.merchantServices,
      page: MerchantServicesView.new,
      binding: MerchantStaffServicesBinding(),
    ),
    GetPage(
      name: AppRoutes.merchantPartnerMembership,
      page: PartnerMembershipView.new,
    ),
    GetPage(
      name: AppRoutes.merchantLocalAds,
      page: LocalStudioAdsView.new,
    ),
    GetPage(
      name: AppRoutes.merchantPayouts,
      page: MerchantPayoutsView.new,
      binding: MerchantAccountBinding(),
    ),
    GetPage(
      name: AppRoutes.merchantReferEarn,
      page: MerchantReferEarnView.new,
    ),
    GetPage(
      name: AppRoutes.merchantHelpPolicies,
      page: MerchantHelpPoliciesView.new,
    ),
  ];
}
