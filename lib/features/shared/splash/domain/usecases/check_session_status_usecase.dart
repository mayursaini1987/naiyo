import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/splash/domain/entities/session_destination.dart';
import 'package:naiyo/features/shared/splash/domain/repositories/splash_repository.dart';

/// Resolves which module route should open after the splash animation completes.
class CheckSessionStatusUseCase
    implements UseCase<SessionDestination, NoParams> {
  const CheckSessionStatusUseCase(this._repository);

  final SplashRepository _repository;

  @override
  Future<Result<SessionDestination>> call(NoParams params) {
    return _repository.checkSessionStatus();
  }
}
