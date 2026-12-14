import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/profile/data/models/customer_profile.dart';

/// Contract for loading, updating, and signing out a consumer profile.
abstract interface class CustomerProfileRepository {
  Future<Result<CustomerProfile>> getProfile();
  Future<Result<CustomerProfile>> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
    required String location,
    required String gender,
    required int age,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  });
  Future<Result<CustomerProfile>> updatePaymentMethod(String methodLabel);
  Future<Result<void>> signOut();
}
