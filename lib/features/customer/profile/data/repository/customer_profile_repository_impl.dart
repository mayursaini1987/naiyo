import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/customer/profile/data/repository/customer_profile_repository.dart';

final class CustomerProfileRepositoryImpl implements CustomerProfileRepository {
  CustomerProfileRepositoryImpl(this._storage);

  final StorageService _storage;
  String _savedPaymentMethod = 'Apple Pay · Default';

  @override
  Future<Result<CustomerProfile>> getProfile() async {
    try {
      final name = _storage.readString(AppConstants.keyUserName)?.trim();
      final email = _storage.readString(AppConstants.keyUserEmail)?.trim();
      final phone = _storage.readString(AppConstants.keyUserPhone)?.trim();
      final location = _storage.readString(AppConstants.keyUserLocation)?.trim();

      return Success(
        CustomerProfile(
          name: (name != null && name.isNotEmpty) ? name : 'Aarav Mehta',
          email: (email != null && email.isNotEmpty) ? email : 'aarav@naiyo.app',
          phoneNumber: (phone != null && phone.isNotEmpty)
              ? phone
              : '+1 (212) 555-0148',
          location:
              (location != null && location.isNotEmpty) ? location : 'SoHo, New York',
          savedPaymentMethod: _savedPaymentMethod,
          memberTierLabel: 'Naiyo Member',
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to load profile: $e'));
    }
  }

  @override
  Future<Result<CustomerProfile>> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
    required String location,
  }) async {
    try {
      final trimmedName = name.trim();
      if (trimmedName.isEmpty) {
        return const ResultError(ValidationFailure('Name cannot be empty.'));
      }
      await _storage.writeString(AppConstants.keyUserName, trimmedName);
      if (email.trim().isNotEmpty) {
        await _storage.writeString(AppConstants.keyUserEmail, email.trim());
      }
      if (phoneNumber.trim().isNotEmpty) {
        await _storage.writeString(AppConstants.keyUserPhone, phoneNumber.trim());
      }
      if (location.trim().isNotEmpty) {
        await _storage.writeString(AppConstants.keyUserLocation, location.trim());
      }
      return await getProfile();
    } catch (e) {
      return ResultError(ServerFailure('Unable to update profile: $e'));
    }
  }

  @override
  Future<Result<CustomerProfile>> updatePaymentMethod(String methodLabel) async {
    try {
      _savedPaymentMethod = methodLabel;
      return await getProfile();
    } catch (e) {
      return ResultError(ServerFailure('Unable to update payment method: $e'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _storage.remove(AppConstants.keyAuthToken);
      await _storage.remove(AppConstants.keyUserId);
      await _storage.remove(AppConstants.keyUserPhone);
      await _storage.remove(AppConstants.keyUserRole);
      await _storage.remove(AppConstants.keyUserName);
      await _storage.remove(AppConstants.keyUserEmail);
      await _storage.remove(AppConstants.keyUserLocation);
      await _storage.remove(AppConstants.keyOnboardingComplete);
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Sign out failed: $e'));
    }
  }
}
