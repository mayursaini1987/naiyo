import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/consumer/service_session/presentation/controllers/service_session_controller.dart';
import 'package:naiyo/features/consumer/service_session/presentation/views/widgets/chair_sync_header_bar.dart';
import 'package:naiyo/features/consumer/service_session/presentation/views/widgets/live_timer_card.dart';
import 'package:naiyo/features/consumer/service_session/presentation/views/widgets/post_session_feedback_card.dart';
import 'package:naiyo/features/consumer/service_session/presentation/views/widgets/session_qr_card.dart';

/// Chair Sync Pass view hosting the live timer, check-in/end QR, and post-session feedback.
class CustomerServiceSessionView extends StatefulWidget {
  const CustomerServiceSessionView({super.key});

  @override
  State<CustomerServiceSessionView> createState() =>
      _CustomerServiceSessionViewState();
}

class _CustomerServiceSessionViewState
    extends State<CustomerServiceSessionView> {
  late final CustomerServiceSessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<CustomerServiceSessionController>();
    _controller.startTicker();
  }

  @override
  void dispose() {
    _controller.stopTicker();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (_controller.isLoading.value &&
              _controller.session.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final activeSession = _controller.session.value;
          if (activeSession == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _controller.errorMessage.value ??
                          'No active chair session found.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: _controller.retryLoad,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              ChairSyncHeaderBar(
                bookingId: activeSession.bookingId,
                isInChair: activeSession.isInChair,
                onBack: Get.back,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 28.h),
                  children: [
                    LiveTimerCard(
                      session: activeSession,
                      formattedTime: _controller.formattedRemainingTime,
                    ),
                    SizedBox(height: 16.h),
                    SessionQrCard(
                      bookingId: activeSession.bookingId,
                      qrPayload: activeSession.qrPayload,
                      isQrScanned: activeSession.isQrScanned,
                      isCheckingIn: _controller.isCheckingIn.value,
                      qrScannedAt: activeSession.qrScannedAt,
                      onCheckIn: () => _handleQrCheckIn(context),
                    ),
                    SizedBox(height: 16.h),
                    PostSessionFeedbackCard(
                      rating: _controller.selectedRating.value,
                      submitted: _controller.feedbackSubmitted.value,
                      isSubmitting: _controller.isSubmittingFeedback.value,
                      onSelectRating: _controller.setRating,
                      onSubmit: () => _handleFeedbackSubmit(context),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _handleQrCheckIn(BuildContext context) async {
    final ok = await _controller.checkInByQr();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Chair Pass QR scanned! Check-in updated.'),
          ),
        );
      return;
    }
    final error = _controller.errorMessage.value;
    if (error != null && error.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _handleFeedbackSubmit(BuildContext context) async {
    final earned = await _controller.submitFeedback();
    if (!context.mounted) return;
    if (earned != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Thank you! You earned +$earned Coins')),
        );
      return;
    }
    final error = _controller.errorMessage.value;
    if (error != null && error.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }
}
