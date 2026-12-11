import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/presentation/views/customer_bookings_view.dart';
import 'package:naiyo/features/customer/home/presentation/views/customer_home_view.dart';
import 'package:naiyo/features/customer/profile/presentation/views/customer_profile_view.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/customer_rewards_view.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';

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
            selectedLabelStyle: const TextStyle(
              fontSize: AppFontSizes.micro,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: AppFontSizes.micro,
              fontWeight: FontWeight.w500,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.card_giftcard_outlined),
                activeIcon: Icon(Icons.card_giftcard_rounded),
                label: 'Reward',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                activeIcon: Icon(Icons.calendar_today_rounded),
                label: 'Booking',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    });
  }
}
