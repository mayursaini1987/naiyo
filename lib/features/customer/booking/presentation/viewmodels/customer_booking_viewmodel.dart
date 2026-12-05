import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/customer/booking/domain/entities/barber_profile.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_date_option.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_options.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_ticket.dart';
import 'package:naiyo/features/customer/booking/domain/entities/salon_service_item.dart';
import 'package:naiyo/features/customer/booking/domain/usecases/confirm_booking_usecase.dart';
import 'package:naiyo/features/customer/booking/domain/usecases/get_booking_options_usecase.dart';
import 'package:naiyo/features/customer/home/domain/entities/salon_studio.dart';

/// MVVM ViewModel coordinating service, date/time, barber selection, and QR ticket checkout.
class CustomerBookingViewModel extends GetxController {
  CustomerBookingViewModel({
    required this._getBookingOptionsUseCase,
    required this._confirmBookingUseCase,
  });

  final GetBookingOptionsUseCase _getBookingOptionsUseCase;
  final ConfirmBookingUseCase _confirmBookingUseCase;

  final Rxn<BookingOptions> options = Rxn<BookingOptions>();
  final Rxn<SalonServiceItem> selectedService = Rxn<SalonServiceItem>();
  final Rxn<BookingDateOption> selectedDate = Rxn<BookingDateOption>();
  final RxnString selectedTimeSlot = RxnString();
  final Rxn<BarberProfile> selectedBarber = Rxn<BarberProfile>();
  final Rxn<BookingTicket> confirmedTicket = Rxn<BookingTicket>();

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    _loadInitialOptions();
  }

  Future<void> _loadInitialOptions() async {
    final arg = Get.arguments;
    String studioId = 'studio_maison_noir';
    String? studioName;
    bool? isVerified;

    if (arg is SalonStudio) {
      studioId = arg.id;
      studioName = arg.name;
      isVerified = arg.isVerified;
    }

    await loadBookingOptions(
      studioId: studioId,
      studioName: studioName,
      isVerified: isVerified,
    );
  }

  Future<void> loadBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _getBookingOptionsUseCase(
      GetBookingOptionsParams(
        studioId: studioId,
        studioName: studioName,
        isVerified: isVerified,
      ),
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) {
        options.value = loaded;
        if (loaded.services.isNotEmpty) {
          selectedService.value = loaded.services.first;
        }
        if (loaded.dates.isNotEmpty) {
          selectedDate.value = loaded.dates.first;
        }
        if (loaded.timeSlots.isNotEmpty) {
          selectedTimeSlot.value = loaded.timeSlots.first;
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

  double get totalUpfront => selectedService.value?.price ?? 0.0;

  Future<void> confirmAndPay() async {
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
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = null;

    final result = await _confirmBookingUseCase(
      ConfirmBookingParams(
        studioId: currentOptions.studioId,
        studioName: currentOptions.studioName,
        serviceId: service.id,
        serviceName: service.name,
        dateLabel: '${date.topLabel}, ${date.dateLabel}',
        timeSlot: timeSlot,
        barberId: barber.id,
        barberName: barber.name,
        totalAmount: totalUpfront,
      ),
    );

    isSubmitting.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (ticket) {
        confirmedTicket.value = ticket;
        Get.toNamed(AppRoutes.customerBookingTicket);
      },
    );
  }
}
