import 'dart:async';

import 'package:get/get.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/rewards/presentation/controllers/customer_rewards_controller.dart';
import 'package:naiyo/features/consumer/service_session/data/models/service_session.dart';
import 'package:naiyo/features/consumer/service_session/data/repository/service_session_repository.dart';

/// GetX Controller managing the Chair Sync Pass live timer, QR code, and post-session feedback.
class CustomerServiceSessionController extends GetxController {
  CustomerServiceSessionController({required this._repository});

  final ServiceSessionRepository _repository;

  final Rxn<ServiceSession> session = Rxn<ServiceSession>();
  final RxInt selectedRating = 4.obs;
  final RxBool feedbackSubmitted = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isCheckingIn = false.obs;
  final RxBool isSubmittingFeedback = false.obs;
  final RxnString errorMessage = RxnString();

  Timer? _ticker;

  @override
  void onInit() {
    super.onInit();
    _loadInitialSession();
  }

  Future<void> _loadInitialSession() async {
    final arg = Get.arguments;
    if (arg is BookingTicket) {
      await loadSession(
        bookingId: arg.bookingId,
        serviceName: arg.serviceName,
        barberName: arg.barberName,
        studioName: arg.studioName,
        paidAmount: arg.totalAmount,
        qrPayload: arg.qrPayload,
      );
      return;
    }
    await loadSession();
  }

  /// Retries loading the initial booking or active chair session.
  Future<void> retryLoad() => _loadInitialSession();

  Future<void> loadSession({
    String? bookingId,
    String? serviceName,
    String? barberName,
    String? studioName,
    double? paidAmount,
    String? qrPayload,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getActiveSession(
      bookingId: bookingId,
      serviceName: serviceName,
      barberName: barberName,
      studioName: studioName,
      paidAmount: paidAmount,
      qrPayload: qrPayload,
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => session.value = loaded,
    );
  }

  void startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = session.value;
      if (current == null || !current.isInChair) return;
      if (current.remainingSeconds > 0) {
        session.value = current.copyWith(
          remainingSeconds: current.remainingSeconds - 1,
        );
      } else {
        session.value = current.copyWith(isInChair: false);
        stopTicker();
      }
    });
  }

  void stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  String get formattedRemainingTime {
    final seconds = session.value?.remainingSeconds ?? 0;
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins : $secs';
  }

  Future<bool> checkInByQr({String? qrPayload, String? chairLabel}) async {
    final current = session.value;
    if (current == null || isCheckingIn.value) return false;

    errorMessage.value = null;
    isCheckingIn.value = true;
    final result = await _repository.checkInByQr(
      bookingId: current.bookingId,
      qrPayload: qrPayload ?? current.qrPayload,
      chairLabel: chairLabel ?? current.chairLabel,
    );
    isCheckingIn.value = false;

    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        session.value = current.copyWith(
          isInChair: true,
          isQrScanned: true,
          qrScannedAt: updated.qrScannedAt ?? DateTime.now(),
          qrScannedBy: updated.qrScannedBy ?? 'consumer',
          attendanceStatus: 'checked_in',
          remainingSeconds: updated.remainingSeconds > 0
              ? updated.remainingSeconds
              : current.remainingSeconds,
        );
        startTicker();
        if (Get.isRegistered<CustomerBookingsController>()) {
          Get.find<CustomerBookingsController>().loadBookings();
        }
        ok = true;
      },
    );
    return ok;
  }

  void setRating(int stars) {
    if (feedbackSubmitted.value) return;
    selectedRating.value = stars.clamp(1, 5);
  }

  Future<int?> submitFeedback() async {
    final current = session.value;
    if (current == null || feedbackSubmitted.value) return null;

    errorMessage.value = null;
    isSubmittingFeedback.value = true;
    final result = await _repository.submitFeedback(
      bookingId: current.bookingId,
      rating: selectedRating.value,
    );
    isSubmittingFeedback.value = false;

    int? earned;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (feedback) {
        feedbackSubmitted.value = true;
        earned = feedback.coinsEarned;
        if (Get.isRegistered<CustomerRewardsController>()) {
          Get.find<CustomerRewardsController>().addCoins(feedback.coinsEarned);
        }
      },
    );
    return earned;
  }

  @override
  void onClose() {
    stopTicker();
    super.onClose();
  }
}
