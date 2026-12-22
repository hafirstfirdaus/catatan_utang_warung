import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../data/models/debt_model.dart';
import '../../data/services/device_service.dart';
import '../customer/customer_controller.dart';
import '../debt/debt_controller.dart';

class DashboardController extends GetxController {
  final CustomerController customerCtrl = Get.find<CustomerController>();
  final DebtController debtCtrl = Get.find<DebtController>();
  final DeviceService _deviceService = DeviceService();

  final RxBool isOffline = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    final conn = await Connectivity().checkConnectivity();
    isOffline.value = conn.contains(ConnectivityResult.none);
    await Future.wait([
      customerCtrl.fetchCustomers(),
      debtCtrl.fetchDebts(),
    ]);
  }

  double get totalUnpaid => debtCtrl.debts
      .where((d) => d.status != 'LUNAS')
      .fold(0.0, (sum, d) => sum + d.remainingAmount);

  double get totalPaid =>
      debtCtrl.debts.fold(0.0, (sum, d) => sum + d.paidAmount);

  List<DebtModel> get dueOrOverdueDebts =>
      debtCtrl.debts.where((d) => d.status != 'LUNAS').toList();

  Future<void> testReminderNotification() async {
    await _deviceService.showInstantNotification(
      title: 'Pengingat Piutang Warung',
      body:
          'Ada ${dueOrOverdueDebts.length} catatan utang aktif yang perlu dicek hari ini.',
    );
  }
}