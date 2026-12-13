import 'package:get/get.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/merchant_dashboard.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/repository/merchant_dashboard_repository.dart';

/// GetX Controller for the Salon Merchant Home dashboard.
class MerchantDashboardController extends GetxController {
  MerchantDashboardController({required this._repository});

  final MerchantDashboardRepository _repository;

  final Rxn<MerchantDashboard> dashboard = Rxn<MerchantDashboard>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getDashboard();

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => dashboard.value = loaded,
    );
  }

  Future<bool> toggleStudioAvailability() async {
    final current = dashboard.value;
    if (current == null) return false;

    errorMessage.value = null;
    final nextState = !current.isAcceptingBookings;
    final result = await _repository.toggleStudioAvailability(nextState);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        dashboard.value = current.copyWith(isAcceptingBookings: updated);
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> toggleStaffFloorStatus(String staffId) async {
    final current = dashboard.value;
    if (current == null) return false;

    errorMessage.value = null;
    final result = await _repository.toggleStaffFloorStatus(staffId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updatedStaff) {
        final nextStaff = current.staff
            .map((s) => s.id == updatedStaff.id ? updatedStaff : s)
            .toList();
        final activeChairs = nextStaff.where((s) => s.isOnFloor).length;
        dashboard.value = current.copyWith(
          staff: nextStaff,
          activeChairsCount: activeChairs,
        );
        ok = true;
      },
    );
    return ok;
  }
}
