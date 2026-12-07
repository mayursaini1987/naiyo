import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/home/presentation/views/customer_home_view.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/customer_rewards_view.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Root customer shell with Home, Reward, Booking, and Profile tabs.
class CustomerShellView extends GetView<CustomerShellController> {
  const CustomerShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentIndex.value;
      return Scaffold(
        backgroundColor: AppColorConstants.sandBackground,
        body: IndexedStack(
          index: index,
          children: [
            const CustomerHomeView(),
            const CustomerRewardsView(),
            const _CustomerBookingsHubTab(),
            _CustomerProfileHubTab(
              onOpenRewards: () => controller.changeTab(1),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColorConstants.cardSurface,
            border: Border(
              top: BorderSide(color: AppColorConstants.dividerWarm, width: 1),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: index,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColorConstants.cardSurface,
            elevation: 0,
            selectedItemColor: AppColorConstants.espresso,
            unselectedItemColor: AppColorConstants.mutedBrown,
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

class _CustomerBookingsHubTab extends StatelessWidget {
  const _CustomerBookingsHubTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          const Text(
            'Your Bookings',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: AppFontSizes.pageTitle,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.espresso,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Manage appointments & live chair sessions',
            style: TextStyle(fontSize: AppFontSizes.label, color: AppColorConstants.mutedBrown),
          ),
          const SizedBox(height: 18),
          _HubActionCard(
            icon: Icons.qr_code_2_rounded,
            iconColor: AppColorConstants.verifiedGreen,
            iconBg: AppColorConstants.verifiedBg,
            title: 'Active Chair Sync Pass',
            subtitle: '#NYO-4829 · Atelier Cut & Beard',
            onTap: () => Get.toNamed(AppRoutes.customerServiceSession),
          ),
          const SizedBox(height: 12),
          _HubActionCard(
            icon: Icons.calendar_month_outlined,
            iconColor: AppColorConstants.espresso,
            iconBg: AppColorConstants.creamBadge,
            title: 'Book New Appointment',
            subtitle: 'Choose service, slot & barber',
            onTap: () => Get.toNamed(AppRoutes.customerBooking),
          ),
        ],
      ),
    );
  }
}

class _CustomerProfileHubTab extends StatelessWidget {
  const _CustomerProfileHubTab({required this.onOpenRewards});

  final VoidCallback onOpenRewards;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          const Text(
            'Profile & Settings',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: AppFontSizes.pageTitle,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.espresso,
            ),
          ),
          const SizedBox(height: 18),
          _HubActionCard(
            icon: Icons.card_giftcard_outlined,
            iconColor: AppColorConstants.espresso,
            iconBg: AppColorConstants.creamBadge,
            title: 'Naiyo Rewards & Wallet',
            subtitle: 'Coins, spin wheel & referrals',
            onTap: onOpenRewards,
          ),
          const SizedBox(height: 12),
          _HubActionCard(
            icon: Icons.storefront_outlined,
            iconColor: AppColorConstants.verifiedGreen,
            iconBg: AppColorConstants.verifiedBg,
            title: 'Switch to Salon Owner Flow',
            subtitle: 'Manage studio, bookings & insights',
            onTap: () => Get.offAllNamed(AppRoutes.ownerShell),
          ),
          const SizedBox(height: 12),
          _HubActionCard(
            icon: Icons.logout_rounded,
            iconColor: AppColorConstants.espresso,
            iconBg: AppColorConstants.creamBadge,
            title: 'Back to Sign In',
            subtitle: 'Restart onboarding flow',
            onTap: () => Get.offAllNamed(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}

class _HubActionCard extends StatelessWidget {
  const _HubActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: AppFontSizes.bodyLarge,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColorConstants.mutedBrown,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
