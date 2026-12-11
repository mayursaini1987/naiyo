import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/profile/data/models/customer_profile.dart';

/// Contract for loading, updating, and signing out a customer profile.
abstract interface class CustomerProfileRepository {
  Future<Result<CustomerProfile>> getProfile();
  Future<Result<CustomerProfile>> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
    required String location,
  });
  Future<Result<CustomerProfile>> updatePaymentMethod(String methodLabel);
  Future<Result<void>> signOut();
}
