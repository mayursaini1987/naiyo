import 'package:get/get.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/session_cleanup_service.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository.dart';

/// GetX Controller managing the Consumer Profile tab and account actions.
class CustomerProfileController extends GetxController {
  CustomerProfileController({required this._repository});

  final CustomerProfileRepository _repository;

  final Rxn<CustomerProfile> profile = Rxn<CustomerProfile>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  bool _isSigningOut = false;

  static const List<String> paymentMethodOptions = [
    'Apple Pay · Default',
    'Visa •••• 4242',
    'UPI · aarav@okaxis',
    'Naiyo Wallet + Card',
  ];

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getProfile();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => profile.value = loaded,
    );
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
    required String location,
    required String gender,
    required int age,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  }) async {
    errorMessage.value = null;
    final result = await _repository.updateProfile(
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      location: location,
      gender: gender,
      age: age,
      profilePhoto: profilePhoto,
      removeProfilePhoto: removeProfilePhoto,
    );

    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        profile.value = updated;
        if (Get.isRegistered<CustomerHomeController>()) {
          Get.find<CustomerHomeController>().updateUserGender(updated.gender);
        }
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> selectPaymentMethod(String method) async {
    errorMessage.value = null;
    final result = await _repository.updatePaymentMethod(method);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        profile.value = updated;
        ok = true;
      },
    );
    return ok;
  }

  Future<void> signOut() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    try {
      await performLogoutAndResetSession(signOutAction: _repository.signOut);
    } finally {
      _isSigningOut = false;
    }
  }
}
