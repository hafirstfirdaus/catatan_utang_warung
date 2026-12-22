import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../data/models/customer_model.dart';
import '../../data/services/device_service.dart';
import '../../data/services/firestore_service.dart';
import '../../data/services/local_db_service.dart';

class CustomerController extends GetxController {
  final FirestoreService _firestore = FirestoreService();
  final LocalDbService _localDb = LocalDbService();
  final DeviceService _deviceService = DeviceService();

  final RxList<CustomerModel> customers = <CustomerModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  List<CustomerModel> get filteredCustomers {
    if (searchQuery.value.isEmpty) return customers;
    return customers
        .where((c) =>
            c.name.toLowerCase().contains(searchQuery.value.toLowerCase()))
        .toList();
  }

  Future<void> fetchCustomers() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final conn = await Connectivity().checkConnectivity();
      final online = !conn.contains(ConnectivityResult.none);

      if (online) {
        final data = await _firestore.getCustomers();
        customers.assignAll(data);
        await _localDb.cacheCustomers(data);
      } else {
        final cached = await _localDb.getCachedCustomers();
        customers.assignAll(cached);
      }
    } catch (e) {
      final cached = await _localDb.getCachedCustomers();
      customers.assignAll(cached);
      errorMessage.value = 'Gagal sinkronisasi online. Menampilkan data lokal.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveCustomer({
    CustomerModel? existing,
    required String name,
    required String phone,
    required String address,
  }) async {
    try {
      isLoading.value = true;
      final isNew = existing == null;
      final model = CustomerModel(
        id: isNew ? _firestore.generateCustomerId() : existing.id,
        name: name.trim(),
        phone: phone.trim(),
        address: address.trim(),
        createdAt: isNew ? DateTime.now() : existing.createdAt,
      );
      await _firestore.saveCustomer(model, isNew: isNew);
      await fetchCustomers();
      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat menyimpan pelanggan: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      isLoading.value = true;
      await _firestore.deleteCustomer(id);
      await fetchCustomers();
      Get.back();
      Get.snackbar('Berhasil', 'Data pelanggan dihapus.');
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat menghapus pelanggan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<PickedContact?> importFromPhoneContacts() {
    return _deviceService.pickContact();
  }
}