import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_payout_record.dart';
import 'package:naiyo/features/salon_owner/account/data/repository/owner_account_repository.dart';

/// GetX Controller for the Salon Owner More / Account tab and payout history.
class OwnerAccountController extends GetxController {
  OwnerAccountController({required this._repository});

  final OwnerAccountRepository _repository;

  final Rxn<OwnerAccount> account = Rxn<OwnerAccount>();
  final RxList<OwnerPayoutRecord> payoutHistory = <OwnerPayoutRecord>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadAccount();
  }

  Future<void> loadAccount() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getAccount();
    final historyResult = await _repository.getPayoutHistory();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => account.value = loaded,
    );
    historyResult.fold(
      onFailure: (_) {},
      onSuccess: payoutHistory.assignAll,
    );
  }

  Future<bool> updateProfile({
    required String ownerName,
    required String phoneNumber,
  }) async {
    errorMessage.value = null;
    final result = await _repository.updateProfile(
      ownerName: ownerName,
      phoneNumber: phoneNumber,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        account.value = updated;
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> updateBankAccount(String bankAccountMask) async {
    errorMessage.value = null;
    final result = await _repository.updateBankAccount(bankAccountMask);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        account.value = updated;
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> withdrawAll() async {
    final balance = account.value?.walletBalance ?? 0;
    if (balance <= 0) return false;

    errorMessage.value = null;
    final result = await _repository.withdrawBalance(balance);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        account.value = updated;
        ok = true;
      },
    );
    if (ok) {
      final historyResult = await _repository.getPayoutHistory();
      historyResult.fold(
        onFailure: (_) {},
        onSuccess: payoutHistory.assignAll,
      );
    }
    return ok;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    Get.offAllNamed<void>(AppRoutes.login);
  }
}
