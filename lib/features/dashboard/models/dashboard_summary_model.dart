import 'package:equatable/equatable.dart';

import '../../orders/models/order_model.dart';
import '../../products/models/product_model.dart';

class DashboardSummaryModel extends Equatable {
  const DashboardSummaryModel({
    required this.todaySales,
    required this.monthSales,
    required this.totalPendingDues,
    required this.pendingOrdersCount,
    required this.myOrdersTodayCount,
    required this.pendingDeliveriesCount,
    required this.activeOrdersCount,
    required this.lowStockCount,
    required this.lowStockProducts,
    required this.pendingDeliveryOrders,
    required this.recentOrders,
  });

  final double todaySales;
  final double monthSales;
  final double totalPendingDues;
  final int pendingOrdersCount;
  final int myOrdersTodayCount;
  final int pendingDeliveriesCount;
  final int activeOrdersCount;
  final int lowStockCount;
  final List<ProductModel> lowStockProducts;
  final List<OrderModel> pendingDeliveryOrders;
  final List<OrderModel> recentOrders;

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      todaySales: (json['today_sales'] as num?)?.toDouble() ?? 0,
      monthSales: (json['month_sales'] as num?)?.toDouble() ?? 0,
      totalPendingDues: (json['total_pending_dues'] as num?)?.toDouble() ?? 0,
      pendingOrdersCount: (json['pending_orders_count'] as num?)?.toInt() ?? 0,
      myOrdersTodayCount: (json['my_orders_today_count'] as num?)?.toInt() ?? 0,
      pendingDeliveriesCount:
          (json['pending_deliveries_count'] as num?)?.toInt() ?? 0,
      activeOrdersCount: (json['active_orders_count'] as num?)?.toInt() ?? 0,
      lowStockCount: (json['low_stock_count'] as num?)?.toInt() ?? 0,
      lowStockProducts: ((json['low_stock_products'] as List?) ?? const [])
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pendingDeliveryOrders:
          ((json['pending_delivery_orders'] as List?) ?? const [])
              .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
              .toList(),
      recentOrders: ((json['recent_orders'] as List?) ?? const [])
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'today_sales': todaySales,
        'month_sales': monthSales,
        'total_pending_dues': totalPendingDues,
        'pending_orders_count': pendingOrdersCount,
        'my_orders_today_count': myOrdersTodayCount,
        'pending_deliveries_count': pendingDeliveriesCount,
        'active_orders_count': activeOrdersCount,
        'low_stock_count': lowStockCount,
        'low_stock_products': lowStockProducts.map((e) => e.toJson()).toList(),
        'pending_delivery_orders':
            pendingDeliveryOrders.map((e) => e.toJson()).toList(),
        'recent_orders': recentOrders.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [
        todaySales,
        monthSales,
        totalPendingDues,
        pendingOrdersCount,
        myOrdersTodayCount,
        pendingDeliveriesCount,
        activeOrdersCount,
        lowStockCount,
        lowStockProducts,
        pendingDeliveryOrders,
        recentOrders,
      ];
}
