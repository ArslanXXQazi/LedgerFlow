import 'package:equatable/equatable.dart';

import 'order_item_model.dart';

enum OrderStatus {
  pending('pending'),
  confirmed('confirmed'),
  delivered('delivered'),
  cancelled('cancelled');

  const OrderStatus(this.value);
  final String value;

  static OrderStatus fromString(String? raw) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == raw?.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }

  bool get isFinal => this == delivered || this == cancelled;
}

class OrderModel extends Equatable {
  const OrderModel({
    required this.id,
    required this.orderNo,
    required this.customerId,
    required this.customerName,
    required this.createdByUserId,
    required this.createdByName,
    required this.status,
    required this.items,
    required this.paidAmount,
    this.notes = '',
    this.cancelReason,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderNo;
  final String customerId;
  final String customerName;
  final String createdByUserId;
  final String createdByName;
  final OrderStatus status;
  final List<OrderItemModel> items;
  final double paidAmount;
  final String notes;
  final String? cancelReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get totalAmount =>
      items.fold(0, (sum, item) => sum + item.lineTotal);
  double get dueAmount =>
      status == OrderStatus.cancelled ? 0 : (totalAmount - paidAmount).clamp(0, double.infinity);
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.qty);
  bool get needsRefundReview =>
      status == OrderStatus.cancelled && paidAmount > 0;

  OrderModel copyWith({
    String? id,
    String? orderNo,
    String? customerId,
    String? customerName,
    String? createdByUserId,
    String? createdByName,
    OrderStatus? status,
    List<OrderItemModel>? items,
    double? paidAmount,
    String? notes,
    String? cancelReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdByName: createdByName ?? this.createdByName,
      status: status ?? this.status,
      items: items ?? this.items,
      paidAmount: paidAmount ?? this.paidAmount,
      notes: notes ?? this.notes,
      cancelReason: cancelReason ?? this.cancelReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return OrderModel(
      id: json['id'] as String? ?? '',
      orderNo: json['order_no'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      createdByUserId: json['created_by_user_id'] as String? ?? '',
      createdByName: json['created_by_name'] as String? ?? '',
      status: OrderStatus.fromString(json['status'] as String?),
      items: rawItems
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String? ?? '',
      cancelReason: json['cancel_reason'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_no': orderNo,
      'customer_id': customerId,
      'customer_name': customerName,
      'created_by_user_id': createdByUserId,
      'created_by_name': createdByName,
      'status': status.value,
      'items': items.map((e) => e.toJson()).toList(),
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'due_amount': dueAmount,
      'notes': notes,
      'cancel_reason': cancelReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        orderNo,
        customerId,
        status,
        items,
        paidAmount,
        notes,
        cancelReason,
        createdAt,
        updatedAt,
      ];
}
