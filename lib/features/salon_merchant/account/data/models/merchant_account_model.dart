import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';

class MerchantAccountModel extends MerchantAccount {
  const MerchantAccountModel({
    required super.id,
    required super.merchantName,
    required super.phoneNumber,
    required super.walletBalance,
    required super.coinsBalance,
    required super.bankAccountMask,
    super.gender,
    super.age,
    super.profilePhotoUrl,
  });

  factory MerchantAccountModel.fromJson(Map<String, dynamic> json) {
    final rawPhoto =
        json['profilePhotoUrl'] ?? json['profile_photo_url'];
    final photoString = rawPhoto is String ? rawPhoto.trim() : '';
    return MerchantAccountModel(
      id: parseJsonString(json['id']),
      merchantName: parseJsonString(
        json['merchantName'] ?? json['name'],
        'Salon Merchant',
      ),
      phoneNumber: parseJsonString(
        json['phoneNumber'] ?? json['phone_number'],
      ),
      walletBalance: parseJsonDouble(json['walletBalance'] ?? json['balance']),
      coinsBalance: parseJsonInt(json['coinsBalance'], 480),
      bankAccountMask: parseJsonString(
        json['bankAccountMask'],
        '**** 4821',
      ),
      gender: ProfileValidators.normalizeGender(json['gender'] as String?) ?? '',
      age: ProfileValidators.parseValidAge(json['age']),
      profilePhotoUrl: photoString.isNotEmpty ? photoString : null,
    );
  }
}
