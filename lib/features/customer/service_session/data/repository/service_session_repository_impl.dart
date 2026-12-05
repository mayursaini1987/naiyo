import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/service_session/data/models/service_session.dart';
import 'package:naiyo/features/customer/service_session/data/models/service_session_model.dart';
import 'package:naiyo/features/customer/service_session/data/models/session_feedback.dart';
import 'package:naiyo/features/customer/service_session/data/repository/service_session_repository.dart';

final class ServiceSessionRepositoryImpl implements ServiceSessionRepository {
  @override
  Future<Result<ServiceSession>> getActiveSession({
    String? bookingId,
    String? serviceName,
    String? barberName,
    String? studioName,
    double? paidAmount,
    String? qrPayload,
  }) async {
    try {
      final resolvedId = bookingId ?? 'NYO-4829';
      return Success(
        ServiceSessionModel(
          bookingId: resolvedId,
          serviceName: serviceName ?? 'Atelier Cut & Beard',
          chairLabel: 'Chair 02',
          barberName: barberName ?? 'Julien Moreau',
          studioName: studioName ?? 'Maison Noir Grooming',
          paidAmount: paidAmount ?? 48,
          totalMinutes: 45,
          remainingSeconds: (18 * 60) + 42,
          qrPayload: qrPayload ?? 'NAIYO|$resolvedId|CHAIR_02|SYNC',
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to load live session: $e'));
    }
  }

  @override
  Future<Result<SessionFeedback>> submitFeedback({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    try {
      return Success(
        SessionFeedbackModel(
          bookingId: bookingId,
          rating: rating,
          coinsEarned: 25,
          comment: comment,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to submit feedback: $e'));
    }
  }
}
