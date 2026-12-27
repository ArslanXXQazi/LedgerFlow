import 'package:equatable/equatable.dart';

class NamedMetric extends Equatable {
  const NamedMetric({
    required this.label,
    required this.amount,
    required this.count,
  });

  final String label;
  final double amount;
  final int count;

  factory NamedMetric.fromJson(Map<String, dynamic> json) => NamedMetric(
        label: json['label'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        count: (json['count'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'amount': amount,
        'count': count,
      };

  @override
  List<Object?> get props => [label, amount, count];
}

class ReportSummaryModel extends Equatable {
  const ReportSummaryModel({
    required this.totalSales,
    required this.totalCollected,
    required this.totalPendingDues,
    required this.totalOrders,
    required this.cancelledOrders,
    required this.lowStockItems,
    required this.topProducts,
    required this.salesByCategory,
    required this.paymentsByMethod,
  });

  final double totalSales;
  final double totalCollected;
  final double totalPendingDues;
  final int totalOrders;
  final int cancelledOrders;
  final int lowStockItems;
  final List<NamedMetric> topProducts;
  final List<NamedMetric> salesByCategory;
  final List<NamedMetric> paymentsByMethod;

  factory ReportSummaryModel.fromJson(Map<String, dynamic> json) =>
      ReportSummaryModel(
        totalSales: (json['total_sales'] as num?)?.toDouble() ?? 0,
        totalCollected: (json['total_collected'] as num?)?.toDouble() ?? 0,
        totalPendingDues: (json['total_pending_dues'] as num?)?.toDouble() ?? 0,
        totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
        cancelledOrders: (json['cancelled_orders'] as num?)?.toInt() ?? 0,
        lowStockItems: (json['low_stock_items'] as num?)?.toInt() ?? 0,
        topProducts: ((json['top_products'] as List?) ?? const [])
            .map((e) => NamedMetric.fromJson(e as Map<String, dynamic>))
            .toList(),
        salesByCategory: ((json['sales_by_category'] as List?) ?? const [])
            .map((e) => NamedMetric.fromJson(e as Map<String, dynamic>))
            .toList(),
        paymentsByMethod: ((json['payments_by_method'] as List?) ?? const [])
            .map((e) => NamedMetric.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'total_sales': totalSales,
        'total_collected': totalCollected,
        'total_pending_dues': totalPendingDues,
        'total_orders': totalOrders,
        'cancelled_orders': cancelledOrders,
        'low_stock_items': lowStockItems,
        'top_products': topProducts.map((e) => e.toJson()).toList(),
        'sales_by_category': salesByCategory.map((e) => e.toJson()).toList(),
        'payments_by_method': paymentsByMethod.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [
        totalSales,
        totalCollected,
        totalPendingDues,
        totalOrders,
        cancelledOrders,
        lowStockItems,
        topProducts,
        salesByCategory,
        paymentsByMethod,
      ];
}
