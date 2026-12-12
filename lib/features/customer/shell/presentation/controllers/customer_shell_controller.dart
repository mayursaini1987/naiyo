import 'package:get/get.dart';

/// Manages the active bottom navigation tab for the Customer module.
class CustomerShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['tabIndex'] is int) {
      final index = args['tabIndex'] as int;
      if (index >= 0 && index <= 3) {
        currentIndex.value = index;
      }
    }
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
