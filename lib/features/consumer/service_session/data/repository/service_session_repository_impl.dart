import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/service_session/data/models/service_session.dart';
import 'package:naiyo/features/consumer/service_session/data/models/service_session_model.dart';
import 'package:naiyo/features/consumer/service_session/data/models/session_feedback.dart';
import 'package:naiyo/features/consumer/service_session/data/repository/service_session_repository.dart';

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
  Future<Result<ServiceSession>> checkInByQr({
    required String bookingId,
    String? qrPayload,
    String? chairLabel,
  }) async {
    final cleanId = bookingId.trim();
    if (cleanId.isEmpty) {
      return const ResultError(ValidationFailure('Booking ID is required.'));
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsCheckIn,
        body: {
          'bookingId': cleanId,
          if (qrPayload != null && qrPayload.trim().isNotEmpty)
            'qrPayload': qrPayload.trim(),
          if (chairLabel != null && chairLabel.trim().isNotEmpty)
            'chairLabel': chairLabel.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final map = extractApiMap(envelope);
          final resolvedCode = (map['bookingCode'] ?? map['id'] ?? cleanId)
              .toString();
          return Success(
            ServiceSessionModel.fromJson({
              ...map,
              'bookingCode': resolvedCode,
              'qrPayload':
                  map['qrPayload'] ??
                  qrPayload ??
                  'NAIYO|$resolvedCode|CHAIR_SYNC',
              'isInChair': (map['status'] ?? 'live') == 'live',
              'isQrScanned': true,
              'qrScannedAt':
                  map['qrScannedAt'] ?? DateTime.now().toIso8601String(),
              'qrScannedBy': map['qrScannedBy'] ?? 'consumer',
              'attendanceStatus': map['attendanceStatus'] ?? 'checked_in',
            }),
          );
        },
      );
    }

    return Success(
      ServiceSessionModel(
        bookingId: cleanId,
        serviceName: 'Atelier Cut & Beard',
        chairLabel: chairLabel ?? 'Chair 02',
        barberName: 'Julien Moreau',
        studioName: 'Maison Noir Grooming',
        paidAmount: 48,
        totalMinutes: 45,
        remainingSeconds: 45 * 60,
        qrPayload: qrPayload ?? 'NAIYO|$cleanId|CHAIR_SYNC',
        isInChair: true,
        isQrScanned: true,
        qrScannedAt: DateTime.now(),
        qrScannedBy: 'consumer',
        attendanceStatus: 'checked_in',
      ),
    );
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
