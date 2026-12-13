import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/customer/service_session/data/models/service_session.dart';
import 'package:naiyo/features/customer/service_session/data/models/session_feedback.dart';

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

  factory ServiceSessionModel.fromJson(Map<String, dynamic> json) {
    final bookingId = parseJsonString(
      json['bookingCode'] ?? json['bookingId'],
    );
    return ServiceSessionModel(
      bookingId: bookingId,
      serviceName: parseJsonString(json['serviceName']),
      chairLabel: parseJsonString(json['chairLabel'], 'Chair 01'),
      barberName: parseJsonString(json['barberName'], 'Any barber'),
      studioName: parseJsonString(json['studioName']),
      paidAmount: parseJsonDouble(json['paidAmount'] ?? json['price']),
      totalMinutes: parseJsonInt(json['totalMinutes'], 45),
      remainingSeconds: parseJsonInt(json['remainingSeconds']),
      qrPayload: parseJsonString(
        json['qrPayload'],
        'NAIYO|$bookingId|CHAIR_SYNC',
      ),
      isInChair: parseJsonBool(json['isInChair'], true),
    );
  }
}

class SessionFeedbackModel extends SessionFeedback {
  const SessionFeedbackModel({
    required super.bookingId,
    required super.rating,
    required super.coinsEarned,
    super.comment,
  });

  factory SessionFeedbackModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackBookingId = '',
  }) {
    final parsedId = parseJsonString(json['bookingId']);
    return SessionFeedbackModel(
      bookingId: parsedId.isNotEmpty ? parsedId : fallbackBookingId,
      rating: parseJsonInt(json['rating'], 5),
      coinsEarned: parseJsonInt(json['coinsEarned'], 25),
      comment: json['comment'] as String?,
    );
  }
}
