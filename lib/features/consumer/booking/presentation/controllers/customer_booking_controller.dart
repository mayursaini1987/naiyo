import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';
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

  static const List<String> paymentMethods = [
    'Apple Pay',
    'Visa •••• 4242',
    'UPI',
    'Pay at Studio',
  ];

  final promoCodeController = TextEditingController();

  final Rxn<BookingOptions> options = Rxn<BookingOptions>();
  final Rxn<SalonServiceItem> selectedService = Rxn<SalonServiceItem>();
  final Rxn<BookingDateOption> selectedDate = Rxn<BookingDateOption>();
  final RxnString selectedTimeSlot = RxnString();
  final Rxn<BarberProfile> selectedBarber = Rxn<BarberProfile>();
  final Rxn<BookingTicket> confirmedTicket = Rxn<BookingTicket>();

  final RxString selectedPaymentMethod = 'Apple Pay'.obs;
  final RxString appliedPromoCode = ''.obs;
  final RxnString promoFeedback = RxnString();
  final RxBool useNaiyoCoins = false.obs;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  String? _preselectedServiceName;
  String _lastStudioId = '';
  String? _lastStudioName;
  bool? _lastIsVerified;

  @override
  void onInit() {
    super.onInit();
    _loadInitialOptions();
  }

  Future<void> _loadInitialOptions() async {
    final arg = Get.arguments;
    String studioId = '';
    String? studioName;
    bool? isVerified;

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
        _preselectedServiceName = arg['serviceName'] as String;
      }
      if (arg['promoCode'] is String &&
          (arg['promoCode'] as String).trim().isNotEmpty) {
        final code = (arg['promoCode'] as String).trim().toUpperCase();
        promoCodeController.text = code;
        appliedPromoCode.value = code;
        promoFeedback.value = '$code applied';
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

    if (studioId.trim().isEmpty) {
      errorMessage.value = 'No studio selected for booking.';
      return;
    }

    await loadBookingOptions(
      studioId: studioId,
      studioName: studioName,
      isVerified: isVerified,
    );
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
          final match = _preselectedServiceName == null
              ? null
              : loaded.services.where(
                  (s) =>
                      s.name.toLowerCase() ==
                      _preselectedServiceName!.toLowerCase(),
                );
          selectedService.value =
              (match != null && match.isNotEmpty) ? match.first : loaded.services.first;
        }
        if (loaded.dates.isNotEmpty) {
          selectedDate.value = loaded.dates.first;
        }
        if (loaded.timeSlots.isNotEmpty) {
          selectedTimeSlot.value = loaded.timeSlots.length > 1
              ? loaded.timeSlots[1]
              : loaded.timeSlots.first;
        }
        if (loaded.barbers.isNotEmpty) {
          selectedBarber.value = loaded.barbers.first;
        }
      },
    );
  }

  void selectService(SalonServiceItem service) {
    selectedService.value = service;
  }

  void selectDate(BookingDateOption date) {
    selectedDate.value = date;
  }

  void selectTimeSlot(String slot) {
    selectedTimeSlot.value = slot;
  }

  void selectBarber(BarberProfile barber) {
    selectedBarber.value = barber;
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

  double get subtotal => selectedService.value?.price ?? 0.0;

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

  Future<bool> confirmAndPay({bool navigateOnSuccess = true}) async {
    final currentOptions = options.value;
    final service = selectedService.value;
    final date = selectedDate.value;
    final timeSlot = selectedTimeSlot.value;
    final barber = selectedBarber.value;

    if (currentOptions == null ||
        service == null ||
        date == null ||
        timeSlot == null ||
        barber == null) {
      return false;
    }

    isSubmitting.value = true;
    errorMessage.value = null;

    final result = await _repository.confirmBooking(
      studioId: currentOptions.studioId,
      studioName: currentOptions.studioName,
      serviceId: service.id,
      serviceName: service.name,
      dateLabel: date.ticketLabel,
      timeSlot: timeSlot,
      barberId: barber.id,
      barberName: barber.name,
      totalAmount: totalUpfront,
    );

    isSubmitting.value = false;
    return result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        return false;
      },
      onSuccess: (ticket) {
        confirmedTicket.value = ticket;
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

  @override
  void onClose() {
    promoCodeController.dispose();
    super.onClose();
  }
}
