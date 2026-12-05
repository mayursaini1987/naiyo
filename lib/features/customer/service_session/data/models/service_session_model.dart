import 'package:naiyo/features/customer/service_session/domain/entities/service_session.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/session_feedback.dart';

class ServiceSessionModel extends ServiceSession {
  const ServiceSessionModel({
    required super.bookingId,
    required super.serviceName,
    required super.chairLabel,
    required super.barberName,
    required super.studioName,
    required super.paidAmount,
    required super.totalMinutes,
    required super.remainingSeconds,
    required super.qrPayload,
    super.isInChair,
  });
}

class SessionFeedbackModel extends SessionFeedback {
  const SessionFeedbackModel({
    required super.bookingId,
    required super.rating,
    required super.coinsEarned,
    super.comment,
  });
}
