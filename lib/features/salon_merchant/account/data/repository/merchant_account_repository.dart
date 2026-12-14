import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_payout_record.dart';

/// Contract for Salon Merchant profile updates, wallet balance, bank details, and payout withdrawals.
abstract interface class MerchantAccountRepository {
  Future<Result<MerchantAccount>> getAccount();

  Future<Result<MerchantAccount>> updateProfile({
    required String merchantName,
    required String phoneNumber,
    required String gender,
    required int age,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  });

  Future<Result<MerchantAccount>> updateBankAccount(String bankAccountMask);

  Future<Result<MerchantAccount>> withdrawBalance(double amount);

  Future<Result<List<MerchantPayoutRecord>>> getPayoutHistory();

  Future<Result<void>> signOut();
}
