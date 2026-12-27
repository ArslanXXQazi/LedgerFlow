import 'package:equatable/equatable.dart';

class OrderItemModel extends Equatable {
  const OrderItemModel({
    required this.productId,
    required this.productNameSnapshot,
    required this.unitPriceSnapshot,
    required this.qty,
  });

  final String productId;
  final String productNameSnapshot;
  final double unitPriceSnapshot;
  final int qty;

  double get lineTotal => unitPriceSnapshot * qty;

  OrderItemModel copyWith({
    String? productId,
    String? productNameSnapshot,
    double? unitPriceSnapshot,
    int? qty,
  }) {
    return OrderItemModel(
      productId: productId ?? this.productId,
      productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
      unitPriceSnapshot: unitPriceSnapshot ?? this.unitPriceSnapshot,
      qty: qty ?? this.qty,
    );
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['product_id'] as String? ?? '',
      productNameSnapshot: json['product_name_snapshot'] as String? ?? '',
      unitPriceSnapshot:
          (json['unit_price_snapshot'] as num?)?.toDouble() ?? 0,
      qty: (json['qty'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name_snapshot': productNameSnapshot,
      'unit_price_snapshot': unitPriceSnapshot,
      'qty': qty,
      'line_total': lineTotal,
    };
  }

  @override
  List<Object?> get props =>
      [productId, productNameSnapshot, unitPriceSnapshot, qty];
}
