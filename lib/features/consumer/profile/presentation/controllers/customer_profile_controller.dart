import 'package:get/get.dart';
import 'package:naiyo/core/services/current_location_service.dart';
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

    final previousLocation = profile.value?.location.trim();
    var ok = false;
    late String nextLocation;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        profile.value = updated;
        if (Get.isRegistered<CustomerHomeController>()) {
          Get.find<CustomerHomeController>().updateUserGender(updated.gender);
        }
        nextLocation = updated.location.trim();
        ok = true;
      },
    );
    if (ok &&
        nextLocation.isNotEmpty &&
        previousLocation?.toLowerCase() != nextLocation.toLowerCase()) {
      if (Get.isRegistered<CurrentLocationService>()) {
        final locationService = Get.find<CurrentLocationService>();
        await locationService.rememberLocation(nextLocation);
        final resolved = await locationService.resolveCoordinatesForAddress(
          nextLocation,
        );
        if (resolved == null) {
          await locationService.clearRememberedCoordinates();
        }
      }
      if (Get.isRegistered<CustomerHomeController>()) {
        final homeController = Get.find<CustomerHomeController>();
        homeController.selectedLocation.value = nextLocation;
        await homeController.loadHomeFeed(location: nextLocation);
      }
    }
    return ok;
  }

  Future<bool> selectPaymentMethod(String method) async {
    errorMessage.value = null;
    final result = await _repository.updatePaymentMethod(method);
    final previousLocation = profile.value?.location.trim();
    var ok = false;
    late String nextLocation;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        profile.value = updated;
        nextLocation = updated.location.trim();
        ok = true;
      },
    );
    if (ok &&
        nextLocation.isNotEmpty &&
        previousLocation?.toLowerCase() != nextLocation.toLowerCase()) {
      if (Get.isRegistered<CurrentLocationService>()) {
        final locationService = Get.find<CurrentLocationService>();
        await locationService.rememberLocation(nextLocation);
        final resolved = await locationService.resolveCoordinatesForAddress(
          nextLocation,
        );
        if (resolved == null) {
          await locationService.clearRememberedCoordinates();
        }
      }
      if (Get.isRegistered<CustomerHomeController>()) {
        final homeController = Get.find<CustomerHomeController>();
        homeController.selectedLocation.value = nextLocation;
        await homeController.loadHomeFeed(location: nextLocation);
      }
    }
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
