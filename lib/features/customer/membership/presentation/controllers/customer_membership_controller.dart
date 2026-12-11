import 'package:get/get.dart';
import 'package:naiyo/features/customer/membership/data/models/membership_plan.dart';
import 'package:naiyo/features/customer/membership/data/repository/customer_membership_repository.dart';

/// GetX Controller managing Naiyo customer membership plan selection and activation.
class CustomerMembershipController extends GetxController {
  CustomerMembershipController({required this._repository});

  final CustomerMembershipRepository _repository;

  final Rxn<MembershipOverview> overview = Rxn<MembershipOverview>();
  final RxBool isAnnualBilling = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadOverview();
  }

  Future<void> loadOverview() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getMembershipOverview();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => overview.value = loaded,
    );
  }

  void toggleBillingCycle(bool annual) {
    isAnnualBilling.value = annual;
  }

  Future<bool> activatePlan(String planId) async {
    isUpdating.value = true;
    errorMessage.value = null;
    final result = await _repository.subscribeToPlan(planId);
    isUpdating.value = false;

    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        overview.value = updated;
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> cancelPlan() async {
    isUpdating.value = true;
    errorMessage.value = null;
    final result = await _repository.cancelMembership();
    isUpdating.value = false;

    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        overview.value = updated;
        ok = true;
      },
    );
    return ok;
  }
}
