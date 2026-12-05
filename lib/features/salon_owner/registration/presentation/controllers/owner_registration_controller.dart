import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_owner/registration/data/repository/owner_registration_repository.dart';

/// GetX Controller managing the 24-hour Studio Verification tracker and offered services.
class OwnerRegistrationController extends GetxController {
  OwnerRegistrationController({required this._repository});

  final OwnerRegistrationRepository _repository;

  final Rxn<StudioVerificationStatus> status = Rxn<StudioVerificationStatus>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadVerificationStatus();
  }

  Future<void> loadVerificationStatus() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getVerificationStatus();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => status.value = loaded,
    );
  }

  Future<bool> saveSelectedServices(List<String> services) async {
    final current = status.value;
    if (current == null) return false;

    final result = await _repository.updateSelectedServices(services);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        status.value = current.copyWith(selectedServices: updated);
        ok = true;
      },
    );
    return ok;
  }
}
