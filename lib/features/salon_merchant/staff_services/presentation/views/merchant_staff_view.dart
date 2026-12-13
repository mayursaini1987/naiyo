import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/controllers/merchant_staff_services_controller.dart';

/// Salon Merchant Staff Management screen for barber roster, ID/selfie checks, and floor status.
class MerchantStaffView extends GetView<MerchantStaffServicesController> {
  const MerchantStaffView({super.key});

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

          if (controller.staff.isEmpty &&
              controller.errorMessage.value != null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value!,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadAll,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 88.h),
            children: [
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: const BoxDecoration(
                        color: AppColorConstants.verifiedBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.verified_user_outlined,
                        size: 22.r,
                        color: AppColorConstants.verifiedGreen,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${controller.onFloorCount} of ${controller.staff.length} on floor',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'ID & selfie verification required before going live',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              ...controller.staff.map(
                (member) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _StaffRosterCard(
                    member: member,
                    onToggleFloor: () async {
                      final ok = await controller.toggleStaffFloor(member.id);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                controller.errorMessage.value ??
                                    'Unable to update staff status.',
                              ),
                            ),
                          );
                      }
                    },
                    onRemove: () async {
                      final ok = await controller.removeStaff(member.id);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                controller.errorMessage.value ??
                                    'Unable to remove staff member.',
                              ),
                            ),
                          );
                      }
                    },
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
    String? errorText;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22.w,
              20.h,
              22.w,
              24.h + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add Barber / Stylist',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: specialtyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Specialty (e.g. Skin Fade, Beard)',
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: shiftCtrl,
                    decoration: const InputDecoration(labelText: 'Shift Hours'),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Text(
                        'Experience (years):',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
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
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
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
                  if (errorText != null) ...[
                    SizedBox(height: 8.h),
                    Text(
                      errorText!,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  SizedBox(height: 12.h),
                  ElevatedButton(
                    onPressed: () async {
                      setModalState(() => errorText = null);
                      final ok = await controller.addStaff(
                        name: nameCtrl.text,
                        specialty: specialtyCtrl.text,
                        experienceYears: expYears,
                        shiftLabel: shiftCtrl.text,
                        isIdVerified: idChecked,
                        isSelfieVerified: selfieChecked,
                      );
                      if (!sheetCtx.mounted) return;
                      if (ok) {
                        Navigator.of(sheetCtx).pop();
                      } else {
                        setModalState(() {
                          errorText =
                              controller.errorMessage.value ??
                              'Unable to add staff member.';
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      minimumSize: Size.fromHeight(48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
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

  final MerchantStaffMember member;
  final VoidCallback onToggleFloor;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22.r,
                backgroundColor: AppColorConstants.secondaryContainer,
                child: Text(
                  member.name[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.primary,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          member.name,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        if (member.isFullyVerified) ...[
                          SizedBox(width: 6.w),
                          Icon(
                            Icons.verified_rounded,
                            size: 16.r,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${member.specialty} · ${member.experienceYears} yrs exp',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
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
          SizedBox(height: 10.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 15.r,
                color: AppColorConstants.textSecondary,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  member.shiftLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: member.isOnFloor
                      ? AppColorConstants.verifiedBg
                      : AppColorConstants.surface,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  member.isOnFloor ? 'On Floor' : 'Off Floor',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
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
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18.r,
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
