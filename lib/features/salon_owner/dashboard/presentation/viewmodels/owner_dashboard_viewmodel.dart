import 'package:get/get.dart';
import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/usecases/get_owner_dashboard_usecase.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/usecases/toggle_staff_floor_status_usecase.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/usecases/toggle_studio_availability_usecase.dart';

/// MVVM ViewModel for the Salon Owner Home dashboard.
class OwnerDashboardViewModel extends GetxController {
  OwnerDashboardViewModel({
    required this._getOwnerDashboardUseCase,
    required this._toggleStudioAvailabilityUseCase,
    required this._toggleStaffFloorStatusUseCase,
  });

  final GetOwnerDashboardUseCase _getOwnerDashboardUseCase;
  final ToggleStudioAvailabilityUseCase _toggleStudioAvailabilityUseCase;
  final ToggleStaffFloorStatusUseCase _toggleStaffFloorStatusUseCase;

  final Rxn<OwnerDashboard> dashboard = Rxn<OwnerDashboard>();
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

    final result = await _getOwnerDashboardUseCase(const NoParams());

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => dashboard.value = loaded,
    );
  }

  Future<void> toggleStudioAvailability() async {
    final current = dashboard.value;
    if (current == null) return;

    final nextState = !current.isAcceptingBookings;
    final result = await _toggleStudioAvailabilityUseCase(nextState);
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        dashboard.value = current.copyWith(isAcceptingBookings: updated);
      },
    );
  }

  Future<void> toggleStaffFloorStatus(String staffId) async {
    final current = dashboard.value;
    if (current == null) return;

    final result = await _toggleStaffFloorStatusUseCase(staffId);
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
      },
    );
  }
}
