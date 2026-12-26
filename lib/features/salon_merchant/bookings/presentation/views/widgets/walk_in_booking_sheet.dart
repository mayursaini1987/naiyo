import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/arrival_date_time_utils.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/walk_in_client_lookup.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';

/// Opens the reusable Walk-In booking modal sheet using [controller].
void showWalkInBookingSheet(
  BuildContext context,
  MerchantBookingsController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.cardSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => WalkInBookingSheet(
      loadServices: controller.loadServices,
      loadStaff: controller.loadStaff,
      lookupClientByPhone: controller.findClientByPhoneNumber,
      onSave: ({
        required String customerName,
        required String customerPhone,
        required String serviceName,
        required String barberName,
        required double price,
        required DateTime scheduledAt,
        required int totalMinutes,
        required String studioServiceId,
        required String masterServiceId,
      }) =>
          controller.createWalkInBooking(
            customerName: customerName,
            customerPhone: customerPhone,
            serviceName: serviceName,
            barberName: barberName,
            price: price,
            scheduledAt: scheduledAt,
            totalMinutes: totalMinutes,
            studioServiceId: studioServiceId,
            masterServiceId: masterServiceId,
          ),
      getErrorMessage: () => controller.errorMessage.value,
    ),
  );
}

/// Modal bottom sheet for adding a walk-in client booking.
class WalkInBookingSheet extends StatefulWidget {
  const WalkInBookingSheet({
    super.key,
    required this.onSave,
    required this.loadServices,
    required this.loadStaff,
    required this.lookupClientByPhone,
    required this.getErrorMessage,
  });

  final Future<bool> Function({
    required String customerName,
    required String customerPhone,
    required String serviceName,
    required String barberName,
    required double price,
    required DateTime scheduledAt,
    required int totalMinutes,
    required String studioServiceId,
    required String masterServiceId,
  }) onSave;
  final Future<List<MerchantServiceItem>> Function() loadServices;
  final Future<List<MerchantStaffMember>> Function() loadStaff;
  final Future<WalkInClientLookup> Function(String phoneNumber)
      lookupClientByPhone;
  final String? Function() getErrorMessage;

  @override
  State<WalkInBookingSheet> createState() => _WalkInBookingSheetState();
}

class _WalkInBookingSheetState extends State<WalkInBookingSheet> {
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _timeCtrl;
  late final TextEditingController _priceCtrl;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late Future<List<MerchantServiceItem>> _servicesFuture;
  late Future<List<MerchantStaffMember>> _staffFuture;

  bool _isSearchingClient = false;
  bool _isClientNameReadOnly = false;
  bool? _clientMatched;
  String? _clientLookupMessage;
  int _clientLookupToken = 0;

  List<MerchantServiceItem> _services = const [];
  String? _serviceId;
  bool _serviceSelectionInitialized = false;

  List<MerchantStaffMember> _staff = const [];
  String? _selectedStaffId;
  bool _staffSelectionInitialized = false;

  double? _selectedPrice;
  int? _selectedDurationMinutes;
  String? _studioServiceId;
  String? _priceError;

  String? _validationError;

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController();
    _nameCtrl = TextEditingController();
    _priceCtrl = TextEditingController();

    final defaultArrival = nextArrivalSlot();
    _selectedDate = DateUtils.dateOnly(defaultArrival);
    _selectedTime = TimeOfDay(
      hour: defaultArrival.hour,
      minute: defaultArrival.minute,
    );
    _dateCtrl = TextEditingController(text: formatArrivalDate(_selectedDate));
    _timeCtrl = TextEditingController(text: formatArrivalTime(defaultArrival));
    _servicesFuture = _startServicesLoad();
    _staffFuture = _startStaffLoad();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _nameCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<List<MerchantStaffMember>> _startStaffLoad() {
    final future = widget.loadStaff();
    future
        .then((staff) {
          if (!mounted || _staffSelectionInitialized || staff.isEmpty) return;
          setState(() {
            _applyStaffSelection(staff);
          });
        })
        .catchError((Object _) {});
    return future;
  }

  void _applyStaffSelection(List<MerchantStaffMember> staff) {
    _staff = staff;
    if (_staffSelectionInitialized || staff.isEmpty) return;
    _staffSelectionInitialized = true;
    _selectedStaffId = _staffOptionKey(staff.first);
  }

  String _staffOptionKey(MerchantStaffMember member) {
    return member.id.trim().isNotEmpty ? member.id.trim() : member.name.trim();
  }

  String? _findSelectedStaffName() {
    final selectedId = _selectedStaffId;
    if (selectedId == null) return null;
    for (final member in _staff) {
      if (_staffOptionKey(member) == selectedId) {
        return member.name.trim();
      }
    }
    return null;
  }

  void _retryStaff() {
    setState(() {
      _staffSelectionInitialized = false;
      _staff = const [];
      _selectedStaffId = null;
      _staffFuture = _startStaffLoad();
    });
  }

  Future<List<MerchantServiceItem>> _startServicesLoad() {
    final future = widget.loadServices();
    future
        .then((services) {
          final offered = services
              .where(
                (service) => service.isActive && service.name.trim().isNotEmpty,
              )
              .toList(growable: false);
          if (!mounted || _serviceSelectionInitialized || offered.isEmpty) {
            return;
          }
          setState(() {
            _applyServiceSelection(offered);
          });
        })
        .catchError((Object _) {});
    return future;
  }

  void _retryServices() {
    setState(() {
      _serviceSelectionInitialized = false;
      _services = const [];
      _serviceId = null;
      _resetPriceState();
      _servicesFuture = _startServicesLoad();
    });
  }

  void _applyServiceSelection(List<MerchantServiceItem> services) {
    _services = services;
    if (_serviceSelectionInitialized || services.isEmpty) return;
    _serviceSelectionInitialized = true;
    _selectService(services.first);
  }

  void _selectService(MerchantServiceItem service) {
    _serviceId = _serviceOptionKey(service);
    _studioServiceId = service.id.trim().isNotEmpty ? service.id.trim() : null;
    if (service.price.isFinite && service.price > 0) {
      _selectedPrice = service.price;
      _selectedDurationMinutes =
          service.durationMinutes > 0 ? service.durationMinutes : 35;
      _priceCtrl.text = _formatPrice(service.price);
      _priceError = null;
    } else {
      _selectedPrice = null;
      _selectedDurationMinutes = null;
      _priceCtrl.clear();
      _priceError = 'Price is unavailable for the selected service.';
    }
  }

  String _serviceOptionKey(MerchantServiceItem service) {
    return service.id.trim().isNotEmpty
        ? service.id.trim()
        : service.masterServiceId.trim().isNotEmpty
            ? service.masterServiceId.trim()
            : service.name.trim();
  }

  MerchantServiceItem? _findSelectedService() {
    final selectedId = _serviceId;
    if (selectedId == null) return null;
    for (final service in _services) {
      if (_serviceOptionKey(service) == selectedId) {
        return service;
      }
    }
    return null;
  }

  void _resetPriceState() {
    _priceCtrl.clear();
    _selectedPrice = null;
    _selectedDurationMinutes = null;
    _studioServiceId = null;
    _priceError = null;
  }

  String _formatPrice(double price) {
    if (!price.isFinite) return '';
    return price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
  }

  DateTime _combinedArrival(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickArrivalDate() async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final initialDate = _selectedDate.isBefore(today) ? today : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null || !mounted) return;

    final dateOnly = DateUtils.dateOnly(picked);
    final combined = _combinedArrival(dateOnly, _selectedTime);
    setState(() {
      _selectedDate = dateOnly;
      _dateCtrl.text = formatArrivalDate(dateOnly);
      if (isCurrentOrFutureArrival(combined)) {
        _validationError = null;
      } else {
        _validationError =
            'Arrival time is in the past. Select a current or future time.';
      }
    });
  }

  Future<void> _pickArrivalTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked == null || !mounted) return;

    final combined = _combinedArrival(_selectedDate, picked);
    if (!isCurrentOrFutureArrival(combined)) {
      setState(() {
        _validationError =
            'Arrival time cannot be in the past. Select a current or future time.';
      });
      return;
    }
    setState(() {
      _selectedTime = picked;
      _timeCtrl.text = formatArrivalTime(combined);
      _validationError = null;
    });
  }

  void _onPhoneChanged(String _) {
    if (_clientMatched == null &&
        !_isClientNameReadOnly &&
        _clientLookupMessage == null) {
      return;
    }
    setState(() {
      _clientMatched = null;
      _isClientNameReadOnly = false;
      _clientLookupMessage = null;
    });
  }

  Future<void> _searchClientByPhone() async {
    final phone = _phoneCtrl.text.trim();
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty || digits.length < 7 || digits.length > 15) {
      setState(() {
        _clientMatched = false;
        _isClientNameReadOnly = false;
        _clientLookupMessage = 'Enter a valid client phone number to search.';
      });
      return;
    }

    final token = ++_clientLookupToken;
    setState(() {
      _isSearchingClient = true;
      _clientLookupMessage = null;
      _validationError = null;
    });

    try {
      final result = await widget.lookupClientByPhone(phone);
      if (!mounted || token != _clientLookupToken) return;
      if (result.found) {
        _nameCtrl.text = result.name ?? '';
        setState(() {
          _isSearchingClient = false;
          _clientMatched = true;
          _isClientNameReadOnly = true;
          _clientLookupMessage = 'Existing client found.';
        });
      } else {
        setState(() {
          _isSearchingClient = false;
          _clientMatched = false;
          _isClientNameReadOnly = false;
          _clientLookupMessage =
              'No existing client found. Enter the client name below.';
        });
      }
    } catch (error) {
      if (!mounted || token != _clientLookupToken) return;
      final message = error is StateError
          ? error.message.toString()
          : 'Unable to search client by phone number.';
      setState(() {
        _isSearchingClient = false;
        _clientMatched = false;
        _isClientNameReadOnly = false;
        _clientLookupMessage = message.trim().isEmpty
            ? 'Unable to search client by phone number.'
            : message;
      });
    }
  }

  Future<void> _submitWalkIn() async {
    final selectedService = _findSelectedService();
    if (selectedService == null) {
      setState(() {
        _validationError = 'Select a service.';
      });
      return;
    }

    final selectedServiceName = selectedService.name.trim();
    final studioServiceId = _studioServiceId;
    final price = _selectedPrice;
    if (selectedServiceName.isEmpty ||
        studioServiceId == null ||
        studioServiceId.isEmpty ||
        price == null ||
        !price.isFinite ||
        price <= 0) {
      setState(() {
        _validationError =
            _priceError ?? 'Price is unavailable for the selected service.';
      });
      return;
    }

    final selectedBarberName = _findSelectedStaffName();
    if (selectedBarberName == null || selectedBarberName.isEmpty) {
      setState(() {
        _validationError = 'Select a stylist.';
      });
      return;
    }

    final scheduledAt = _combinedArrival(_selectedDate, _selectedTime);
    if (!isCurrentOrFutureArrival(scheduledAt)) {
      setState(() {
        _validationError =
            'Arrival date and time cannot be in the past. Select a current or future date and time.';
      });
      return;
    }

    final navigator = Navigator.of(context);
    final ok = await widget.onSave(
      customerName: _nameCtrl.text,
      customerPhone: _phoneCtrl.text.trim(),
      serviceName: selectedServiceName,
      barberName: selectedBarberName,
      price: price,
      scheduledAt: scheduledAt,
      totalMinutes: _selectedDurationMinutes ?? 35,
      studioServiceId: studioServiceId,
      masterServiceId: selectedService.masterServiceId.trim().isNotEmpty
          ? selectedService.masterServiceId.trim()
          : studioServiceId,
    );
    if (mounted) {
      navigator.pop();
    }
    if (ok) {
      AppToast.success('Walk-in booking added.');
    } else {
      AppToast.error(
        widget.getErrorMessage() ?? 'Unable to add walk-in booking.',
      );
    }
  }

  Widget _buildServiceField(BuildContext context) {
    return FutureBuilder<List<MerchantServiceItem>>(
      future: _servicesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return DropdownButtonFormField<String>(
            items: const [],
            onChanged: null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Service',
              hintText: 'Loading services…',
            ),
          );
        }

        final services = (snapshot.data ?? const <MerchantServiceItem>[])
            .where(
              (service) => service.isActive && service.name.trim().isNotEmpty,
            )
            .toList(growable: false);
        if (snapshot.hasError || services.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                snapshot.hasError
                    ? 'Services could not be loaded.'
                    : 'No services available for this salon.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _retryServices,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ),
            ],
          );
        }

        _applyServiceSelection(services);

        return DropdownButtonFormField<String>(
          key: ValueKey<String>('walkin-service-${_serviceId ?? ''}'),
          initialValue: _serviceId,
          decoration: const InputDecoration(labelText: 'Service'),
          isExpanded: true,
          items: services
              .map(
                (service) => DropdownMenuItem<String>(
                  value: _serviceOptionKey(service),
                  child: Text(
                    service.name.trim(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            MerchantServiceItem? selected;
            for (final service in services) {
              if (_serviceOptionKey(service) == value) {
                selected = service;
                break;
              }
            }
            if (selected == null) return;
            setState(() {
              _selectService(selected!);
              _validationError = null;
            });
          },
        );
      },
    );
  }

  Widget _buildStylistField(BuildContext context) {
    return FutureBuilder<List<MerchantStaffMember>>(
      future: _staffFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return DropdownButtonFormField<String>(
            items: const [],
            onChanged: null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Assigned Stylist',
              hintText: 'Loading stylists…',
            ),
          );
        }

        final staff = (snapshot.data ?? const <MerchantStaffMember>[])
            .where((member) => member.name.trim().isNotEmpty)
            .toList(growable: false);
        if (snapshot.hasError || staff.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                snapshot.hasError
                    ? 'Stylists could not be loaded.'
                    : 'No stylists available for this salon.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _retryStaff,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ),
            ],
          );
        }

        _applyStaffSelection(staff);

        return DropdownButtonFormField<String>(
          key: ValueKey<String>('walkin-stylist-${_selectedStaffId ?? ''}'),
          initialValue: _selectedStaffId,
          decoration: const InputDecoration(labelText: 'Assigned Stylist'),
          isExpanded: true,
          items: staff
              .map(
                (member) => DropdownMenuItem<String>(
                  value: _staffOptionKey(member),
                  child: Text(
                    member.name.trim(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedStaffId = value;
              _validationError = null;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            24.h,
            24.w,
            24.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Walk-In Client',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Search client by phone',
                    onPressed: _isSearchingClient ? null : _searchClientByPhone,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 48.r,
                      height: 48.r,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      disabledBackgroundColor: AppColorConstants.border,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    icon: _isSearchingClient
                        ? SizedBox(
                            width: 18.r,
                            height: 18.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColorConstants.white,
                            ),
                          )
                        : Icon(Icons.search_rounded, size: 22.r),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      onChanged: _onPhoneChanged,
                      onSubmitted: (_) => _searchClientByPhone(),
                      decoration: const InputDecoration(
                        labelText: 'Client Phone Number',
                      ),
                    ),
                  ),
                ],
              ),
              if (_clientLookupMessage != null) ...[
                SizedBox(height: 6.h),
                Text(
                  _clientLookupMessage!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: _clientMatched == true
                        ? AppColorConstants.success
                        : AppColorConstants.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              TextField(
                controller: _nameCtrl,
                readOnly: _isClientNameReadOnly,
                decoration: InputDecoration(
                  labelText: 'Client Name',
                  suffixIcon: _isClientNameReadOnly
                      ? Icon(
                          Icons.lock_outline_rounded,
                          size: 18.r,
                          color: AppColorConstants.textSecondary,
                        )
                      : null,
                ),
              ),
              SizedBox(height: 12.h),
              _buildServiceField(context),
              SizedBox(height: 12.h),
              _buildStylistField(context),
              SizedBox(height: 12.h),
              TextField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _pickArrivalDate,
                decoration: InputDecoration(
                  labelText: 'Arrival Date',
                  suffixIcon: Icon(
                    Icons.calendar_today_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _timeCtrl,
                readOnly: true,
                onTap: _pickArrivalTime,
                decoration: InputDecoration(
                  labelText: 'Arrival Time',
                  suffixIcon: Icon(
                    Icons.access_time_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _priceCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Price (₹)',
                ),
              ),
              if (_priceError != null) ...[
                SizedBox(height: 8.h),
                Text(
                  _priceError!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (_validationError != null) ...[
                SizedBox(height: 10.h),
                Text(
                  _validationError!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: _submitWalkIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: const Text('Add to Upcoming'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
