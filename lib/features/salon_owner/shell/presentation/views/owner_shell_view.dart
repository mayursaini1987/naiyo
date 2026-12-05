import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/views/owner_dashboard_view.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/viewmodels/owner_shell_viewmodel.dart';

/// Root salon owner shell with Home, Booking, Insights, and More tabs.
class OwnerShellView extends GetView<OwnerShellViewModel> {
  const OwnerShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentIndex.value;
      return Scaffold(
        backgroundColor: AppColors.sandBackground,
        body: IndexedStack(
          index: index,
          children: const [
            OwnerDashboardView(),
            _OwnerPlaceholderTab(title: 'Booking'),
            _OwnerPlaceholderTab(title: 'Insights'),
            _OwnerPlaceholderTab(title: 'More'),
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
    });
  }
}

class _OwnerPlaceholderTab extends StatelessWidget {
  const _OwnerPlaceholderTab({required this.title});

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
          'Salon Owner $title Module',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.espresso,
              ),
        ),
      ),
    );
  }
}
