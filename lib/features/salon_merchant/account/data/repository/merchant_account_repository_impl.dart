import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account_model.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_payout_record.dart';
import 'package:naiyo/features/salon_merchant/account/data/repository/merchant_account_repository.dart';

final class MerchantAccountRepositoryImpl implements MerchantAccountRepository {
  MerchantAccountRepositoryImpl({
    ApiClient? apiClient,
    StorageService? storageService,
  }) : _api = apiClient,
       _storage = storageService;

  final ApiClient? _api;
  final StorageService? _storage;

  MerchantAccountModel _account = const MerchantAccountModel(
    id: 'merchant_pranav',
    merchantName: 'Pranav Sharma',
    phoneNumber: '+1 (212) 555-0194',
    walletBalance: 1240.00,
    coinsBalance: 480,
    bankAccountMask: 'HDFC ••4821',
  );

  final List<MerchantPayoutRecord> _payoutHistory = [
    const MerchantPayoutRecord(
      id: 'pay_902',
      amount: 1860.00,
      bankAccountMask: 'HDFC ••4821',
      dateLabel: 'Dec 1, 2026',
      statusLabel: 'Settled',
    ),
    const MerchantPayoutRecord(
      id: 'pay_879',
      amount: 1420.00,
      bankAccountMask: 'HDFC ••4821',
      dateLabel: 'Nov 24, 2026',
      statusLabel: 'Settled',
    ),
  ];

  @override
  Future<Result<MerchantAccount>> getAccount() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.merchantAccount);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantAccountModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      return Success(_account);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load merchant account: $e'));
    }
  }

  @override
  Future<Result<MerchantAccount>> updateProfile({
    required String merchantName,
    required String phoneNumber,
  }) async {
    if (merchantName.trim().isEmpty) {
      return const ResultError(ValidationFailure('Name cannot be empty.'));
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.merchantAccount,
        body: {
          'name': merchantName.trim(),
          'merchantName': merchantName.trim(),
          'phoneNumber': phoneNumber.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantAccountModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      _account = MerchantAccountModel(
        id: _account.id,
        merchantName: merchantName.trim(),
        phoneNumber: phoneNumber.trim(),
        walletBalance: _account.walletBalance,
        coinsBalance: _account.coinsBalance,
        bankAccountMask: _account.bankAccountMask,
      );
      return Success(_account);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update profile: $e'));
    }
  }

  @override
  Future<Result<MerchantAccount>> updateBankAccount(String bankAccountMask) async {
    if (bankAccountMask.trim().isEmpty) {
      return const ResultError(
        ValidationFailure('Bank account details cannot be empty.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.merchantAccountBank,
        body: {'bankAccountMask': bankAccountMask.trim()},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantAccountModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      _account = MerchantAccountModel(
        id: _account.id,
        merchantName: _account.merchantName,
        phoneNumber: _account.phoneNumber,
        walletBalance: _account.walletBalance,
        coinsBalance: _account.coinsBalance,
        bankAccountMask: bankAccountMask.trim(),
      );
      return Success(_account);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update bank account: $e'));
    }
  }

  @override
  Future<Result<MerchantAccount>> withdrawBalance(double amount) async {
    if (amount <= 0) {
      return const ResultError(
        ValidationFailure('Valid withdrawal amount is required.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.merchantAccountWithdraw,
        body: {'amount': amount},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantAccountModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      if (amount > _account.walletBalance) {
        return const ResultError(
          ValidationFailure('Insufficient wallet balance.'),
        );
      }
      _account = MerchantAccountModel(
        id: _account.id,
        merchantName: _account.merchantName,
        phoneNumber: _account.phoneNumber,
        walletBalance: _account.walletBalance - amount,
        coinsBalance: _account.coinsBalance,
        bankAccountMask: _account.bankAccountMask,
      );
      _payoutHistory.insert(
        0,
        MerchantPayoutRecord(
          id: 'pay_${DateTime.now().millisecondsSinceEpoch % 10000}',
          amount: amount,
          bankAccountMask: _account.bankAccountMask,
          dateLabel: 'Just now',
          statusLabel: 'Initiated',
        ),
      );
      return Success(_account);
    } catch (e) {
      return ResultError(ServerFailure('Withdrawal failed: $e'));
    }
  }

  @override
  Future<Result<List<MerchantPayoutRecord>>> getPayoutHistory() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.merchantAccount);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          final rawHistory = data['payoutHistory'] as List<dynamic>? ?? const [];
          final records = rawHistory
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (item) => MerchantPayoutRecord.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
          return Success(records);
        },
      );
    }

    try {
      return Success(List<MerchantPayoutRecord>.unmodifiable(_payoutHistory));
    } catch (e) {
      return ResultError(ServerFailure('Unable to load payouts: $e'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      final api = _api;
      final token = _storage?.readString(AppConstants.keyAuthToken);
      if (api != null &&
          (_storage == null || (token != null && token.isNotEmpty))) {
        await api.post(ApiEndpoints.authLogout);
      }
      final storage = _storage;
      if (storage != null) {
        await storage.remove(AppConstants.keyAuthToken);
        await storage.remove(AppConstants.keyUserId);
        await storage.remove(AppConstants.keyUserPhone);
        await storage.remove(AppConstants.keyUserRole);
        await storage.remove(AppConstants.keyUserName);
        await storage.remove(AppConstants.keyUserEmail);
        await storage.remove(AppConstants.keyUserLocation);
        await storage.remove(AppConstants.keyOnboardingComplete);
      }
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Sign out failed: $e'));
    }
  }
}
