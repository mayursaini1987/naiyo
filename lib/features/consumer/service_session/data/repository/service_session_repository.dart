import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/service_session/data/models/service_session.dart';
import 'package:naiyo/features/consumer/service_session/data/models/session_feedback.dart';

/// Contract for live chair sync timer and post-service feedback submission.
abstract interface class ServiceSessionRepository {
  Future<Result<ServiceSession>> getActiveSession({
    String? bookingId,
    String? serviceName,
    String? barberName,
    String? studioName,
    double? paidAmount,
    String? qrPayload,
  });

  Future<Result<ServiceSession>> checkInByQr({
    required String bookingId,
    String? qrPayload,
    String? chairLabel,
  });

  Future<Result<SessionFeedback>> submitFeedback({
    required String bookingId,
    required int rating,
    String? comment,
  });
}
