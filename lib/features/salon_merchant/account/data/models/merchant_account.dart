/// Domain entity representing the salon merchant's profile, wallet balance, and coins.
class MerchantAccount {
  const MerchantAccount({
    required this.id,
    required this.merchantName,
    required this.phoneNumber,
    required this.walletBalance,
    required this.coinsBalance,
    required this.bankAccountMask,
    this.gender = '',
    this.age,
    this.profilePhotoUrl,
  });

  final String id;
  final String merchantName;
  final String phoneNumber;
  final double walletBalance;
  final int coinsBalance;
  final String bankAccountMask;
  final String gender;
  final int? age;
  final String? profilePhotoUrl;

  String get initial {
    final trimmed = merchantName.trim();
    return trimmed.isEmpty ? 'P' : trimmed[0].toUpperCase();
  }

  bool get hasRequiredDemographics =>
      (gender == 'Male' || gender == 'Female') && age != null && age! > 0;

  String get formattedBalance {
    final fixed = walletBalance.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0];
    final decimals = parts[1];
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final reverseIndex = whole.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[i]);
    }
    return '\$${buffer.toString()}.$decimals';
  }

  MerchantAccount copyWith({
    String? merchantName,
    String? phoneNumber,
    double? walletBalance,
    int? coinsBalance,
    String? bankAccountMask,
    String? gender,
    int? age,
    String? profilePhotoUrl,
  }) {
    return MerchantAccount(
      id: id,
      merchantName: merchantName ?? this.merchantName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      walletBalance: walletBalance ?? this.walletBalance,
      coinsBalance: coinsBalance ?? this.coinsBalance,
      bankAccountMask: bankAccountMask ?? this.bankAccountMask,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
    );
  }
}
