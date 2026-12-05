import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/service_session.dart';
import 'package:naiyo/features/customer/service_session/domain/repositories/service_session_repository.dart';

final class GetActiveSessionParams {
  const GetActiveSessionParams({
    this.bookingId,
    this.serviceName,
    this.barberName,
    this.studioName,
    this.paidAmount,
    this.qrPayload,
  });

  final String? bookingId;
  final String? serviceName;
  final String? barberName;
  final String? studioName;
  final double? paidAmount;
  final String? qrPayload;
}

class GetActiveSessionUseCase
    implements UseCase<ServiceSession, GetActiveSessionParams> {
  const GetActiveSessionUseCase(this._repository);

  final ServiceSessionRepository _repository;

  @override
  Future<Result<ServiceSession>> call(GetActiveSessionParams params) {
    return _repository.getActiveSession(
      bookingId: params.bookingId,
      serviceName: params.serviceName,
      barberName: params.barberName,
      studioName: params.studioName,
      paidAmount: params.paidAmount,
      qrPayload: params.qrPayload,
    );
  }
}
