import 'dart:async';

import 'package:get/get.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_ticket.dart';
import 'package:naiyo/features/customer/rewards/presentation/viewmodels/customer_rewards_viewmodel.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/service_session.dart';
import 'package:naiyo/features/customer/service_session/domain/usecases/get_active_session_usecase.dart';
import 'package:naiyo/features/customer/service_session/domain/usecases/submit_session_feedback_usecase.dart';

/// MVVM ViewModel managing the Chair Sync Pass live timer, QR code, and post-session feedback.
class CustomerServiceSessionViewModel extends GetxController {
  CustomerServiceSessionViewModel({
    required this._getActiveSessionUseCase,
    required this._submitSessionFeedbackUseCase,
  });

  final GetActiveSessionUseCase _getActiveSessionUseCase;
  final SubmitSessionFeedbackUseCase _submitSessionFeedbackUseCase;

  final Rxn<ServiceSession> session = Rxn<ServiceSession>();
  final RxInt selectedRating = 4.obs;
  final RxBool feedbackSubmitted = false.obs;
  final RxBool isLoading = false.obs;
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

    final result = await _getActiveSessionUseCase(
      GetActiveSessionParams(
        bookingId: bookingId,
        serviceName: serviceName,
        barberName: barberName,
        studioName: studioName,
        paidAmount: paidAmount,
        qrPayload: qrPayload,
      ),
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

  void setRating(int stars) {
    if (feedbackSubmitted.value) return;
    selectedRating.value = stars.clamp(1, 5);
  }

  Future<int?> submitFeedback() async {
    final current = session.value;
    if (current == null || feedbackSubmitted.value) return null;

    isSubmittingFeedback.value = true;
    final result = await _submitSessionFeedbackUseCase(
      SubmitSessionFeedbackParams(
        bookingId: current.bookingId,
        rating: selectedRating.value,
      ),
    );
    isSubmittingFeedback.value = false;

    int? earned;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (feedback) {
        feedbackSubmitted.value = true;
        earned = feedback.coinsEarned;
        if (Get.isRegistered<CustomerRewardsViewModel>()) {
          Get.find<CustomerRewardsViewModel>().addCoins(feedback.coinsEarned);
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
