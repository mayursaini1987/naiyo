import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/controllers/merchant_staff_services_controller.dart';

/// Salon Merchant Service Catalog screen for adding, editing, and toggling studio services.
class MerchantServicesView extends GetView<MerchantStaffServicesController> {
  const MerchantServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Service Catalog'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openServiceSheet(context),
        backgroundColor: AppColorConstants.primary,
        foregroundColor: AppColorConstants.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Service'),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.services.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          if (controller.services.isEmpty &&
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
                        color: AppColorConstants.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.content_cut_rounded,
                        size: 22.r,
                        color: AppColorConstants.primary,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${controller.activeServicesCount} Active Services',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Customers see live prices and chair durations',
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
              ...controller.services.map(
                (item) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _ServiceCatalogCard(
                    service: item,
                    onToggleActive: () async {
                      final ok = await controller.toggleServiceActive(item.id);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                controller.errorMessage.value ??
                                    'Unable to update service status.',
                              ),
                            ),
                          );
                      }
                    },
                    onEdit: () => _openServiceSheet(context, existing: item),
                    onDelete: () async {
                      final ok = await controller.removeService(item.id);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                controller.errorMessage.value ??
                                    'Unable to delete service.',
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

  void _openServiceSheet(BuildContext context, {MerchantServiceItem? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final categoryCtrl = TextEditingController(
      text: existing?.category ?? 'Haircut',
    );
    final durationCtrl = TextEditingController(
      text: (existing?.durationMinutes ?? 35).toString(),
    );
    final priceCtrl = TextEditingController(
      text: (existing?.price ?? 40).toStringAsFixed(0),
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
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
                  existing == null ? 'Add Studio Service' : 'Edit Service',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 14.h),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Service Name'),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: durationCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Duration (min)',
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Price (\$)',
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                if (errorText != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    errorText!,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                SizedBox(height: 18.h),
                ElevatedButton(
                  onPressed: () async {
                    setModalState(() => errorText = null);
                    final ok = await controller.upsertService(
                      id: existing?.id,
                      name: nameCtrl.text,
                      category: categoryCtrl.text,
                      durationMinutes:
                          int.tryParse(durationCtrl.text.trim()) ?? 30,
                      price: double.tryParse(priceCtrl.text.trim()) ?? 35,
                      description: descCtrl.text,
                    );
                    if (!sheetCtx.mounted) return;
                    if (ok) {
                      Navigator.of(sheetCtx).pop();
                    } else {
                      setModalState(() {
                        errorText =
                            controller.errorMessage.value ??
                            'Unable to save service.';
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
                  child: const Text('Save Service'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    ).whenComplete(() {
      nameCtrl.dispose();
      categoryCtrl.dispose();
      durationCtrl.dispose();
      priceCtrl.dispose();
      descCtrl.dispose();
    });
  }
}

class _ServiceCatalogCard extends StatelessWidget {
  const _ServiceCatalogCard({
    required this.service,
    required this.onToggleActive,
    required this.onEdit,
    required this.onDelete,
  });

  final MerchantServiceItem service;
  final VoidCallback onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${service.category} · ${service.durationMinutes} min · \$${service.price.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: service.isActive,
                activeTrackColor: AppColorConstants.primary,
                onChanged: (_) => onToggleActive(),
              ),
            ],
          ),
          if (service.description.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              service.description,
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
          ],
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: Icon(Icons.edit_outlined, size: 16.r),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline_rounded, size: 16.r),
                label: const Text('Delete'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
