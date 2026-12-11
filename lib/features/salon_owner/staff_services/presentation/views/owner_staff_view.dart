import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_owner/staff_services/data/models/owner_staff_member.dart';
import 'package:naiyo/features/salon_owner/staff_services/presentation/controllers/owner_staff_services_controller.dart';

/// Salon Owner Staff Management screen for barber roster, ID/selfie checks, and floor status.
class OwnerStaffView extends GetView<OwnerStaffServicesController> {
  const OwnerStaffView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Staff & Barbers'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddStaffSheet(context),
        backgroundColor: AppColorConstants.primary,
        foregroundColor: AppColorConstants.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Staff'),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.staff.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 88),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColorConstants.verifiedBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColorConstants.verifiedGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${controller.onFloorCount} of ${controller.staff.length} on floor',
                            style: const TextStyle(
                              fontSize: AppFontSizes.bodyLarge,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'ID & selfie verification required before going live',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...controller.staff.map(
                (member) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _StaffRosterCard(
                    member: member,
                    onToggleFloor: () => controller.toggleStaffFloor(member.id),
                    onRemove: () => controller.removeStaff(member.id),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _openAddStaffSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final specialtyCtrl = TextEditingController();
    final shiftCtrl = TextEditingController(text: '10:00 AM – 7:00 PM');
    var expYears = 3;
    var idChecked = true;
    var selfieChecked = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              20,
              22,
              24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Add Barber / Stylist',
                    style: TextStyle(
                      fontSize: AppFontSizes.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: specialtyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Specialty (e.g. Skin Fade, Beard)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: shiftCtrl,
                    decoration: const InputDecoration(labelText: 'Shift Hours'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Experience (years):',
                        style: TextStyle(
                          fontSize: AppFontSizes.body,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: expYears > 1
                            ? () => setModalState(() => expYears--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text(
                        '$expYears yrs',
                        style: const TextStyle(
                          fontSize: AppFontSizes.bodyLarge,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setModalState(() => expYears++),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: idChecked,
                    activeColor: AppColorConstants.primary,
                    onChanged: (v) => setModalState(() => idChecked = v ?? false),
                    title: const Text('Government ID Uploaded'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: selfieChecked,
                    activeColor: AppColorConstants.primary,
                    onChanged: (v) =>
                        setModalState(() => selfieChecked = v ?? false),
                    title: const Text('Live Selfie Verified'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      final ok = await controller.addStaff(
                        name: nameCtrl.text,
                        specialty: specialtyCtrl.text,
                        experienceYears: expYears,
                        shiftLabel: shiftCtrl.text,
                        isIdVerified: idChecked,
                        isSelfieVerified: selfieChecked,
                      );
                      if (ok && sheetCtx.mounted) {
                        Navigator.of(sheetCtx).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text('Save Staff Member'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      specialtyCtrl.dispose();
      shiftCtrl.dispose();
    });
  }
}

class _StaffRosterCard extends StatelessWidget {
  const _StaffRosterCard({
    required this.member,
    required this.onToggleFloor,
    required this.onRemove,
  });

  final OwnerStaffMember member;
  final VoidCallback onToggleFloor;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColorConstants.secondaryContainer,
                child: Text(
                  member.name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: AppFontSizes.title,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          member.name,
                          style: const TextStyle(
                            fontSize: AppFontSizes.bodyLarge,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        if (member.isFullyVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${member.specialty} · ${member.experienceYears} yrs exp',
                      style: const TextStyle(
                        fontSize: AppFontSizes.caption,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: member.isOnFloor,
                activeTrackColor: AppColorConstants.verifiedGreen,
                onChanged: (_) => onToggleFloor(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColorConstants.border),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColorConstants.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  member.shiftLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: member.isOnFloor
                      ? AppColorConstants.verifiedBg
                      : AppColorConstants.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  member.isOnFloor ? 'On Floor' : 'Off Floor',
                  style: TextStyle(
                    fontSize: AppFontSizes.micro,
                    fontWeight: FontWeight.w600,
                    color: member.isOnFloor
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.textSecondary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove staff',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
