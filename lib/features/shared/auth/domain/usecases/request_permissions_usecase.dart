import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/domain/repositories/auth_repository.dart';

class RequestNotificationPermissionUseCase
    implements UseCase<AppPermissionStatus, NoParams> {
  const RequestNotificationPermissionUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AppPermissionStatus>> call(NoParams params) {
    return _repository.requestNotificationPermission();
  }
}

class RequestLocationPermissionUseCase
    implements UseCase<AppPermissionStatus, NoParams> {
  const RequestLocationPermissionUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AppPermissionStatus>> call(NoParams params) {
    return _repository.requestLocationPermission();
  }
}
