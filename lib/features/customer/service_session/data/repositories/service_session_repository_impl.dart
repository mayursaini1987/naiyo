import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/service_session/data/datasources/service_session_remote_datasource.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/service_session.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/session_feedback.dart';
import 'package:naiyo/features/customer/service_session/domain/repositories/service_session_repository.dart';

final class ServiceSessionRepositoryImpl implements ServiceSessionRepository {
  const ServiceSessionRepositoryImpl(this._remoteDataSource);

  final ServiceSessionRemoteDataSource _remoteDataSource;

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
      final session = await _remoteDataSource.fetchActiveSession(
        bookingId: bookingId,
        serviceName: serviceName,
        barberName: barberName,
        studioName: studioName,
        paidAmount: paidAmount,
        qrPayload: qrPayload,
      );
      return Success(session);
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
      final feedback = await _remoteDataSource.submitFeedback(
        bookingId: bookingId,
        rating: rating,
        comment: comment,
      );
      return Success(feedback);
    } catch (e) {
      return ResultError(ServerFailure('Unable to submit feedback: $e'));
    }
  }
}
