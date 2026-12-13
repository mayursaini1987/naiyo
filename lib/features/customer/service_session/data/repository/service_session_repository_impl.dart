import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/service_session/data/models/service_session.dart';
import 'package:naiyo/features/customer/service_session/data/models/service_session_model.dart';
import 'package:naiyo/features/customer/service_session/data/models/session_feedback.dart';
import 'package:naiyo/features/customer/service_session/data/repository/service_session_repository.dart';

final class ServiceSessionRepositoryImpl implements ServiceSessionRepository {
  ServiceSessionRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

  @override
  Future<Result<ServiceSession>> getActiveSession({
    String? bookingId,
    String? serviceName,
    String? barberName,
    String? studioName,
    double? paidAmount,
    String? qrPayload,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.get(
        ApiEndpoints.serviceSession,
        queryParameters: (bookingId != null && bookingId.trim().isNotEmpty)
            ? {'bookingId': bookingId.trim()}
            : null,
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = envelope['data'];
          if (data is Map) {
            return Success(
              ServiceSessionModel.fromJson(Map<String, dynamic>.from(data)),
            );
          }
          if (bookingId != null && serviceName != null) {
            return Success(
              ServiceSessionModel(
                bookingId: bookingId,
                serviceName: serviceName,
                chairLabel: 'Chair 01',
                barberName: barberName ?? 'Any barber',
                studioName: studioName ?? 'Naiyo Studio',
                paidAmount: paidAmount ?? 0,
                totalMinutes: 45,
                remainingSeconds: 45 * 60,
                qrPayload: qrPayload ?? 'NAIYO|$bookingId|CHAIR_SYNC',
                isInChair: false,
              ),
            );
          }
          return const ResultError(
            ServerFailure('No active chair session found.'),
          );
        },
      );
    }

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
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.serviceSessionFeedback,
        body: {
          'bookingId': bookingId,
          'rating': rating,
          if (comment != null && comment.trim().isNotEmpty)
            'comment': comment.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) => Success(
          SessionFeedbackModel.fromJson(
            extractApiMap(envelope),
            fallbackBookingId: bookingId,
          ),
        ),
      );
    }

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
