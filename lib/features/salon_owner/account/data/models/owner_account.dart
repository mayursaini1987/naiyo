/// Domain entity representing the salon owner's profile, wallet balance, and coins.
class OwnerAccount {
  const OwnerAccount({
    required this.id,
    required this.ownerName,
    required this.phoneNumber,
    required this.walletBalance,
    required this.coinsBalance,
    required this.bankAccountMask,
  });

  final String id;
  final String ownerName;
  final String phoneNumber;
  final double walletBalance;
  final int coinsBalance;
  final String bankAccountMask;

  String get initial {
    final trimmed = ownerName.trim();
    return trimmed.isEmpty ? 'P' : trimmed[0].toUpperCase();
  }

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

  OwnerAccount copyWith({
    String? ownerName,
    String? phoneNumber,
    double? walletBalance,
    int? coinsBalance,
    String? bankAccountMask,
  }) {
    return OwnerAccount(
      id: id,
      ownerName: ownerName ?? this.ownerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      walletBalance: walletBalance ?? this.walletBalance,
      coinsBalance: coinsBalance ?? this.coinsBalance,
      bankAccountMask: bankAccountMask ?? this.bankAccountMask,
    );
  }
}
