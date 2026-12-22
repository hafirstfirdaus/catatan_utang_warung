import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/customer_model.dart';
import '../models/debt_model.dart';
import '../models/payment_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Sesi berakhir, silakan login ulang.');
    }
    return user.uid;
  }

  // ==================== CRUD PELANGGAN ====================

  String generateCustomerId() =>
      _db.collection('users').doc(_uid).collection('customers').doc().id;

  Future<List<CustomerModel>> getCustomers() async {
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('customers')
        .orderBy('name')
        .get();
    return snap.docs
        .map((doc) => CustomerModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<void> saveCustomer(CustomerModel customer, {bool isNew = true}) async {
    final docRef = _db
        .collection('users')
        .doc(_uid)
        .collection('customers')
        .doc(customer.id);
    if (isNew) {
      await docRef.set(customer.toFirestore());
    } else {
      await docRef.update(customer.toFirestore());
    }
  }

  Future<void> deleteCustomer(String customerId) async {
    final customerDebts = await _db
        .collection('users')
        .doc(_uid)
        .collection('debts')
        .where('customerId', isEqualTo: customerId)
        .get();
    for (final doc in customerDebts.docs) {
      await deleteDebt(doc.id);
    }
    await _db
        .collection('users')
        .doc(_uid)
        .collection('customers')
        .doc(customerId)
        .delete();
  }

  // ==================== CRUD UTANG ====================

  String generateDebtId() =>
      _db.collection('users').doc(_uid).collection('debts').doc().id;

  Future<List<DebtModel>> getDebts() async {
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('debts')
        .orderBy('dueDate')
        .get();
    return snap.docs
        .map((doc) => DebtModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<void> saveDebt(DebtModel debt, {bool isNew = true}) async {
    final docRef =
        _db.collection('users').doc(_uid).collection('debts').doc(debt.id);
    if (isNew) {
      await docRef.set(debt.toFirestore());
    } else {
      await docRef.update(debt.toFirestore());
    }
  }

  Future<void> deleteDebt(String debtId) async {
    final debtDoc =
        _db.collection('users').doc(_uid).collection('debts').doc(debtId);
    final paymentsSnap = await debtDoc.collection('payments').get();
    final batch = _db.batch();
    for (final doc in paymentsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(debtDoc);
    await batch.commit();
  }

  // ==================== RIWAYAT CICILAN ====================

  Future<List<PaymentModel>> getPayments(String debtId) async {
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('debts')
        .doc(debtId)
        .collection('payments')
        .orderBy('paidAt', descending: true)
        .get();
    return snap.docs
        .map((doc) => PaymentModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<void> addPayment({
    required String debtId,
    required PaymentModel payment,
    required double newPaidAmount,
    required String newStatus,
  }) async {
    final debtDoc =
        _db.collection('users').doc(_uid).collection('debts').doc(debtId);
    await debtDoc.collection('payments').add(payment.toFirestore());
    await debtDoc.update({
      'paidAmount': newPaidAmount,
      'status': newStatus,
    });
  }
}