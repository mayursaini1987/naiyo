import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/navigation/home_back_scope.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/merchant_account_view.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/merchant_bookings_view.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/views/merchant_dashboard_view.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/merchant_insights_view.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/controllers/merchant_shell_controller.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Root salon merchant shell with Home, Booking, Insights, and More tabs.
class MerchantShellView extends GetView<MerchantShellController> {
  const MerchantShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isRedirectingToRegistration.value) {
        return const Scaffold(
          backgroundColor: AppColorConstants.surface,
          body: Center(
            child: CircularProgressIndicator(
              color: AppColorConstants.primary,
            ),
          ),
        );
      }

      final index = controller.currentIndex.value;
      final scaffold = Scaffold(
        backgroundColor: AppColorConstants.surface,
        body: IndexedStack(
          index: index,
          children: const [
            MerchantDashboardView(),
            MerchantBookingsView(),
            MerchantInsightsView(),
            MerchantAccountView(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColorConstants.cardSurface,
            border: Border(
              top: BorderSide(color: AppColorConstants.border, width: 1),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: index,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColorConstants.cardSurface,
            elevation: 0,
            selectedItemColor: AppColorConstants.primary,
            unselectedItemColor: AppColorConstants.textSecondary,
            selectedLabelStyle: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w500,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                activeIcon: Icon(Icons.calendar_today_rounded),
                label: 'Booking',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.show_chart_rounded),
                activeIcon: Icon(Icons.auto_graph_rounded),
                label: 'Insights',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_rounded),
                activeIcon: Icon(Icons.menu_rounded),
                label: 'More',
              ),
            ],
          ),
        ),
      );
      return HomeBackScope(
        isHome: index == 0,
        onGoHome: () => controller.changeTab(0),
        child: scaffold,
      );
    });
  }
}
