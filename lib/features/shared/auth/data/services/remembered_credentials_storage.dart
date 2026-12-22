import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Persisted login credentials retained when Remember Me is enabled.
final class RememberedCredentials {
  const RememberedCredentials({
    required this.email,
    required this.password,
    this.role,
  });

  final String email;
  final String password;
  final UserRole? role;
}

/// Manages Remember Me credentials in [StorageService].
abstract final class RememberedCredentialsStorage {
  /// Returns remembered login credentials if present and enabled in [storage].
  static RememberedCredentials? read(StorageService? storage) {
    if (storage == null) return null;

    final flag = storage.readBool(AppConstants.keyRememberMe);
    if (flag == false) return null;

    final email = storage.readString(AppConstants.keyRememberedEmail)?.trim();
    if (email == null || email.isEmpty) return null;

    final password = storage.readString(AppConstants.keyRememberedPassword) ?? '';
    // Only treat pre-populated entries without an explicit flag as active when
    // both email and password are present.
    if (flag == null && password.isEmpty) return null;

    final rawRole = storage.readString(AppConstants.keyRememberedRole)?.trim();
    final role = (rawRole != null && rawRole.isNotEmpty)
        ? UserRole.fromString(rawRole)
        : null;

    return RememberedCredentials(
      email: email,
      password: password,
      role: role,
    );
  }

  /// Saves [email], [password], and optional [role] for future logins.
  static Future<void> save(
    StorageService? storage, {
    required String email,
    required String password,
    UserRole? role,
  }) async {
    if (storage == null) return;
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) return;

    await storage.writeBool(AppConstants.keyRememberMe, true);
    await storage.writeString(AppConstants.keyRememberedEmail, trimmedEmail);
    await storage.writeString(AppConstants.keyRememberedPassword, password);
    if (role != null) {
      await storage.writeString(
        AppConstants.keyRememberedRole,
        role.storageValue,
      );
    }
  }

  /// Removes all Remember Me keys from [storage].
  static Future<void> clear(StorageService? storage) async {
    if (storage == null) return;
    await storage.remove(AppConstants.keyRememberMe);
    await storage.remove(AppConstants.keyRememberedEmail);
    await storage.remove(AppConstants.keyRememberedPassword);
    await storage.remove(AppConstants.keyRememberedRole);
  }

  /// Clears only the saved password when [email] resets its password so a stale
  /// password is not prefilled on the login screen.
  static Future<void> clearPasswordForEmail(
    StorageService? storage, {
    required String email,
  }) async {
    if (storage == null) return;
    final savedEmail =
        storage.readString(AppConstants.keyRememberedEmail)?.trim();
    if (savedEmail == null ||
        savedEmail.toLowerCase() != email.trim().toLowerCase()) {
      return;
    }
    await storage.remove(AppConstants.keyRememberedPassword);
  }

  /// Clears all local keys in [storage] while retaining active Remember Me credentials.
  static Future<void> clearStoragePreservingRemembered(
    StorageService storage,
  ) async {
    final preserved = read(storage);
    await storage.clear();
    if (preserved == null) return;

    await storage.writeBool(AppConstants.keyRememberMe, true);
    await storage.writeString(
      AppConstants.keyRememberedEmail,
      preserved.email,
    );
    if (preserved.password.isNotEmpty) {
      await storage.writeString(
        AppConstants.keyRememberedPassword,
        preserved.password,
      );
    }
    if (preserved.role != null) {
      await storage.writeString(
        AppConstants.keyRememberedRole,
        preserved.role!.storageValue,
      );
    }
  }
}
