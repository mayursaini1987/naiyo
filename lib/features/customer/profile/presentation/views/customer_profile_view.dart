import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/customer/profile/presentation/controllers/customer_profile_controller.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Customer Profile & Settings tab presenting profile details, membership, favorites,
/// notifications, payment methods, help, and account actions.
class CustomerProfileView extends GetView<CustomerProfileController> {
  const CustomerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.profile.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final profile = controller.profile.value;
          if (profile == null) {
            return Center(
              child: Text(
                controller.errorMessage.value ?? 'Unable to load profile.',
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
            children: [
              const Text(
                'Profile & Settings',
                style: TextStyle(
                  fontSize: AppFontSizes.pageTitle,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _ProfileHeaderCard(
                profile: profile,
                onEditTap: () => _openEditProfileSheet(context, profile),
              ),
              const SizedBox(height: 16),
              _ProfileActionCard(
                icon: Icons.workspace_premium_outlined,
                iconColor: AppColorConstants.accent,
                iconBg: AppColorConstants.creamBadge,
                title: 'Naiyo Membership',
                subtitle: 'VIP discounts, priority slots & 2x coins',
                onTap: () => Get.toNamed<void>(AppRoutes.customerMembership),
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.favorite_outline_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Saved Studios & Treatments',
                subtitle: 'Quickly rebook your favorite spots',
                onTap: () => Get.toNamed<void>(AppRoutes.customerFavorites),
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.notifications_none_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Notifications',
                subtitle: 'Chair sync updates, booking alerts & offers',
                onTap: () => Get.toNamed<void>(
                  AppRoutes.notifications,
                  arguments: UserRole.customer,
                ),
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.credit_card_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                iconBg: AppColorConstants.verifiedBg,
                title: 'Payment Methods',
                subtitle: profile.savedPaymentMethod,
                onTap: () => _openPaymentMethodSheet(context, profile),
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.card_giftcard_outlined,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Naiyo Rewards & Wallet',
                subtitle: 'Coins, spin wheel & referrals',
                onTap: () {
                  if (Get.isRegistered<CustomerShellController>()) {
                    Get.find<CustomerShellController>().changeTab(1);
                  }
                },
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.help_outline_rounded,
                iconColor: AppColorConstants.textPrimary,
                iconBg: AppColorConstants.warmBeige,
                title: 'Help & Support',
                subtitle: 'FAQs, refunds & grooming concierge',
                onTap: () => Get.toNamed<void>(AppRoutes.customerHelp),
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.storefront_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                iconBg: AppColorConstants.verifiedBg,
                title: 'Switch to Salon Owner Flow',
                subtitle: 'Manage studio, bookings & insights',
                onTap: () => Get.offAllNamed<void>(AppRoutes.ownerShell),
              ),
              const SizedBox(height: 12),
              _ProfileActionCard(
                icon: Icons.logout_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Back to Sign In',
                subtitle: 'Sign out and return to login',
                onTap: controller.signOut,
              ),
            ],
          );
        }),
      ),
    );
  }

  void _openEditProfileSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditCustomerProfileSheet(
        profile: profile,
        onSave: (name, email, phone, location) => controller.updateProfile(
          name: name,
          email: email,
          phoneNumber: phone,
          location: location,
        ),
      ),
    );
  }

  void _openPaymentMethodSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Default Payment Method',
                style: TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...CustomerProfileController.paymentMethodOptions.map((option) {
                final selected = profile.savedPaymentMethod == option;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? AppColorConstants.primary
                        : AppColorConstants.textSecondary,
                  ),
                  title: Text(
                    option,
                    style: const TextStyle(
                      fontSize: AppFontSizes.bodyLarge,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    await controller.selectPaymentMethod(option);
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.profile,
    required this.onEditTap,
  });

  final CustomerProfile profile;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColorConstants.primary,
            child: Text(
              profile.initial,
              style: const TextStyle(
                fontSize: AppFontSizes.heading,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.white,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: const TextStyle(
                    fontSize: AppFontSizes.title,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${profile.email} · ${profile.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onEditTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColorConstants.primary,
              side: const BorderSide(color: AppColorConstants.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  const _ProfileActionCard({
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
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColorConstants.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditCustomerProfileSheet extends StatefulWidget {
  const _EditCustomerProfileSheet({
    required this.profile,
    required this.onSave,
  });

  final CustomerProfile profile;
  final Future<bool> Function(
    String name,
    String email,
    String phone,
    String location,
  ) onSave;

  @override
  State<_EditCustomerProfileSheet> createState() =>
      _EditCustomerProfileSheetState();
}

class _EditCustomerProfileSheetState extends State<_EditCustomerProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _phoneCtrl = TextEditingController(text: widget.profile.phoneNumber);
    _locationCtrl = TextEditingController(text: widget.profile.location);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Neighborhood'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  await widget.onSave(
                    _nameCtrl.text,
                    _emailCtrl.text,
                    _phoneCtrl.text,
                    _locationCtrl.text,
                  );
                  if (context.mounted) Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
