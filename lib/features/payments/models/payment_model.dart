import 'package:equatable/equatable.dart';

enum PaymentMethod {
  cash('cash', 'Cash'),
  bank('bank', 'Bank'),
  easypaisa('easypaisa', 'Easypaisa'),
  jazzcash('jazzcash', 'JazzCash');

  const PaymentMethod(this.value, this.label);
  final String value;
  final String label;

  static PaymentMethod fromString(String? raw) {
    return PaymentMethod.values.firstWhere(
      (e) => e.value == raw?.toLowerCase(),
      orElse: () => PaymentMethod.cash,
    );
  }
}

class PaymentModel extends Equatable {
  const PaymentModel({
    required this.id,
    required this.orderId,
    required this.orderNo,
    required this.customerId,
    required this.customerName,
    required this.amount,
    required this.method,
    this.referenceNo = '',
    this.receiptLabel,
    required this.receivedByUserId,
    required this.receivedByName,
    this.note = '',
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String orderNo;
  final String customerId;
  final String customerName;
  final double amount;
  final PaymentMethod method;
  final String referenceNo;
  final String? receiptLabel;
  final String receivedByUserId;
  final String receivedByName;
  final String note;
  final DateTime createdAt;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String? ?? '',
      orderId: json['order_id'] as String? ?? '',
      orderNo: json['order_no'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      method: PaymentMethod.fromString(json['method'] as String?),
      referenceNo: json['reference_no'] as String? ?? '',
      receiptLabel: json['receipt_label'] as String?,
      receivedByUserId: json['received_by_user_id'] as String? ?? '',
      receivedByName: json['received_by_name'] as String? ?? '',
      note: json['note'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'order_no': orderNo,
      'customer_id': customerId,
      'customer_name': customerName,
      'amount': amount,
      'method': method.value,
      'reference_no': referenceNo,
      'receipt_label': receiptLabel,
      'received_by_user_id': receivedByUserId,
      'received_by_name': receivedByName,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        orderId,
        customerId,
        amount,
        method,
        referenceNo,
        receiptLabel,
        receivedByUserId,
        createdAt,
      ];
}
