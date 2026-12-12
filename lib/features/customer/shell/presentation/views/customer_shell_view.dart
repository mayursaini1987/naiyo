import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/booking/presentation/views/customer_bookings_view.dart';
import 'package:naiyo/features/customer/home/presentation/views/customer_home_view.dart';
import 'package:naiyo/features/customer/profile/presentation/views/customer_profile_view.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/customer_rewards_view.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/customer/shell/presentation/views/widgets/customer_bottom_nav_bar.dart';

/// Root customer shell with Home, Reward, Booking, and Profile tabs.
class CustomerShellView extends GetView<CustomerShellController> {
  const CustomerShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentIndex.value;
      return Scaffold(
        backgroundColor: AppColorConstants.surface,
        body: IndexedStack(
          index: index,
          children: [
            const CustomerHomeView(),
            const CustomerRewardsView(),
            CustomerBookingsView(
              onBack: () => controller.changeTab(0),
            ),
            const CustomerProfileView(),
          ],
        ),
        bottomNavigationBar: CustomerBottomNavBar(
          currentIndex: index,
          onTap: controller.changeTab,
        ),
      );
    });
  }
}
