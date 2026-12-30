import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';

/// GetX Controller coordinating service, date/time, barber, payment/promo selection,
/// and QR ticket checkout.
class CustomerBookingController extends GetxController {
  CustomerBookingController({required this._repository});

  final CustomerBookingRepository _repository;

  static const BarberProfile anyBarber = BarberProfile(
    id: '',
    name: 'Any',
    rating: 0.0,
    availableSlot: '',
    roleDesignation: 'No preference',
  );

  static const List<String> paymentMethods = [
    'Apple Pay',
    'Visa •••• 4242',
    'UPI',
    'Pay at Studio',
  ];

  final promoCodeController = TextEditingController();

  final Rxn<BookingOptions> options = Rxn<BookingOptions>();
  final RxList<SalonServiceItem> selectedServices = <SalonServiceItem>[].obs;
  final Rxn<SalonServiceItem> selectedService = Rxn<SalonServiceItem>();
  final Rxn<BookingDateOption> selectedDate = Rxn<BookingDateOption>();
  final RxnString selectedTimeSlot = RxnString();
  final RxList<BookingTimeSlotOption> slotOptions =
      <BookingTimeSlotOption>[].obs;
  final RxnString nextAvailableSlotLabel = RxnString();
  final RxBool isLoadingSlots = false.obs;
  final Rxn<BarberProfile> selectedBarber = Rxn<BarberProfile>();
  final Rxn<BookingTicket> confirmedTicket = Rxn<BookingTicket>();
  final Rxn<CustomerBookingItem> requestedBooking =
      Rxn<CustomerBookingItem>();

  final RxString selectedPaymentMethod = 'Apple Pay'.obs;
  final RxString appliedPromoCode = ''.obs;
  final RxnString promoFeedback = RxnString();
  final RxBool useNaiyoCoins = false.obs;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  String? _preselectedServiceName;
  List<String> _preselectedServiceNames = const [];
  List<SalonServiceItem> _preselectedServices = const [];
  String? _preselectedBarberId;
  BarberProfile? _preselectedBarber;
  String _lastStudioId = '';
  String? _lastStudioName;
  bool? _lastIsVerified;
  String? _lastArgsSignature;

  @override
  void onInit() {
    super.onInit();
    _loadInitialOptions(Get.arguments);
  }

  /// Syncs booking state whenever the Book Appointment route is opened again
  /// while this controller instance is still registered in memory.
  Future<void> loadFromArguments(dynamic arg) async {
    final parsed = _parseArguments(arg);
    final signature = _buildArgsSignature(parsed);
    if (signature == _lastArgsSignature &&
        (isLoading.value || options.value != null)) {
      return;
    }

    // If returning to the same studio with updated service selections, update immediately
    // while still keeping loaded studio metadata/dates/staff.
    final sameStudio =
        parsed.studioId.isNotEmpty &&
        parsed.studioId == _lastStudioId &&
        options.value != null;
    if (sameStudio) {
      _preselectedServiceName = parsed.serviceName;
      _preselectedServiceNames = parsed.serviceNames;
      _preselectedServices = parsed.selectedServices;
      _preselectedBarberId = parsed.barberId;
      _preselectedBarber = parsed.barber;
      _applyPromoFromArg(parsed.promoCode);
      _lastArgsSignature = signature;

      final resolved = _resolveSelectedServices(options.value!.services);
      selectedServices.assignAll(resolved);
      selectedService.value = resolved.isNotEmpty ? resolved.first : null;
      selectedBarber.value = _resolvePreselectedBarber(options.value!.barbers);
      return;
    }

    await _loadInitialOptions(arg);
  }

  ({
    String studioId,
    String? studioName,
    bool? isVerified,
    String? serviceName,
    List<String> serviceNames,
    List<SalonServiceItem> selectedServices,
    String? promoCode,
    String? barberId,
    BarberProfile? barber,
  }) _parseArguments(dynamic arg) {
    String studioId = '';
    String? studioName;
    bool? isVerified;
    String? serviceName;
    var serviceNames = <String>[];
    var preselectedServices = <SalonServiceItem>[];
    String? promoCode;
    String? barberId;
    BarberProfile? barber;

    if (arg is SalonStudio) {
      studioId = arg.id;
      studioName = arg.name;
      isVerified = arg.isVerified;
    } else if (arg is Map) {
      final studio = arg['studio'];
      if (studio is SalonStudio) {
        studioId = studio.id;
        studioName = studio.name;
        isVerified = studio.isVerified;
      } else {
        if (arg['studioId'] is String) studioId = arg['studioId'] as String;
        if (arg['studioName'] is String) {
          studioName = arg['studioName'] as String;
        }
      }
      if (arg['serviceName'] is String) {
        serviceName = arg['serviceName'] as String;
      }
      final rawNames = arg['serviceNames'];
      if (rawNames is List) {
        serviceNames = rawNames
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
      }
      final rawSelected = arg['selectedServices'];
      if (rawSelected is List) {
        preselectedServices = rawSelected
            .whereType<SalonServiceItem>()
            .toList(growable: false);
      }
      if (arg['promoCode'] is String &&
          (arg['promoCode'] as String).trim().isNotEmpty) {
        promoCode = (arg['promoCode'] as String).trim().toUpperCase();
      }
      if (arg['barber'] is BarberProfile) {
        barber = arg['barber'] as BarberProfile;
        if (barber.id.trim().isNotEmpty) {
          barberId = barber.id.trim();
        }
      }
      if (barberId == null &&
          arg['barberId'] is String &&
          (arg['barberId'] as String).trim().isNotEmpty) {
        barberId = (arg['barberId'] as String).trim();
      }
    }

    if (studioId.trim().isEmpty && Get.isRegistered<CustomerHomeController>()) {
      final homeStudios =
          Get.find<CustomerHomeController>().feed.value?.studios;
      if (homeStudios != null && homeStudios.isNotEmpty) {
        studioId = homeStudios.first.id;
        studioName ??= homeStudios.first.name;
        isVerified ??= homeStudios.first.isVerified;
      }
    }

    return (
      studioId: studioId,
      studioName: studioName,
      isVerified: isVerified,
      serviceName: serviceName,
      serviceNames: serviceNames,
      selectedServices: preselectedServices,
      promoCode: promoCode,
      barberId: barberId,
      barber: barber,
    );
  }

  String _buildArgsSignature(
    ({
      String studioId,
      String? studioName,
      bool? isVerified,
      String? serviceName,
      List<String> serviceNames,
      List<SalonServiceItem> selectedServices,
      String? promoCode,
      String? barberId,
      BarberProfile? barber,
    }) parsed,
  ) {
    final ids = parsed.selectedServices.map((s) => s.id).join(',');
    final names = parsed.serviceNames.join(',');
    return '${parsed.studioId}|${parsed.serviceName ?? ''}|$names|$ids|${parsed.promoCode ?? ''}|${parsed.barberId ?? ''}';
  }

  void _applyPromoFromArg(String? promoCode) {
    if (promoCode != null && promoCode.isNotEmpty) {
      promoCodeController.text = promoCode;
      appliedPromoCode.value = promoCode;
      promoFeedback.value = '$promoCode applied';
    }
  }

  Future<void> _loadInitialOptions(dynamic arg) async {
    final parsed = _parseArguments(arg);
    _preselectedServiceName = parsed.serviceName;
    _preselectedServiceNames = parsed.serviceNames;
    _preselectedServices = parsed.selectedServices;
    _preselectedBarberId = parsed.barberId;
    _preselectedBarber = parsed.barber;
    _lastArgsSignature = _buildArgsSignature(parsed);
    _applyPromoFromArg(parsed.promoCode);

    if (parsed.studioId.trim().isEmpty) {
      errorMessage.value = 'No studio selected for booking.';
      return;
    }

    if (parsed.studioId != _lastStudioId) {
      options.value = null;
      selectedServices.clear();
      selectedService.value = null;
      selectedBarber.value = anyBarber;
    }

    await loadBookingOptions(
      studioId: parsed.studioId,
      studioName: parsed.studioName,
      isVerified: parsed.isVerified,
    );
  }

  List<SalonServiceItem> _resolveSelectedServices(
    List<SalonServiceItem> available,
  ) {
    if (available.isEmpty) {
      return _preselectedServices.isNotEmpty ? _preselectedServices : const [];
    }

    final matched = <SalonServiceItem>[];
    final seenIds = <String>{};

    void addMatch(SalonServiceItem item) {
      if (seenIds.add(item.id)) {
        matched.add(item);
      }
    }

    // 1. Match full preselected SalonServiceItem list by id, then by name.
    for (final pre in _preselectedServices) {
      final byId = available.where((s) => s.id == pre.id);
      if (byId.isNotEmpty) {
        addMatch(byId.first);
        continue;
      }
      final byName = available.where(
        (s) => s.name.toLowerCase() == pre.name.toLowerCase(),
      );
      if (byName.isNotEmpty) {
        addMatch(byName.first);
      }
    }

    // 2. Match explicit serviceNames list if nothing matched yet.
    if (matched.isEmpty && _preselectedServiceNames.isNotEmpty) {
      for (final rawName in _preselectedServiceNames) {
        final target = rawName.toLowerCase();
        final byName = available.where((s) => s.name.toLowerCase() == target);
        if (byName.isNotEmpty) {
          addMatch(byName.first);
        }
      }
    }

    // 3. Match single legacy serviceName if nothing matched yet.
    if (matched.isEmpty && _preselectedServiceName != null) {
      final target = _preselectedServiceName!.toLowerCase();
      final byName = available.where((s) => s.name.toLowerCase() == target);
      if (byName.isNotEmpty) {
        addMatch(byName.first);
      }
    }

    if (matched.isNotEmpty) {
      return matched;
    }

    return [available.first];
  }

  Future<void> retryLoad() => loadBookingOptions(
    studioId: _lastStudioId,
    studioName: _lastStudioName,
    isVerified: _lastIsVerified,
  );

  Future<void> loadBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  }) async {
    _lastStudioId = studioId;
    _lastStudioName = studioName;
    _lastIsVerified = isVerified;
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getBookingOptions(
      studioId: studioId,
      studioName: studioName,
      isVerified: isVerified,
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) {
        options.value = loaded;
        if (loaded.services.isNotEmpty) {
          final resolved = _resolveSelectedServices(loaded.services);
          selectedServices.assignAll(resolved);
          selectedService.value = resolved.isNotEmpty ? resolved.first : null;
        } else {
          selectedServices.clear();
          selectedService.value = null;
        }
        if (loaded.dates.isNotEmpty) {
          final preferred = loaded.selectedDateIso != null
              ? loaded.dates.where((d) => d.isoDate == loaded.selectedDateIso)
              : const Iterable<BookingDateOption>.empty();
          selectedDate.value = preferred.isNotEmpty
              ? preferred.first
              : loaded.dates.first;
        }
        slotOptions.assignAll(loaded.slotOptions);
        nextAvailableSlotLabel.value = loaded.nextAvailableSlotLabel;
        if (loaded.slotOptions.isNotEmpty) {
          final firstOpen = loaded.slotOptions.where((s) => s.isAvailable);
          selectedTimeSlot.value = firstOpen.isNotEmpty
              ? firstOpen.first.time
              : null;
        } else if (loaded.timeSlots.isNotEmpty) {
          selectedTimeSlot.value = loaded.timeSlots.length > 1
              ? loaded.timeSlots[1]
              : loaded.timeSlots.first;
        }
        selectedBarber.value = _resolvePreselectedBarber(loaded.barbers);
      },
    );
  }

  BarberProfile _resolvePreselectedBarber(List<BarberProfile> available) {
    final targetId = _preselectedBarberId?.trim() ?? '';
    if (targetId.isNotEmpty) {
      final byId = available.where((b) => b.id == targetId);
      if (byId.isNotEmpty) return byId.first;
    }
    final targetName = _preselectedBarber?.name.trim().toLowerCase() ?? '';
    if (targetName.isNotEmpty) {
      final byName = available.where(
        (b) => b.name.trim().toLowerCase() == targetName,
      );
      if (byName.isNotEmpty) return byName.first;
    }
    return anyBarber;
  }

  void selectService(SalonServiceItem service) {
    selectedServices.assignAll([service]);
    selectedService.value = service;
  }

  /// Toggles a service in the booking selection while ensuring at least one
  /// service remains selected.
  void toggleService(SalonServiceItem service) {
    final existingIndex = selectedServices.indexWhere((s) => s.id == service.id);
    if (existingIndex != -1) {
      if (selectedServices.length <= 1) return;
      selectedServices.removeAt(existingIndex);
    } else {
      selectedServices.add(service);
    }
    selectedService.value =
        selectedServices.isNotEmpty ? selectedServices.first : null;
  }

  void selectDate(BookingDateOption date) {
    selectedDate.value = date;
    _refreshAvailabilityForSelection(
      dateIso: date.isoDate,
      staffId: selectedBarber.value?.id,
    );
  }

  void selectTimeSlot(String slot) {
    if (slotOptions.isNotEmpty) {
      final match = slotOptions.where((s) => s.time == slot);
      if (match.isNotEmpty && !match.first.isAvailable) {
        return;
      }
    }
    selectedTimeSlot.value = slot;
  }

  void selectBarber(BarberProfile barber) {
    selectedBarber.value = barber;
    _refreshAvailabilityForSelection(
      dateIso: selectedDate.value?.isoDate,
      staffId: barber.id.trim().isNotEmpty ? barber.id : null,
    );
  }

  void clearBarber() {
    if (selectedBarber.value?.id.isEmpty ?? true) return;
    selectedBarber.value = anyBarber;
    _refreshAvailabilityForSelection(
      dateIso: selectedDate.value?.isoDate,
      staffId: null,
    );
  }

  Future<void> _refreshAvailabilityForSelection({
    String? dateIso,
    String? staffId,
  }) async {
    final current = options.value;
    if (current == null || current.studioId.trim().isEmpty) return;

    isLoadingSlots.value = true;
    final result = await _repository.getStudioAvailability(
      studioId: current.studioId,
      date: dateIso,
      staffId: (staffId != null && staffId.trim().isNotEmpty) ? staffId : null,
    );
    isLoadingSlots.value = false;

    result.fold(
      onFailure: (_) {},
      onSuccess: (availData) {
        if (availData.isEmpty) return;
        final rawDates = availData['dates'];
        final updatedDates = rawDates is List
            ? rawDates
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => BookingDateOptionModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
            : current.dates;

        final rawSlots = availData['timeSlots'];
        final updatedSlotOptions = rawSlots is List
            ? rawSlots
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => BookingTimeSlotOptionModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .where((s) => s.time.isNotEmpty && !s.isPast)
                .toList()
            : slotOptions.where((s) => !s.isPast).toList();

        String? nextLabel;
        final nextRaw = availData['nextAvailableSlot'];
        if (nextRaw is Map) {
          final nextDate = nextRaw['fullDateLabel']?.toString().trim() ?? '';
          final nextTime = nextRaw['time']?.toString().trim() ?? '';
          if (nextTime.isNotEmpty) {
            nextLabel = nextDate.isNotEmpty ? '$nextDate · $nextTime' : nextTime;
          }
        }
        nextAvailableSlotLabel.value = nextLabel;

        if (updatedSlotOptions.isNotEmpty) {
          slotOptions.assignAll(updatedSlotOptions);
          options.value = BookingOptionsModel(
            studioId: current.studioId,
            studioName: current.studioName,
            isVerified: current.isVerified,
            services: current.services,
            dates: updatedDates.isNotEmpty ? updatedDates : current.dates,
            timeSlots: updatedSlotOptions.map((s) => s.time).toList(),
            slotOptions: updatedSlotOptions,
            selectedDateIso: dateIso ?? current.selectedDateIso,
            nextAvailableSlotLabel: nextLabel,
            barbers: current.barbers,
          );

          final currentSelection = selectedTimeSlot.value;
          final stillAvailable = currentSelection != null &&
              updatedSlotOptions.any(
                (s) => s.time == currentSelection && s.isAvailable,
              );
          if (!stillAvailable) {
            final firstOpen = updatedSlotOptions.where((s) => s.isAvailable);
            selectedTimeSlot.value = firstOpen.isNotEmpty
                ? firstOpen.first.time
                : null;
          }
        }
      },
    );
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void toggleUseCoins(bool value) {
    useNaiyoCoins.value = value;
  }

  void applyPromoCode([String? rawCode]) {
    final code = (rawCode ?? promoCodeController.text).trim().toUpperCase();
    if (code.isEmpty) {
      appliedPromoCode.value = '';
      promoFeedback.value = null;
      return;
    }
    if (code == 'FRIENDS15' || code == 'NAIYO15' || code == 'NAIYO10') {
      appliedPromoCode.value = code;
      promoFeedback.value = code == 'NAIYO10'
          ? 'NAIYO10 applied (- ₹5.00)'
          : '$code applied (15% off)';
    } else {
      appliedPromoCode.value = '';
      promoFeedback.value = 'Invalid code. Try FRIENDS15 or NAIYO10.';
    }
  }

  String get selectedServicesSummary {
    if (selectedServices.isEmpty) {
      return selectedService.value?.name ?? '';
    }
    return selectedServices.map((s) => s.name).join(', ');
  }

  int get totalDurationMinutes {
    if (selectedServices.isEmpty) {
      return selectedService.value?.durationMinutes ?? 0;
    }
    return selectedServices.fold<int>(
      0,
      (sum, item) => sum + item.durationMinutes,
    );
  }

  double get subtotal {
    if (selectedServices.isEmpty) {
      return selectedService.value?.price ?? 0.0;
    }
    return selectedServices.fold<double>(
      0.0,
      (sum, item) => sum + item.price,
    );
  }

  double get discountAmount {
    var discount = 0.0;
    final code = appliedPromoCode.value;
    if (code == 'FRIENDS15' || code == 'NAIYO15') {
      discount += subtotal * 0.15;
    } else if (code == 'NAIYO10') {
      discount += 5.0;
    }
    if (useNaiyoCoins.value) {
      discount += 5.0;
    }
    return discount.clamp(0.0, subtotal);
  }

  double get totalUpfront => (subtotal - discountAmount).clamp(0.0, subtotal);

  String _resolveCustomerName() {
    if (Get.isRegistered<StorageService>()) {
      final stored = Get.find<StorageService>()
          .readString(AppConstants.keyUserName)
          ?.trim();
      if (stored != null && stored.isNotEmpty) return stored;
    }
    return 'Aarav Mehta';
  }

  /// Sends a booking request to the salon owner instead of booking the slot
  /// directly. The salon must accept it before the booking is confirmed.
  Future<bool> submitBookingRequest({bool navigateOnSuccess = true}) async {
    final currentOptions = options.value;
    final service = selectedService.value;
    final date = selectedDate.value;
    final timeSlot = selectedTimeSlot.value;
    final barber = selectedBarber.value;

    if (currentOptions == null ||
        service == null ||
        date == null ||
        timeSlot == null) {
      return false;
    }

    isSubmitting.value = true;
    errorMessage.value = null;

    final result = await _repository.requestBooking(
      studioId: currentOptions.studioId,
      studioName: currentOptions.studioName,
      customerName: _resolveCustomerName(),
      serviceId: service.id,
      serviceName: selectedServicesSummary,
      dateLabel: date.ticketLabel,
      timeSlot: timeSlot,
      barberId: (barber?.id.trim().isNotEmpty ?? false) ? barber!.id : '',
      barberName: (barber?.id.trim().isNotEmpty ?? false) ? barber!.name : 'Any',
      totalAmount: totalUpfront,
      totalMinutes: totalDurationMinutes,
      promoCode: appliedPromoCode.value,
    );

    isSubmitting.value = false;
    return result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        return false;
      },
      onSuccess: (booking) {
        requestedBooking.value = booking;
        confirmedTicket.value = null;
        if (Get.isRegistered<CustomerBookingsController>()) {
          Get.find<CustomerBookingsController>().loadBookings();
        }
        if (navigateOnSuccess) {
          Get.toNamed<void>(AppRoutes.customerPaymentSuccess);
        }
        return true;
      },
    );
  }

  /// Backwards-compatible alias for [submitBookingRequest].
  Future<bool> confirmAndPay({bool navigateOnSuccess = true}) =>
      submitBookingRequest(navigateOnSuccess: navigateOnSuccess);

  @override
  void onClose() {
    promoCodeController.dispose();
    super.onClose();
  }
}
