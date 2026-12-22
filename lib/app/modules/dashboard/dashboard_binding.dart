import 'package:get/get.dart';
import '../auth/auth_controller.dart';
import '../customer/customer_controller.dart';
import '../debt/debt_controller.dart';
import 'dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
    Get.put<CustomerController>(CustomerController(), permanent: true);
    Get.put<DebtController>(DebtController(), permanent: true);
    Get.lazyPut<DashboardController>(() => DashboardController());
  }
}