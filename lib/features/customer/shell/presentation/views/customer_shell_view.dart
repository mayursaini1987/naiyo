import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/customer/home/presentation/views/customer_home_view.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/customer_rewards_view.dart';
import 'package:naiyo/features/customer/shell/presentation/viewmodels/customer_shell_viewmodel.dart';

/// Root customer shell with Home, Reward, Booking, and Profile tabs.
class CustomerShellView extends GetView<CustomerShellViewModel> {
  const CustomerShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentIndex.value;
      return Scaffold(
        backgroundColor: AppColors.sandBackground,
        body: IndexedStack(
          index: index,
          children: const [
            CustomerHomeView(),
            CustomerRewardsView(),
            _PlaceholderTab(title: 'Booking'),
            _PlaceholderTab(title: 'Profile'),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.dividerWarm, width: 1),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: index,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.surface,
            elevation: 0,
            selectedItemColor: AppColors.espresso,
            unselectedItemColor: AppColors.mutedBrown,
            selectedLabelStyle: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 11.5,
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

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sandBackground,
      appBar: AppBar(
        backgroundColor: AppColors.sandBackground,
        title: Text(title),
      ),
      body: Center(
        child: Text(
          'Customer $title Module',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.espresso,
              ),
        ),
      ),
    );
  }
}
