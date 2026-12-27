import 'package:equatable/equatable.dart';

enum LedgerEntryType { opening, orderDebit, paymentCredit }

class CustomerLedgerEntry extends Equatable {
  const CustomerLedgerEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.runningBalance,
    required this.timestamp,
    this.orderId,
    this.paymentMethod,
  });

  final String id;
  final LedgerEntryType type;
  final String title;
  final String subtitle;
  final double amount;
  final double runningBalance;
  final DateTime timestamp;
  final String? orderId;
  final String? paymentMethod;

  bool get isDebit =>
      type == LedgerEntryType.orderDebit || type == LedgerEntryType.opening;

  factory CustomerLedgerEntry.fromJson(Map<String, dynamic> json) {
    return CustomerLedgerEntry(
      id: json['id'] as String? ?? '',
      type: LedgerEntryType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LedgerEntryType.orderDebit,
      ),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      runningBalance: (json['running_balance'] as num?)?.toDouble() ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      orderId: json['order_id'] as String?,
      paymentMethod: json['payment_method'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'subtitle': subtitle,
      'amount': amount,
      'running_balance': runningBalance,
      'timestamp': timestamp.toIso8601String(),
      'order_id': orderId,
      'payment_method': paymentMethod,
    };
  }

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        amount,
        runningBalance,
        timestamp,
        orderId,
        paymentMethod,
      ];
}
