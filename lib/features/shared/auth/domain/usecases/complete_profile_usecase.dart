import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/domain/entities/auth_user.dart';
import 'package:naiyo/features/shared/auth/domain/repositories/auth_repository.dart';

final class CompleteProfileParams {
  const CompleteProfileParams({
    required this.name,
    this.email,
    this.city,
  });

  final String name;
  final String? email;
  final String? city;
}

class CompleteProfileUseCase
    implements UseCase<AuthUser, CompleteProfileParams> {
  const CompleteProfileUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthUser>> call(CompleteProfileParams params) {
    return _repository.completeProfile(
      name: params.name,
      email: params.email,
      city: params.city,
    );
  }
}
