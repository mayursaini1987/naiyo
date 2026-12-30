import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/utils/stylist_assignment_validator.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';

/// Opens a modal bottom sheet allowing the merchant to assign an available
/// stylist and accept a pending "Any Stylist" booking request on the current
/// screen.
Future<void> showAssignStylistSheet({
  required BuildContext context,
  required MerchantBooking booking,
  required Future<List<MerchantStaffMember>> Function() loadStaff,
  required Future<List<MerchantBooking>> Function() loadBookings,
  required Future<bool> Function(MerchantStaffMember staff) onAssignAndAccept,
  required String? Function() getErrorMessage,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.cardSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => AssignStylistSheet(
      booking: booking,
      loadStaff: loadStaff,
      loadBookings: loadBookings,
      onAssignAndAccept: onAssignAndAccept,
      getErrorMessage: getErrorMessage,
    ),
  );
}

class AssignStylistSheet extends StatefulWidget {
  const AssignStylistSheet({
    super.key,
    required this.booking,
    required this.loadStaff,
    required this.loadBookings,
    required this.onAssignAndAccept,
    required this.getErrorMessage,
  });

  final MerchantBooking booking;
  final Future<List<MerchantStaffMember>> Function() loadStaff;
  final Future<List<MerchantBooking>> Function() loadBookings;
  final Future<bool> Function(MerchantStaffMember staff) onAssignAndAccept;
  final String? Function() getErrorMessage;

  @override
  State<AssignStylistSheet> createState() => _AssignStylistSheetState();
}

class _AssignStylistSheetState extends State<AssignStylistSheet> {
  List<MerchantStaffMember> _staff = const [];
  List<MerchantBooking> _latestBookings = const [];
  Map<String, StylistAssignmentValidationResult> _availabilityByStaffId =
      const {};
  MerchantStaffMember? _selected;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _bookingTimeError;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Map<String, StylistAssignmentValidationResult> _computeAvailability(
    List<MerchantStaffMember> staffList,
    List<MerchantBooking> bookingsList,
  ) {
    final map = <String, StylistAssignmentValidationResult>{};
    for (final member in staffList) {
      map[member.id] = StylistAssignmentValidator.validate(
        booking: widget.booking,
        stylist: member,
        latestStaff: staffList,
        latestBookings: bookingsList,
      );
    }
    return map;
  }

  Future<void> _fetchStaff() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.loadStaff(),
        widget.loadBookings(),
      ]);
      if (!mounted) return;
      final staffList = results[0] as List<MerchantStaffMember>;
      final bookingsList = results[1] as List<MerchantBooking>;
      final pastError = StylistAssignmentValidator.validateBookingDateTime(
        widget.booking,
      );
      setState(() {
        _staff = staffList;
        _latestBookings = bookingsList;
        _availabilityByStaffId = _computeAvailability(staffList, bookingsList);
        _bookingTimeError = pastError;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Unable to load stylists and availability. Please try again.';
      });
    }
  }

  Future<void> _confirm() async {
    final staff = _selected;
    if (staff == null) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    // Re-fetch fresh staff and bookings from the database at click time so
    // we only assign to someone who is actually available right now.
    List<MerchantStaffMember> freshStaff;
    List<MerchantBooking> freshBookings;
    try {
      final results = await Future.wait([
        widget.loadStaff(),
        widget.loadBookings(),
      ]);
      freshStaff = results[0] as List<MerchantStaffMember>;
      freshBookings = results[1] as List<MerchantBooking>;
    } catch (_) {
      if (!mounted) return;
      const message =
          'Unable to verify live stylist availability. Please try again.';
      setState(() {
        _isSubmitting = false;
        _error = message;
      });
      return;
    }

    if (!mounted) return;

    final availabilityMap = _computeAvailability(freshStaff, freshBookings);
    final pastError = StylistAssignmentValidator.validateBookingDateTime(
      widget.booking,
    );
    final validation = StylistAssignmentValidator.validate(
      booking: widget.booking,
      stylist: staff,
      latestStaff: freshStaff,
      latestBookings: freshBookings,
    );

    setState(() {
      _staff = freshStaff;
      _latestBookings = freshBookings;
      _availabilityByStaffId = availabilityMap;
      _bookingTimeError = pastError;
      _selected = validation.resolvedStaff ?? _selected;
    });

    if (!validation.isValid) {
      final message =
          validation.reason ??
          '${staff.name} is not available for ${widget.booking.timeLabel}.';
      setState(() {
        _isSubmitting = false;
        _error = message;
      });
      return;
    }

    final resolvedStaff = validation.resolvedStaff ?? staff;
    final ok = await widget.onAssignAndAccept(resolvedStaff);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) {
      Navigator.of(context).pop();
      AppToast.success(
        'Assigned to ${resolvedStaff.name} and booking accepted.',
      );
    } else {
      final message =
          widget.getErrorMessage() ?? 'Unable to accept booking request.';
      setState(() {
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            20.h,
            24.w,
            20.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Assign a Stylist',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${widget.booking.customerName} requested Any stylist (${widget.booking.timeLabel}). Assign a stylist to confirm this booking.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              if (_bookingTimeError != null) ...[
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColorConstants.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 16.r,
                        color: AppColorConstants.error,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _bookingTimeError!,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 28.h),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppColorConstants.primary,
                    ),
                  ),
                )
              else if (_staff.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Column(
                    children: [
                      Text(
                        _error ??
                            'No stylists found. Add a stylist before accepting this booking.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TextButton(
                        onPressed: _fetchStaff,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _staff.length,
                    separatorBuilder: (_, _) => SizedBox(height: 8.h),
                    itemBuilder: (_, index) {
                      final member = _staff[index];
                      final isSelected = _selected?.id == member.id;
                      final role = member.roleDesignation.trim().isNotEmpty
                          ? member.roleDesignation.trim()
                          : member.specialty.trim();
                      final availability =
                          _availabilityByStaffId[member.id] ??
                          StylistAssignmentValidator.validate(
                            booking: widget.booking,
                            stylist: member,
                            latestStaff: _staff,
                            latestBookings: _latestBookings,
                          );
                      final isAvailable = availability.isValid;
                      final badgeColor = isAvailable
                          ? AppColorConstants.success
                          : AppColorConstants.error;
                      final badgeBg = isAvailable
                          ? AppColorConstants.success.withValues(alpha: 0.12)
                          : AppColorConstants.error.withValues(alpha: 0.1);
                      return InkWell(
                        borderRadius: BorderRadius.circular(14.r),
                        onTap: () => setState(() {
                          _selected = member;
                          _error = null;
                        }),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColorConstants.secondaryContainer
                                : AppColorConstants.surface,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isSelected
                                  ? (isAvailable
                                        ? AppColorConstants.primary
                                        : AppColorConstants.error)
                                  : AppColorConstants.border,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18.r,
                                backgroundColor: isSelected
                                    ? AppColorConstants.primary
                                    : AppColorConstants.secondaryContainer,
                                child: Text(
                                  member.name.trim().isEmpty
                                      ? '?'
                                      : member.name.trim()[0].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: AppFontSizes.body.sp,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppColorConstants.white
                                        : AppColorConstants.primary,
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
                                              fontWeight: FontWeight.w600,
                                              color: isAvailable
                                                  ? AppColorConstants.textPrimary
                                                  : AppColorConstants
                                                        .textSecondary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 2.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeBg,
                                            borderRadius: BorderRadius.circular(
                                              10.r,
                                            ),
                                          ),
                                          child: Text(
                                            availability.badgeLabel,
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w600,
                                              color: badgeColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (role.isNotEmpty)
                                      Text(
                                        role,
                                        style: TextStyle(
                                          fontSize: AppFontSizes.caption.sp,
                                          color:
                                              AppColorConstants.textSecondary,
                                        ),
                                      ),
                                    if (!isAvailable &&
                                        availability.reason != null) ...[
                                      SizedBox(height: 2.h),
                                      Text(
                                        availability.reason!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: AppColorConstants.error,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isSelected
                                    ? (isAvailable
                                          ? AppColorConstants.primary
                                          : AppColorConstants.error)
                                    : AppColorConstants.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              if (_error != null && _staff.isNotEmpty) ...[
                SizedBox(height: 10.h),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed:
                    (_selected == null || _isSubmitting) ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: _isSubmitting
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.r,
                          color: AppColorConstants.white,
                        ),
                      )
                    : const Text('Assign & Accept'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
