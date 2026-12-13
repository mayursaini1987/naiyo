import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_payout_record.dart';

/// Contract for Salon Owner profile updates, wallet balance, bank details, and payout withdrawals.
abstract interface class OwnerAccountRepository {
  Future<Result<OwnerAccount>> getAccount();

  Future<Result<OwnerAccount>> updateProfile({
    required String ownerName,
    required String phoneNumber,
  });

  Future<Result<OwnerAccount>> updateBankAccount(String bankAccountMask);

  Future<Result<OwnerAccount>> withdrawBalance(double amount);

  Future<Result<List<OwnerPayoutRecord>>> getPayoutHistory();

  Future<Result<void>> signOut();
}
