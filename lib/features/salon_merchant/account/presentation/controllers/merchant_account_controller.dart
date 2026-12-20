import 'package:get/get.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/session_cleanup_service.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_payout_record.dart';
import 'package:naiyo/features/salon_merchant/account/data/repository/merchant_account_repository.dart';

/// GetX Controller for the Salon Merchant More / Account tab and payout history.
class MerchantAccountController extends GetxController {
  MerchantAccountController({required this._repository});

  final MerchantAccountRepository _repository;

  final Rxn<MerchantAccount> account = Rxn<MerchantAccount>();
  final RxList<MerchantPayoutRecord> payoutHistory = <MerchantPayoutRecord>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  bool _isSigningOut = false;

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
    required String merchantName,
    required String phoneNumber,
    required String gender,
    required int age,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  }) async {
    errorMessage.value = null;
    final result = await _repository.updateProfile(
      merchantName: merchantName,
      phoneNumber: phoneNumber,
      gender: gender,
      age: age,
      profilePhoto: profilePhoto,
      removeProfilePhoto: removeProfilePhoto,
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
    if (_isSigningOut) return;
    _isSigningOut = true;
    try {
      await performLogoutAndResetSession(signOutAction: _repository.signOut);
    } finally {
      _isSigningOut = false;
    }
  }
}
