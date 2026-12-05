import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';

class OwnerAccountModel extends OwnerAccount {
  const OwnerAccountModel({
    required super.id,
    required super.ownerName,
    required super.phoneNumber,
    required super.walletBalance,
    required super.coinsBalance,
    required super.bankAccountMask,
  });
}
