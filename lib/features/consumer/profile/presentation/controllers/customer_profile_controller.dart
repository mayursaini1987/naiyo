import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/consumer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository.dart';

/// GetX Controller managing the Consumer Profile tab and account actions.
class CustomerProfileController extends GetxController {
  CustomerProfileController({required this._repository});

  final CustomerProfileRepository _repository;

  final Rxn<CustomerProfile> profile = Rxn<CustomerProfile>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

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
  }) async {
    errorMessage.value = null;
    final result = await _repository.updateProfile(
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      location: location,
    );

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
    await _repository.signOut();
    Get.offAllNamed<void>(AppRoutes.login);
  }
}
