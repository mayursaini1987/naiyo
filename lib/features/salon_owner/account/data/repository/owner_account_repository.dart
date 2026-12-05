import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';

/// Contract for Salon Owner profile updates, wallet balance, and payout withdrawals.
abstract interface class OwnerAccountRepository {
  Future<Result<OwnerAccount>> getAccount();

  Future<Result<OwnerAccount>> updateProfile({
    required String ownerName,
    required String phoneNumber,
  });

  Future<Result<OwnerAccount>> withdrawBalance(double amount);
}
