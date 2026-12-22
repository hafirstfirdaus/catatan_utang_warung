import 'package:cloud_firestore/cloud_firestore.dart';

class DebtModel {
  final String id;
  final String customerId;
  final String customerName;
  final String itemsNote;
  final double totalAmount;
  final double paidAmount;
  final DateTime dueDate;
  final String status;

  DebtModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.itemsNote,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueDate,
    required this.status,
  });

  double get remainingAmount => totalAmount - paidAmount;

  bool get isOverdue {
    if (status == 'LUNAS') return false;
    final endOfDue = DateTime(dueDate.year, dueDate.month, dueDate.day, 23, 59);
    return DateTime.now().isAfter(endOfDue);
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'itemsNote': itemsNote,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'dueDate': Timestamp.fromDate(dueDate),
      'status': status,
    };
  }

  factory DebtModel.fromFirestore(String docId, Map<String, dynamic> map) {
    return DebtModel(
      id: docId,
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      itemsNote: map['itemsNote'] ?? '',
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      paidAmount: (map['paidAmount'] ?? 0).toDouble(),
      dueDate: map['dueDate'] != null
          ? (map['dueDate'] as Timestamp).toDate()
          : DateTime.now(),
      status: map['status'] ?? 'BELUM_LUNAS',
    );
  }

  Map<String, dynamic> toSqlite() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'itemsNote': itemsNote,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'dueDate': dueDate.toIso8601String(),
      'status': status,
    };
  }

  factory DebtModel.fromSqlite(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'],
      customerId: map['customerId'],
      customerName: map['customerName'],
      itemsNote: map['itemsNote'],
      totalAmount: (map['totalAmount'] as num).toDouble(),
      paidAmount: (map['paidAmount'] as num).toDouble(),
      dueDate: DateTime.parse(map['dueDate']),
      status: map['status'],
    );
  }
}