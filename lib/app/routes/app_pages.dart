import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/customer/booking/presentation/bindings/customer_booking_binding.dart';
import 'package:naiyo/features/customer/booking/presentation/views/booking_qr_ticket_view.dart';
import 'package:naiyo/features/customer/booking/presentation/views/customer_booking_view.dart';
import 'package:naiyo/features/customer/service_session/presentation/bindings/service_session_binding.dart';
import 'package:naiyo/features/customer/service_session/presentation/views/customer_service_session_view.dart';
import 'package:naiyo/features/customer/shell/presentation/bindings/customer_shell_binding.dart';
import 'package:naiyo/features/customer/shell/presentation/views/customer_shell_view.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/bindings/owner_registration_binding.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/owner_registration_view.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/bindings/owner_shell_binding.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/views/owner_shell_view.dart';
import 'package:naiyo/features/shared/auth/presentation/bindings/auth_binding.dart';
import 'package:naiyo/features/shared/auth/presentation/views/login_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/new_password_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/permissions_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/sign_up_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/user_details_view.dart';
import 'package:naiyo/features/shared/auth/presentation/views/verify_code_view.dart';
import 'package:naiyo/features/shared/landing/presentation/views/landing_view.dart';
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
      name: AppRoutes.login,
      page: LoginView.new,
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
      name: AppRoutes.userDetails,
      page: UserDetailsView.new,
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.customerShell,
      page: CustomerShellView.new,
      binding: CustomerShellBinding(),
    ),
    GetPage(
      name: AppRoutes.customerBooking,
      page: CustomerBookingView.new,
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
      name: AppRoutes.ownerRegistration,
      page: OwnerRegistrationView.new,
      binding: OwnerRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.ownerShell,
      page: OwnerShellView.new,
      binding: OwnerShellBinding(),
    ),
  ];
}
