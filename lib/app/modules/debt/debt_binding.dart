import 'package:get/get.dart';
import 'debt_controller.dart';

class DebtBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DebtController>()) {
      Get.put<DebtController>(DebtController(), permanent: true);
    }
  }
}