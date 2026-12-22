import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../data/models/debt_model.dart';
import '../../data/models/payment_model.dart';
import '../../data/services/device_service.dart';
import '../../data/services/firestore_service.dart';
import '../../data/services/local_db_service.dart';

class DebtController extends GetxController {
  final FirestoreService _firestore = FirestoreService();
  final LocalDbService _localDb = LocalDbService();
  final DeviceService _deviceService = DeviceService();

  final RxList<DebtModel> debts = <DebtModel>[].obs;
  final RxList<PaymentModel> payments = <PaymentModel>[].obs;
  final RxBool isLoading = false.obs;

  List<DebtModel> debtsByCustomer(String customerId) =>
      debts.where((d) => d.customerId == customerId).toList();

  double totalDebtByCustomer(String customerId) => debts
      .where((d) => d.customerId == customerId && d.status != 'LUNAS')
      .fold(0.0, (sum, d) => sum + d.remainingAmount);

  Future<void> fetchDebts() async {
    try {
      isLoading.value = true;
      final conn = await Connectivity().checkConnectivity();
      final online = !conn.contains(ConnectivityResult.none);

      if (online) {
        final data = await _firestore.getDebts();
        debts.assignAll(data);
        await _localDb.cacheDebts(data);
      } else {
        final cached = await _localDb.getCachedDebts();
        debts.assignAll(cached);
      }
    } catch (_) {
      final cached = await _localDb.getCachedDebts();
      debts.assignAll(cached);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveDebt({
    DebtModel? existing,
    required String customerId,
    required String customerName,
    required String itemsNote,
    required double totalAmount,
    required DateTime dueDate,
  }) async {
    try {
      isLoading.value = true;
      final isNew = existing == null;
      final debtId = isNew ? _firestore.generateDebtId() : existing.id;
      final paid = isNew ? 0.0 : existing.paidAmount;
      final status = paid >= totalAmount ? 'LUNAS' : 'BELUM_LUNAS';

      final model = DebtModel(
        id: debtId,
        customerId: customerId,
        customerName: customerName,
        itemsNote: itemsNote.trim(),
        totalAmount: totalAmount,
        paidAmount: paid,
        dueDate: dueDate,
        status: status,
      );

      await _firestore.saveDebt(model, isNew: isNew);
      if (status != 'LUNAS') {
        await _deviceService.scheduleDueReminder(
          notificationId: debtId.hashCode,
          customerName: customerName,
          remainingAmount: totalAmount - paid,
          dueDate: dueDate,
        );
      }
      await fetchDebts();
      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat menyimpan catatan utang: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteDebt(String debtId) async {
    try {
      isLoading.value = true;
      await _firestore.deleteDebt(debtId);
      await _deviceService.cancelReminder(debtId.hashCode);
      await fetchDebts();
      Get.back();
      Get.snackbar('Berhasil', 'Catatan utang dihapus.');
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat menghapus catatan utang: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPayments(String debtId) async {
    try {
      payments.clear();
      final data = await _firestore.getPayments(debtId);
      payments.assignAll(data);
    } catch (_) {}
  }

  Future<bool> addInstallment({
    required DebtModel debt,
    required double amount,
    required String note,
  }) async {
    if (amount <= 0 || amount > debt.remainingAmount) {
      Get.snackbar('Validasi', 'Nominal cicilan melebihi sisa utang.');
      return false;
    }

    try {
      isLoading.value = true;
      final newPaid = debt.paidAmount + amount;
      final newStatus = newPaid >= debt.totalAmount ? 'LUNAS' : 'BELUM_LUNAS';

      final payment = PaymentModel(
        id: '',
        amount: amount,
        paidAt: DateTime.now(),
        note: note.trim().isEmpty ? 'Cicilan utang' : note.trim(),
      );

      await _firestore.addPayment(
        debtId: debt.id,
        payment: payment,
        newPaidAmount: newPaid,
        newStatus: newStatus,
      );

      if (newStatus == 'LUNAS') {
        await _deviceService.cancelReminder(debt.id.hashCode);
      }

      await fetchDebts();
      await fetchPayments(debt.id);
      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Gagal mencatat cicilan: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}