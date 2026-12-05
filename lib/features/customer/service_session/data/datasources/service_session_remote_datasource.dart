import 'package:naiyo/features/customer/service_session/data/models/service_session_model.dart';

/// Remote API contract for live service timer sync and post-session feedback.
abstract interface class ServiceSessionRemoteDataSource {
  Future<ServiceSessionModel> fetchActiveSession({
    String? bookingId,
    String? serviceName,
    String? barberName,
    String? studioName,
    double? paidAmount,
    String? qrPayload,
  });

  Future<SessionFeedbackModel> submitFeedback({
    required String bookingId,
    required int rating,
    String? comment,
  });
}

final class ServiceSessionRemoteDataSourceImpl
    implements ServiceSessionRemoteDataSource {
  @override
  Future<ServiceSessionModel> fetchActiveSession({
    String? bookingId,
    String? serviceName,
    String? barberName,
    String? studioName,
    double? paidAmount,
    String? qrPayload,
  }) async {
    final resolvedId = bookingId ?? 'NYO-4829';
    return ServiceSessionModel(
      bookingId: resolvedId,
      serviceName: serviceName ?? 'Atelier Cut & Beard',
      chairLabel: 'Chair 02',
      barberName: barberName ?? 'Julien Moreau',
      studioName: studioName ?? 'Maison Noir Grooming',
      paidAmount: paidAmount ?? 48,
      totalMinutes: 45,
      remainingSeconds: (18 * 60) + 42,
      qrPayload: qrPayload ?? 'NAIYO|$resolvedId|CHAIR_02|SYNC',
    );
  }

  @override
  Future<SessionFeedbackModel> submitFeedback({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    return SessionFeedbackModel(
      bookingId: bookingId,
      rating: rating,
      coinsEarned: 25,
      comment: comment,
    );
  }
}
