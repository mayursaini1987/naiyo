import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/domain/repositories/auth_repository.dart';

final class SendOtpParams {
  const SendOtpParams({required this.phoneNumber});

  final String phoneNumber;
}

class SendOtpUseCase implements UseCase<void, SendOtpParams> {
  const SendOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(SendOtpParams params) {
    return _repository.sendOtp(phoneNumber: params.phoneNumber);
  }
}
