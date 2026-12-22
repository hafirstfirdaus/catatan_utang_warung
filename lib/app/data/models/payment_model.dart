import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final double amount;
  final DateTime paidAt;
  final String note;

  PaymentModel({
    required this.id,
    required this.amount,
    required this.paidAt,
    required this.note,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'amount': amount,
      'paidAt': Timestamp.fromDate(paidAt),
      'note': note,
    };
  }

  factory PaymentModel.fromFirestore(String docId, Map<String, dynamic> map) {
    return PaymentModel(
      id: docId,
      amount: (map['amount'] ?? 0).toDouble(),
      paidAt: map['paidAt'] != null
          ? (map['paidAt'] as Timestamp).toDate()
          : DateTime.now(),
      note: map['note'] ?? '',
    );
  }
}