import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/domain/entities/auth_user.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';
import 'package:naiyo/features/shared/auth/domain/repositories/auth_repository.dart';

final class VerifyOtpParams {
  const VerifyOtpParams({
    required this.phoneNumber,
    required this.otp,
    required this.role,
  });

  final String phoneNumber;
  final String otp;
  final UserRole role;
}

class VerifyOtpUseCase implements UseCase<AuthUser, VerifyOtpParams> {
  const VerifyOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthUser>> call(VerifyOtpParams params) {
    return _repository.verifyOtp(
      phoneNumber: params.phoneNumber,
      otp: params.otp,
      role: params.role,
    );
  }
}
