import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Bottom sheet allowing the salon merchant to toggle offered services before verification completes.
class EditServicesSheet extends StatefulWidget {
  const EditServicesSheet({
    super.key,
    required this.serviceCatalog,
    required this.initialSelected,
    required this.onSave,
  });

  final Future<List<ServiceCatalogCategory>> serviceCatalog;
  final List<String> initialSelected;
  final Future<bool> Function(List<String>) onSave;

  @override
  State<EditServicesSheet> createState() => _EditServicesSheetState();
}

class _EditServicesSheetState extends State<EditServicesSheet> {
  late final Set<String> _selected;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelected);
  }

  Widget _serviceChip(String service) {
    return FilterChip(
      label: Text(service),
      selected: _selected.contains(service),
      onSelected: _isSaving
          ? null
          : (checked) {
              setState(() {
                if (checked && _selected.length >= 50) {
                  _saveError = 'Select up to 50 services.';
                  return;
                }
                _saveError = null;
                if (checked) {
                  _selected.add(service);
                } else {
                  _selected.remove(service);
                }
              });
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Select Studio Services',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Flexible(
              child: FutureBuilder<List<ServiceCatalogCategory>>(
                future: widget.serviceCatalog,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final categories = snapshot.data ?? const [];
                  if (categories.isEmpty) {
                    return const Center(
                      child: Text('Service catalog could not be loaded.'),
                    );
                  }
                  final catalogNames = {
                    for (final category in categories)
                      for (final subcategory in category.subcategories)
                        for (final service in subcategory.services)
                          service.name,
                  };
                  final previous = _selected.where(
                    (name) => !catalogNames.contains(name),
                  );
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (previous.isNotEmpty) ...[
                          const Text('Previously selected services'),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: previous.map(_serviceChip).toList(),
                          ),
                        ],
                        ...categories.map((category) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.name,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.body.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColorConstants.textPrimary,
                                  ),
                                ),
                                ...category.subcategories.map(
                                  (subcategory) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(top: 8.h),
                                        child: Text(
                                          subcategory.name,
                                          style: TextStyle(
                                            fontSize: AppFontSizes.caption.sp,
                                            color:
                                                AppColorConstants.textSecondary,
                                          ),
                                        ),
                                      ),
                                      Wrap(
                                        spacing: 8.w,
                                        runSpacing: 8.h,
                                        children: subcategory.services
                                            .map(
                                              (item) => _serviceChip(item.name),
                                            )
                                            .toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (_saveError != null) ...[
              SizedBox(height: 10.h),
              Text(
                _saveError!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      setState(() {
                        _isSaving = true;
                        _saveError = null;
                      });
                      final saved = await widget.onSave(_selected.toList());
                      if (!mounted) return;
                      if (saved) {
                        Navigator.of(context).pop();
                      } else {
                        setState(() {
                          _isSaving = false;
                          _saveError =
                              'Unable to save services. Please try again.';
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
              child: _isSaving
                  ? SizedBox(
                      width: 20.r,
                      height: 20.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColorConstants.white,
                      ),
                    )
                  : Text('Save (${_selected.length})'),
            ),
          ],
        ),
      ),
    );
  }
}
