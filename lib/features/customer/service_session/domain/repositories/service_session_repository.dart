import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/service_session.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/session_feedback.dart';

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

  Future<Result<SessionFeedback>> submitFeedback({
    required String bookingId,
    required int rating,
    String? comment,
  });
}
