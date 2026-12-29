import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/staff_role_designation.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/controllers/merchant_staff_services_controller.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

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
        onPressed: () => _openStaffSheet(context),
        backgroundColor: AppColorConstants.primary,
        foregroundColor: AppColorConstants.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Staff'),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.staff.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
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
                  border: Border.all(color: AppColorConstants.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColorConstants.shadowLight,
                      blurRadius: 10.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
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
                            'Government ID and photo are accepted on owner submission',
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
                      if (!context.mounted) return;
                      if (ok) {
                        AppToast.success('Staff availability updated.');
                      } else {
                        AppToast.error(
                          controller.errorMessage.value ??
                              'Unable to update staff status.',
                        );
                      }
                    },
                    onEdit: () => _openStaffSheet(context, existing: member),
                    onRemove: () async {
                      final ok = await controller.removeStaff(member.id);
                      if (!context.mounted) return;
                      if (ok) {
                        AppToast.success('Staff member removed.');
                      } else {
                        AppToast.error(
                          controller.errorMessage.value ??
                              'Unable to remove staff member.',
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

  Future<void> _openStaffSheet(
    BuildContext context, {
    MerchantStaffMember? existing,
  }) async {
    await Future.wait<void>([
      controller.loadStaffRoleDesignations(),
      controller.loadSalonShiftLabel(),
    ]);
    if (!context.mounted) return;
    if (controller.roleDesignations.isEmpty && existing == null) {
      AppToast.error(
        controller.roleCatalogErrorMessage.value ??
            'No staff roles are available right now.',
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _StaffEditorSheet(
        existing: existing,
        defaultShiftLabel: controller.salonShiftLabel.value,
        roleOptions: controller.roleDesignations.toList(growable: false),
        categories: controller.serviceCategories.toList(growable: false),
        catalogError: controller.catalogErrorMessage.value,
        onSave:
            ({
              required String name,
              required String roleDesignationId,
              required String roleDesignation,
              required String specialty,
              List<String>? specialtyCategoryIds,
              required int experienceYears,
              required String shiftLabel,
              required bool isIdVerified,
              required bool isSelfieVerified,
              required String govIdType,
              required String govIdNumber,
              PickedStudioMedia? photo,
              PickedStudioMedia? govIdDocument,
            }) => controller.addStaff(
              id: existing?.id,
              name: name,
              roleDesignationId: roleDesignationId,
              roleDesignation: roleDesignation,
              specialty: specialty,
              specialtyCategoryIds: specialtyCategoryIds,
              experienceYears: experienceYears,
              shiftLabel: shiftLabel,
              isIdVerified: isIdVerified,
              isSelfieVerified: isSelfieVerified,
              govIdType: govIdType,
              govIdNumber: govIdNumber,
              photo: photo,
              govIdDocument: govIdDocument,
            ),
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }
}

class _StaffEditorSheet extends StatefulWidget {
  const _StaffEditorSheet({
    required this.existing,
    this.defaultShiftLabel,
    required this.roleOptions,
    required this.categories,
    required this.catalogError,
    required this.onSave,
    required this.getErrorMessage,
  });

  final MerchantStaffMember? existing;
  final String? defaultShiftLabel;
  final List<StaffRoleDesignation> roleOptions;
  final List<ServiceCatalogCategory> categories;
  final String? catalogError;
  final Future<bool> Function({
    required String name,
    required String roleDesignationId,
    required String roleDesignation,
    required String specialty,
    List<String>? specialtyCategoryIds,
    required int experienceYears,
    required String shiftLabel,
    required bool isIdVerified,
    required bool isSelfieVerified,
    required String govIdType,
    required String govIdNumber,
    PickedStudioMedia? photo,
    PickedStudioMedia? govIdDocument,
  })
  onSave;
  final String? Function() getErrorMessage;

  @override
  State<_StaffEditorSheet> createState() => _StaffEditorSheetState();
}

class _StaffEditorSheetState extends State<_StaffEditorSheet> {
  late final TextEditingController _nameCtrl;
  late String _roleDesignationId;
  late final Set<String> _specialtyCategoryIds;
  bool _specialtyCategoriesTouched = false;
  late final TextEditingController _shiftCtrl;
  late int _expYears;
  static const List<String> _govIdTypeOptions = [
    'Aadhaar Card',
    'PAN Card',
    'Passport',
    'Driving Licence',
    'Voter ID',
    'Other',
  ];
  late String _govIdType;
  late final TextEditingController _idNumberCtrl;
  PickedStudioMedia? _photo;
  PickedStudioMedia? _document;
  bool _saving = false;
  String? _errorText;

  StaffRoleDesignation? get _selectedRole => widget.roleOptions
      .where((role) => role.id == _roleDesignationId)
      .firstOrNull;

  String? get _selectedRoleId {
    if (_selectedRole != null) return _selectedRole!.id;
    if (widget.existing?.roleDesignationId == _roleDesignationId) {
      return _roleDesignationId;
    }
    return null;
  }

  String get _selectedRoleName =>
      _selectedRole?.name ?? widget.existing?.roleDesignation ?? '';

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _roleDesignationId =
        existing?.roleDesignationId ??
        widget.roleOptions
            .where((role) => role.name == existing?.roleDesignation)
            .map((role) => role.id)
            .firstOrNull ??
        existing?.roleDesignation ??
        '';
    if (_roleDesignationId.isEmpty && widget.roleOptions.length == 1) {
      _roleDesignationId = widget.roleOptions.single.id;
    }
    final existingCategoryIds =
        existing?.specialtyCategoryIds ?? const <String>[];
    if (existingCategoryIds.isNotEmpty) {
      _specialtyCategoryIds = {...existingCategoryIds};
    } else {
      final existingSpecialtyTokens = (existing?.specialty ?? '')
          .split(RegExp(r'[,;]'))
          .map((value) => value.trim().toLowerCase())
          .where((value) => value.isNotEmpty)
          .toSet();
      _specialtyCategoryIds = widget.categories
          .where(
            (category) =>
                existingSpecialtyTokens.contains(category.name.toLowerCase()),
          )
          .map((category) => category.id)
          .toSet();
    }
    final salonShift = widget.defaultShiftLabel?.trim() ?? '';
    final existingShift = existing?.shiftLabel.trim() ?? '';
    _shiftCtrl = TextEditingController(
      text: existingShift.isNotEmpty
          ? existingShift
          : (salonShift.isNotEmpty ? salonShift : '09:30 AM – 09:30 PM'),
    );
    _expYears = existing?.experienceYears ?? 3;
    _govIdType = existing?.govIdType.trim() ?? '';
    _idNumberCtrl = TextEditingController(text: existing?.govIdNumber ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shiftCtrl.dispose();
    _idNumberCtrl.dispose();
    super.dispose();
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
                widget.existing == null
                    ? 'Add Barber / Stylist'
                    : 'Edit Staff Member',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                initialValue: _roleDesignationId.isEmpty
                    ? null
                    : _roleDesignationId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Role / Designation',
                ),
                hint: const Text(
                  'Choose a role / designation',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                items: [
                  ...widget.roleOptions.map(
                    (role) => DropdownMenuItem<String>(
                      value: role.id,
                      child: Text(
                        role.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (_roleDesignationId.isNotEmpty && _selectedRole == null)
                    DropdownMenuItem<String>(
                      value: _roleDesignationId,
                      child: Text(
                        '$_selectedRoleName (legacy)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _roleDesignationId = value ?? ''),
              ),
              SizedBox(height: 12.h),
              Text(
                'Speciality categories',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'Choose from the service categories offered by your studio.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              if (widget.catalogError != null) ...[
                SizedBox(height: 6.h),
                Text(
                  widget.catalogError!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              if (widget.categories.isEmpty)
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Service categories are unavailable.'),
                )
              else ...[
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Select all',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  value: widget.categories.every(
                    (category) => _specialtyCategoryIds.contains(category.id),
                  ),
                  onChanged: (checked) => setState(() {
                    _specialtyCategoriesTouched = true;
                    if (checked == true) {
                      _specialtyCategoryIds.addAll(
                        widget.categories.map((category) => category.id),
                      );
                    } else {
                      _specialtyCategoryIds.removeAll(
                        widget.categories.map((category) => category.id),
                      );
                    }
                  }),
                ),
                Divider(height: 1.h, color: AppColorConstants.border),
                ...widget.categories.map(
                  (category) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(category.name),
                    value: _specialtyCategoryIds.contains(category.id),
                    onChanged: (checked) => setState(() {
                      _specialtyCategoriesTouched = true;
                      if (checked == true) {
                        _specialtyCategoryIds.add(category.id);
                      } else {
                        _specialtyCategoryIds.remove(category.id);
                      }
                    }),
                  ),
                ),
              ],
              if ((widget.existing?.specialty ?? '').isNotEmpty &&
                  _specialtyCategoryIds.isEmpty &&
                  !_specialtyCategoriesTouched)
                Text(
                  'Current speciality: ${widget.existing!.specialty}. Choose categories to replace it.',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              SizedBox(height: 12.h),
              TextField(
                controller: _shiftCtrl,
                decoration: InputDecoration(
                  labelText: 'Shift Hours',
                  helperText:
                      (widget.defaultShiftLabel?.trim().isNotEmpty ?? false)
                      ? 'Salon hours: ${widget.defaultShiftLabel!.trim()}'
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if ((widget.defaultShiftLabel?.trim().isNotEmpty ?? false) &&
                  _shiftCtrl.text.trim() !=
                      widget.defaultShiftLabel!.trim()) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 2.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => setState(
                      () => _shiftCtrl.text = widget.defaultShiftLabel!.trim(),
                    ),
                    icon: Icon(Icons.sync_rounded, size: 16.r),
                    label: Text(
                      'Match salon hours (${widget.defaultShiftLabel!.trim()})',
                      style: TextStyle(fontSize: AppFontSizes.caption.sp),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Experience (years):',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.all(6.r),
                    onPressed: _expYears > 0
                        ? () => setState(() => _expYears--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Text(
                      '$_expYears yrs',
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.all(6.r),
                    onPressed: () => setState(() => _expYears++),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                initialValue: _govIdType.isEmpty ? null : _govIdType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Government ID type',
                ),
                hint: const Text(
                  'Select government ID type',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                items: [
                  ..._govIdTypeOptions.map(
                    (type) => DropdownMenuItem<String>(
                      value: type,
                      child: Text(
                        type,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (_govIdType.isNotEmpty &&
                      !_govIdTypeOptions.contains(_govIdType))
                    DropdownMenuItem<String>(
                      value: _govIdType,
                      child: Text(
                        '$_govIdType (legacy)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _govIdType = value ?? ''),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _idNumberCtrl,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Government ID number',
                ),
              ),
              _mediaButton(
                'Government ID image',
                _document,
                widget.existing?.govIdDocUrl,
                true,
              ),
              _mediaButton(
                'Staff photo',
                _photo,
                widget.existing?.photoUrl,
                false,
              ),
              const Text(
                'Submitted details are automatically accepted by the studio.',
              ),
              if (_errorText != null) ...[
                SizedBox(height: 8.h),
                Text(
                  _errorText!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              ElevatedButton(
                onPressed: _saving
                    ? null
                    : () async {
                        if (_nameCtrl.text.trim().isEmpty ||
                            _roleDesignationId.trim().isEmpty ||
                            _govIdType.trim().isEmpty ||
                            _idNumberCtrl.text.trim().isEmpty ||
                            (_document == null &&
                                (widget.existing?.govIdDocUrl.isEmpty ??
                                    true)) ||
                            (_photo == null &&
                                (widget.existing?.photoUrl.isEmpty ?? true))) {
                          setState(
                            () => _errorText = _nameCtrl.text.trim().isEmpty
                                ? 'Enter the staff member name.'
                                : _roleDesignationId.trim().isEmpty
                                ? 'Choose a role / designation.'
                                : _govIdType.trim().isEmpty
                                ? 'Choose a government ID type.'
                                : 'Enter the ID details and upload both images.',
                          );
                          return;
                        }
                        final navigator = Navigator.of(context);
                        setState(() {
                          _errorText = null;
                          _saving = true;
                        });
                        final ok = await widget.onSave(
                          name: _nameCtrl.text,
                          roleDesignationId: _selectedRoleId ?? '',
                          roleDesignation: _selectedRoleName,
                          specialty: _specialtyCategoriesTouched
                              ? widget.categories
                                    .where(
                                      (category) => _specialtyCategoryIds
                                          .contains(category.id),
                                    )
                                    .map((category) => category.name)
                                    .join(', ')
                              : widget.existing?.specialty ?? '',
                          specialtyCategoryIds: _specialtyCategoriesTouched
                              ? _specialtyCategoryIds.toList(growable: false)
                              : _specialtyCategoryIds.isNotEmpty
                              ? _specialtyCategoryIds.toList(growable: false)
                              : null,
                          experienceYears: _expYears,
                          shiftLabel: _shiftCtrl.text,
                          isIdVerified: true,
                          isSelfieVerified: true,
                          govIdType: _govIdType,
                          govIdNumber: _idNumberCtrl.text,
                          photo: _photo,
                          govIdDocument: _document,
                        );
                        if (!mounted) return;
                        setState(() => _saving = false);
                        if (ok) {
                          AppToast.success(
                            widget.existing == null
                                ? 'Staff member added successfully.'
                                : 'Staff member updated successfully.',
                          );
                          navigator.pop();
                        } else {
                          final message =
                              widget.getErrorMessage() ??
                              'Unable to save staff member.';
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
                child: const Text('Save Staff Member'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mediaButton(
    String label,
    PickedStudioMedia? picked,
    String? existing,
    bool isDocument,
  ) {
    final selected =
        picked?.filename ??
        ((existing?.isNotEmpty ?? false)
            ? 'Previously uploaded'
            : 'No image selected');
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: OutlinedButton.icon(
        onPressed: _saving
            ? null
            : () async {
                final picker = Get.isRegistered<StudioMediaPickerService>()
                    ? Get.find<StudioMediaPickerService>()
                    : DefaultStudioMediaPickerService();
                try {
                  final image = await picker.pickSingleFromGallery();
                  if (!mounted || image == null) return;
                  if (image.bytes.length > 4 * 1024 * 1024) {
                    setState(
                      () => _errorText = 'Image must be smaller than 4 MB.',
                    );
                    return;
                  }
                  setState(() {
                    _errorText = null;
                    if (isDocument) {
                      _document = image;
                    } else {
                      _photo = image;
                    }
                  });
                } catch (_) {
                  if (mounted) {
                    setState(() => _errorText = 'Unable to select image.');
                  }
                }
              },
        icon: const Icon(Icons.upload_file_rounded),
        label: Text('$label · $selected', overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

class _StaffRosterCard extends StatelessWidget {
  const _StaffRosterCard({
    required this.member,
    required this.onToggleFloor,
    required this.onEdit,
    required this.onRemove,
  });

  final MerchantStaffMember member;
  final VoidCallback onToggleFloor;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final roleText = member.roleDesignation.trim();
    final initial = member.name.trim().isNotEmpty
        ? member.name.trim()[0].toUpperCase()
        : 'S';
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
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
                  initial,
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
                        Flexible(
                          child: Text(
                            member.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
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
                    if (roleText.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        roleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.primary,
                        ),
                      ),
                    ],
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
          Divider(height: 1.h, color: AppColorConstants.border),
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
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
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
              SizedBox(width: 4.w),
              IconButton(
                tooltip: 'Edit staff',
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                onPressed: onEdit,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18.r,
                  color: AppColorConstants.primary,
                ),
              ),
              IconButton(
                tooltip: 'Remove staff',
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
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
