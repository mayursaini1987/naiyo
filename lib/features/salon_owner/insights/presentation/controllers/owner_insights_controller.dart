import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/insights_period.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/studio_insights.dart';
import 'package:naiyo/features/salon_owner/insights/data/repository/owner_insights_repository.dart';

/// GetX Controller managing Daily/Weekly/Monthly studio analytics and growth suggestions.
class OwnerInsightsController extends GetxController {
  OwnerInsightsController({required this._repository});

  final OwnerInsightsRepository _repository;

  final Rx<InsightsPeriod> selectedPeriod = InsightsPeriod.weekly.obs;
  final Rxn<StudioInsights> insights = Rxn<StudioInsights>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadInsights(selectedPeriod.value);
  }

  Future<void> selectPeriod(InsightsPeriod period) async {
    selectedPeriod.value = period;
    await loadInsights(period);
  }

  Future<void> loadInsights(InsightsPeriod period) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getInsights(period);
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => insights.value = loaded,
    );
  }
}
