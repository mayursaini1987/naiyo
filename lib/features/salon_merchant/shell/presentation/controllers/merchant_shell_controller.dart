import 'package:get/get.dart';

/// Manages the active bottom navigation tab for the Salon Merchant module.
class MerchantShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
