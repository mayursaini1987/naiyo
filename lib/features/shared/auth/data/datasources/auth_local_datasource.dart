import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user_model.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';

/// Persists authenticated session state locally.
abstract interface class AuthLocalDataSource {
  Future<void> saveSession({required String token, required AuthUserModel user});
  AuthUserModel? readSessionUser();
}

final class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final StorageService _storage;

  @override
  Future<void> saveSession({
    required String token,
    required AuthUserModel user,
  }) async {
    await _storage.writeString(AppConstants.keyAuthToken, token);
    await _storage.writeString(AppConstants.keyUserId, user.id);
    await _storage.writeString(AppConstants.keyUserPhone, user.phoneNumber);
    await _storage.writeString(AppConstants.keyUserRole, user.role.storageValue);
    if (user.name != null) {
      await _storage.writeString(AppConstants.keyUserName, user.name!);
    }
    await _storage.writeBool(
      AppConstants.keyOnboardingComplete,
      user.isOnboardingComplete,
    );
  }

  @override
  AuthUserModel? readSessionUser() {
    final id = _storage.readString(AppConstants.keyUserId);
    final phone = _storage.readString(AppConstants.keyUserPhone);
    if (id == null || phone == null) return null;

    return AuthUserModel(
      id: id,
      phoneNumber: phone,
      role: UserRole.fromString(_storage.readString(AppConstants.keyUserRole)),
      name: _storage.readString(AppConstants.keyUserName),
      isOnboardingComplete:
          _storage.readBool(AppConstants.keyOnboardingComplete) ?? false,
    );
  }
}
