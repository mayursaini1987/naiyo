import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/controllers/merchant_staff_services_controller.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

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
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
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
                  border: Border.all(color: AppColorConstants.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColorConstants.shadowLight,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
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
                      if (!context.mounted) return;
                      if (ok) {
                        AppToast.success(
                          item.isActive
                              ? 'Service deactivated.'
                              : 'Service activated.',
                        );
                      } else {
                        AppToast.error(
                          controller.errorMessage.value ??
                              'Unable to update service status.',
                        );
                      }
                    },
                    onEdit: () => _openServiceSheet(context, existing: item),
                    onDelete: () async {
                      final ok = await controller.removeService(item.id);
                      if (!context.mounted) return;
                      if (ok) {
                        AppToast.success('Service deleted.');
                      } else {
                        AppToast.error(
                          controller.errorMessage.value ??
                              'Unable to delete service.',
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

  void _openServiceSheet(
    BuildContext context, {
    MerchantServiceItem? existing,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _ServiceEditorSheet(
        existing: existing,
        loadServiceCatalog: controller.loadServiceCatalog,
        onSave:
            ({
              required String name,
              required String masterServiceId,
              required int durationMinutes,
              required double price,
              required String description,
            }) => controller.upsertService(
              id: existing?.id,
              name: name,
              masterServiceId: masterServiceId,
              durationMinutes: durationMinutes,
              price: price,
              description: description,
            ),
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }
}

class _ServiceEditorSheet extends StatefulWidget {
  const _ServiceEditorSheet({
    required this.existing,
    required this.loadServiceCatalog,
    required this.onSave,
    required this.getErrorMessage,
  });

  final MerchantServiceItem? existing;
  final Future<List<ServiceCatalogCategory>> Function() loadServiceCatalog;
  final Future<bool> Function({
    required String name,
    required String masterServiceId,
    required int durationMinutes,
    required double price,
    required String description,
  })
  onSave;
  final String? Function() getErrorMessage;

  @override
  State<_ServiceEditorSheet> createState() => _ServiceEditorSheetState();
}

class _ServiceEditorSheetState extends State<_ServiceEditorSheet> {
  late final TextEditingController _durationCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;
  late Future<List<ServiceCatalogCategory>> _catalogFuture;
  String? _categoryId;
  String? _subcategoryId;
  String? _serviceId;
  bool _catalogSelectionInitialized = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _catalogFuture = widget.loadServiceCatalog();
    _durationCtrl = TextEditingController(
      text: (existing?.durationMinutes ?? 35).toString(),
    );
    _priceCtrl = TextEditingController(
      text: (existing?.price ?? 40).toStringAsFixed(0),
    );
    _descCtrl = TextEditingController(text: existing?.description ?? '');
  }

  @override
  void dispose() {
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _initializeCatalogSelection(List<ServiceCatalogCategory> categories) {
    if (_catalogSelectionInitialized || categories.isEmpty) return;
    _catalogSelectionInitialized = true;

    final existing = widget.existing;
    if (existing == null) {
      final firstCategory = categories.firstWhere(
        (category) => category.subcategories.any(
          (subcategory) => subcategory.services.isNotEmpty,
        ),
        orElse: () => categories.first,
      );
      _categoryId = firstCategory.id;
      if (firstCategory.subcategories.isEmpty) return;
      final firstSubcategory = firstCategory.subcategories.firstWhere(
        (subcategory) => subcategory.services.isNotEmpty,
        orElse: () => firstCategory.subcategories.first,
      );
      _subcategoryId = firstSubcategory.id;
      if (firstSubcategory.services.isNotEmpty) {
        _serviceId = firstSubcategory.services.first.id;
      }
      return;
    }

    final normalizedName = existing.name.trim().toLowerCase();
    for (final category in categories) {
      for (final subcategory in category.subcategories) {
        for (final service in subcategory.services) {
          if (service.id == existing.masterServiceId &&
              existing.masterServiceId.isNotEmpty) {
            _categoryId = category.id;
            _subcategoryId = subcategory.id;
            _serviceId = service.id;
            return;
          }
          if (service.name.trim().toLowerCase() == normalizedName) {
            _categoryId = category.id;
            _subcategoryId = subcategory.id;
            _serviceId = service.id;
            return;
          }
        }
      }
    }

    final categoryParts = existing.category
        .split('/')
        .map((part) => part.trim().toLowerCase())
        .toList();
    ServiceCatalogCategory? selectedCategory;
    for (final category in categories) {
      if (category.name.trim().toLowerCase() == categoryParts.firstOrNull) {
        selectedCategory = category;
        break;
      }
    }
    selectedCategory ??= categories.firstWhere(
      (category) => category.subcategories.any(
        (subcategory) => subcategory.services.isNotEmpty,
      ),
      orElse: () => categories.first,
    );
    _categoryId = selectedCategory.id;
    if (selectedCategory.subcategories.isEmpty) return;

    ServiceCatalogSubcategory? selectedSubcategory;
    if (categoryParts.length > 1) {
      for (final subcategory in selectedCategory.subcategories) {
        if (subcategory.name.trim().toLowerCase() == categoryParts[1]) {
          selectedSubcategory = subcategory;
          break;
        }
      }
    }
    selectedSubcategory ??= selectedCategory.subcategories.firstWhere(
      (subcategory) => subcategory.services.isNotEmpty,
      orElse: () => selectedCategory!.subcategories.first,
    );
    _subcategoryId = selectedSubcategory.id;
    if (selectedSubcategory.services.isNotEmpty) {
      _serviceId = selectedSubcategory.services.first.id;
    }
  }

  Widget _catalogFields(
    BuildContext context,
    AsyncSnapshot<List<ServiceCatalogCategory>> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final categories = snapshot.data ?? const <ServiceCatalogCategory>[];
    if (snapshot.hasError || categories.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Service catalog could not be loaded.',
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.textSecondary,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _catalogFuture = widget.loadServiceCatalog()),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    _initializeCatalogSelection(categories);
    ServiceCatalogCategory? selectedCategory;
    for (final category in categories) {
      if (category.id == _categoryId) selectedCategory = category;
    }
    ServiceCatalogSubcategory? selectedSubcategory;
    for (final subcategory in selectedCategory?.subcategories ?? const []) {
      if (subcategory.id == _subcategoryId) selectedSubcategory = subcategory;
    }
    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: _categoryId,
          decoration: const InputDecoration(labelText: 'Category'),
          isExpanded: true,
          items: categories
              .map(
                (category) => DropdownMenuItem<String>(
                  value: category.id,
                  child: Text(category.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _categoryId = value;
              _subcategoryId = null;
              _serviceId = null;
            });
          },
        ),
        SizedBox(height: 12.h),
        DropdownButtonFormField<String>(
          key: ValueKey<String>(
            'subcategory-${_categoryId ?? ''}-${_subcategoryId ?? ''}',
          ),
          value: _subcategoryId,
          decoration: const InputDecoration(labelText: 'Sub-Category'),
          isExpanded: true,
          items: (selectedCategory?.subcategories ?? const [])
              .map(
                (subcategory) => DropdownMenuItem<String>(
                  value: subcategory.id,
                  child: Text(
                    subcategory.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: selectedCategory == null
              ? null
              : (value) {
                  setState(() {
                    _subcategoryId = value;
                    _serviceId = null;
                  });
                },
        ),
        SizedBox(height: 12.h),
        DropdownButtonFormField<String>(
          key: ValueKey<String>(
            'service-${_categoryId ?? ''}-${_subcategoryId ?? ''}-${_serviceId ?? ''}',
          ),
          value: _serviceId,
          decoration: const InputDecoration(labelText: 'Service'),
          isExpanded: true,
          items: (selectedSubcategory?.services ?? const [])
              .map(
                (service) => DropdownMenuItem<String>(
                  value: service.id,
                  child: Text(service.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged:
              selectedSubcategory == null ||
                  selectedSubcategory.services.isEmpty
              ? null
              : (value) {
                  setState(() {
                    _serviceId = value;
                  });
                },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22.w,
          20.h,
          22.w,
          24.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'Add Studio Service' : 'Edit Service',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              FutureBuilder<List<ServiceCatalogCategory>>(
                future: _catalogFuture,
                builder: _catalogFields,
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (min)',
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price (₹)'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              if (_errorText != null) ...[
                SizedBox(height: 12.h),
                Text(
                  _errorText!,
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
                  final navigator = Navigator.of(context);
                  late final List<ServiceCatalogCategory> snapshot;
                  try {
                    snapshot = await _catalogFuture;
                  } catch (_) {
                    if (mounted) {
                      setState(() {
                        _errorText = 'Service catalog could not be loaded. Please retry.';
                      });
                    }
                    return;
                  }
                  if (!mounted) return;
                  _initializeCatalogSelection(snapshot);
                  if (_categoryId == null ||
                      _subcategoryId == null ||
                      _serviceId == null) {
                    setState(() {
                      _errorText =
                          'Select a category, sub-category, and service.';
                    });
                    return;
                  }
                  ServiceCatalogCategory? category;
                  for (final item in snapshot) {
                    if (item.id == _categoryId) category = item;
                  }
                  final subcategory = category?.subcategories
                      .where((item) => item.id == _subcategoryId)
                      .firstOrNull;
                  ServiceCatalogItem? selectedService;
                  for (final item in subcategory?.services ?? const []) {
                    if (item.id == _serviceId) selectedService = item;
                  }
                  if (category == null ||
                      subcategory == null ||
                      selectedService == null) {
                    setState(() {
                      _errorText =
                          'Select a category, sub-category, and service.';
                    });
                    return;
                  }
                  final durationMinutes = int.tryParse(
                    _durationCtrl.text.trim(),
                  );
                  final price = double.tryParse(_priceCtrl.text.trim());
                  if (selectedService.name.trim().isEmpty ||
                      durationMinutes == null ||
                      durationMinutes < 1 ||
                      durationMinutes > 480 ||
                      price == null ||
                      !price.isFinite ||
                      price <= 0) {
                    setState(() {
                      _errorText = 'Enter a service name, a valid price, and a duration from 1 to 480 minutes.';
                    });
                    return;
                  }
                  setState(() => _errorText = null);
                  final ok = await widget.onSave(
                    name: selectedService.name,
                    masterServiceId: selectedService.id,
                    durationMinutes: durationMinutes,
                    price: price,
                    description: _descCtrl.text,
                  );
                  if (!mounted) return;
                  if (ok) {
                    AppToast.success(
                      widget.existing == null
                          ? 'Service added successfully.'
                          : 'Service updated successfully.',
                    );
                    navigator.pop();
                  } else {
                    final message =
                        widget.getErrorMessage() ?? 'Unable to save service.';
                    AppToast.error(message);
                    setState(() {
                      _errorText = message;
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
    );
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
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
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
                      [
                        service.category,
                        if (service.subcategoryName.isNotEmpty)
                          service.subcategoryName,
                        '${service.durationMinutes} min',
                        '₹${service.price.toStringAsFixed(0)}',
                      ].join(' · '),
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
