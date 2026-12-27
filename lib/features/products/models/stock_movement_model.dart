import 'package:equatable/equatable.dart';

enum StockMovementType {
  restock('restock'),
  orderCreated('order_created'),
  orderCancelled('order_cancelled'),
  adjustment('adjustment');

  const StockMovementType(this.value);
  final String value;

  static StockMovementType fromString(String? raw) {
    return StockMovementType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => StockMovementType.adjustment,
    );
  }
}

class StockMovementModel extends Equatable {
  const StockMovementModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.qtyDelta,
    required this.previousQty,
    required this.newQty,
    required this.userId,
    required this.userName,
    this.orderId,
    this.orderNo,
    this.note = '',
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String productName;
  final StockMovementType type;
  final int qtyDelta;
  final int previousQty;
  final int newQty;
  final String userId;
  final String userName;
  final String? orderId;
  final String? orderNo;
  final String note;
  final DateTime createdAt;

  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    return StockMovementModel(
      id: json['id'] as String? ?? '',
      productId: json['product_id'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      type: StockMovementType.fromString(json['type'] as String?),
      qtyDelta: (json['qty_delta'] as num?)?.toInt() ?? 0,
      previousQty: (json['previous_qty'] as num?)?.toInt() ?? 0,
      newQty: (json['new_qty'] as num?)?.toInt() ?? 0,
      userId: json['user_id'] as String? ?? '',
      userName: json['user_name'] as String? ?? '',
      orderId: json['order_id'] as String?,
      orderNo: json['order_no'] as String?,
      note: json['note'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'type': type.value,
      'qty_delta': qtyDelta,
      'previous_qty': previousQty,
      'new_qty': newQty,
      'user_id': userId,
      'user_name': userName,
      'order_id': orderId,
      'order_no': orderNo,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        type,
        qtyDelta,
        previousQty,
        newQty,
        userId,
        orderId,
        note,
        createdAt,
      ];
}
