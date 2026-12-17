import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository.dart';

final class CustomerProfileRepositoryImpl implements CustomerProfileRepository {
  CustomerProfileRepositoryImpl(this._storage, {ApiClient? apiClient})
    : _api = apiClient;

  final StorageService _storage;
  final ApiClient? _api;
  String _savedPaymentMethod = 'Apple Pay · Default';

  @override
  Future<Result<CustomerProfile>> getProfile() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.profile);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) async {
          final profile = CustomerProfile.fromJson(extractApiMap(envelope));
          await _cacheProfile(profile);
          return Success(profile);
        },
      );
    }

    try {
      final name = _storage.readString(AppConstants.keyUserName)?.trim();
      final email = _storage.readString(AppConstants.keyUserEmail)?.trim();
      final phone = _storage.readString(AppConstants.keyUserPhone)?.trim();
      final location = _storage.readString(AppConstants.keyUserLocation)?.trim();
      final gender = ProfileValidators.normalizeGender(
        _storage.readString(AppConstants.keyUserGender),
      );
      final age = ProfileValidators.parseValidAge(
        _storage.readString(AppConstants.keyUserAge),
      );
      final photoUrl = _storage.readString(AppConstants.keyUserPhoto)?.trim();

      return Success(
        CustomerProfile(
          name: (name != null && name.isNotEmpty) ? name : 'Aarav Mehta',
          email: (email != null && email.isNotEmpty) ? email : 'aarav@naiyo.app',
          phoneNumber: (phone != null && phone.isNotEmpty)
              ? phone
              : '+1 (212) 555-0148',
          location: (location != null && location.isNotEmpty)
              ? location
              : 'SoHo, New York',
          savedPaymentMethod: _savedPaymentMethod,
          memberTierLabel: 'Naiyo Member',
          gender: gender ?? '',
          age: age,
          profilePhotoUrl:
              (photoUrl != null && photoUrl.isNotEmpty) ? photoUrl : null,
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
    required String gender,
    required int age,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return const ResultError(ValidationFailure('Name cannot be empty.'));
    }
    final normalizedGender = ProfileValidators.normalizeGender(gender);
    if (normalizedGender == null) {
      return const ResultError(
        ValidationFailure(
          'Please select how you identify yourself (Male or Female).',
        ),
      );
    }
    final validAge = ProfileValidators.parseValidAge(age);
    if (validAge == null) {
      return const ResultError(
        ValidationFailure('Please enter a valid age between 1 and 120.'),
      );
    }

    String? resolvedPhotoUrl;
    if (removeProfilePhoto) {
      resolvedPhotoUrl = '';
    } else if (profilePhoto != null) {
      final uploadResult = await uploadOrEncodeProfilePhoto(
        photo: profilePhoto,
        apiClient: _api,
      );
      String? failureMsg;
      uploadResult.fold(
        onFailure: (failure) => failureMsg = failure.message,
        onSuccess: (url) => resolvedPhotoUrl = url,
      );
      if (failureMsg != null) {
        return ResultError(ServerFailure(failureMsg!));
      }
    }

    final api = _api;
    if (api != null) {
      final response = await api.put(
        ApiEndpoints.profile,
        body: {
          'name': trimmedName,
          'email': email.trim(),
          'phoneNumber': phoneNumber.trim(),
          'location': location.trim(),
          'gender': normalizedGender,
          'age': validAge,
          'profilePhotoUrl': ?resolvedPhotoUrl,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) async {
          final profile = CustomerProfile.fromJson(extractApiMap(envelope));
          await _cacheProfile(profile);
          return Success(profile);
        },
      );
    }

    try {
      await _storage.writeString(AppConstants.keyUserName, trimmedName);
      if (email.trim().isNotEmpty) {
        await _storage.writeString(AppConstants.keyUserEmail, email.trim());
      }
      if (phoneNumber.trim().isNotEmpty) {
        await _storage.writeString(AppConstants.keyUserPhone, phoneNumber.trim());
      }
      if (location.trim().isNotEmpty) {
        await _storage.writeString(
          AppConstants.keyUserLocation,
          location.trim(),
        );
      }
      await _storage.writeString(AppConstants.keyUserGender, normalizedGender);
      await _storage.writeString(AppConstants.keyUserAge, validAge.toString());
      if (removeProfilePhoto) {
        await _storage.remove(AppConstants.keyUserPhoto);
      } else if (resolvedPhotoUrl != null && resolvedPhotoUrl!.isNotEmpty) {
        await _storage.writeString(
          AppConstants.keyUserPhoto,
          resolvedPhotoUrl!,
        );
      }
      return await getProfile();
    } catch (e) {
      return ResultError(ServerFailure('Unable to update profile: $e'));
    }
  }

  @override
  Future<Result<CustomerProfile>> updatePaymentMethod(String methodLabel) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.profilePayment,
        body: {'methodLabel': methodLabel},
      );
      if (response.isFailure) {
        return response.fold(
          onFailure: ResultError.new,
          onSuccess: (_) =>
              const ResultError(ServerFailure('Payment update failed')),
        );
      }
      return getProfile();
    }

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
      final api = _api;
      final token = _storage.readString(AppConstants.keyAuthToken);
      if (api != null && token != null && token.isNotEmpty) {
        await api.post(ApiEndpoints.authLogout);
      }
      await _storage.remove(AppConstants.keyAuthToken);
      await _storage.remove(AppConstants.keyUserId);
      await _storage.remove(AppConstants.keyUserPhone);
      await _storage.remove(AppConstants.keyUserRole);
      await _storage.remove(AppConstants.keyUserName);
      await _storage.remove(AppConstants.keyUserEmail);
      await _storage.remove(AppConstants.keyUserLocation);
      await _storage.remove(AppConstants.keyUserLatitude);
      await _storage.remove(AppConstants.keyUserLongitude);
      await _storage.remove(AppConstants.keyUserGender);
      await _storage.remove(AppConstants.keyUserAge);
      await _storage.remove(AppConstants.keyUserPhoto);
      await _storage.remove(AppConstants.keyOnboardingComplete);
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Sign out failed: $e'));
    }
  }

  Future<void> _cacheProfile(CustomerProfile profile) async {
    if (profile.name.isNotEmpty) {
      await _storage.writeString(AppConstants.keyUserName, profile.name);
    }
    if (profile.email.isNotEmpty) {
      await _storage.writeString(AppConstants.keyUserEmail, profile.email);
    }
    if (profile.phoneNumber.isNotEmpty) {
      await _storage.writeString(AppConstants.keyUserPhone, profile.phoneNumber);
    }
    if (profile.location.isNotEmpty) {
      await _storage.writeString(
        AppConstants.keyUserLocation,
        profile.location,
      );
    }
    if (profile.gender.isNotEmpty) {
      await _storage.writeString(AppConstants.keyUserGender, profile.gender);
    }
    if (profile.age != null) {
      await _storage.writeString(
        AppConstants.keyUserAge,
        profile.age!.toString(),
      );
    }
    if (profile.profilePhotoUrl != null && profile.profilePhotoUrl!.isNotEmpty) {
      await _storage.writeString(
        AppConstants.keyUserPhoto,
        profile.profilePhotoUrl!,
      );
    } else {
      await _storage.remove(AppConstants.keyUserPhoto);
    }
  }
}
