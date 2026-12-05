import 'package:get/get.dart';

/// Manages the active bottom navigation tab for the Salon Owner module.
class OwnerShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
