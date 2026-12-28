import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../payments/models/payment_model.dart';
import '../models/order_model.dart';

class PaginatedOrders {
  const PaginatedOrders({
    required this.items,
    required this.totalCount,
    required this.hasMore,
    required this.page,
  });

  final List<OrderModel> items;
  final int totalCount;
  final bool hasMore;
  final int page;
}

class OrderDetailData {
  const OrderDetailData({
    required this.order,
    required this.payments,
  });

  final OrderModel order;
  final List<PaymentModel> payments;
}

class DraftOrderItem {
  const DraftOrderItem({required this.productId, required this.qty});

  final String productId;
  final int qty;
}

/// REST endpoints (Node.js / Express):
/// - GET    /api/orders
/// - GET    /api/orders/:id
/// - POST   /api/orders
/// - PATCH  /api/orders/:id/status
/// - POST   /api/orders/:id/cancel   (Owner)
abstract class OrderRepository {
  Future<PaginatedOrders> getOrders({
    String search = '',
    String status = 'All',
    String dateRange = 'All Time',
    int page = 1,
    int limit = 8,
  });

  Future<OrderDetailData> getOrderDetail(String orderId);

  Future<OrderModel> createOrder({
    required String customerId,
    required List<DraftOrderItem> items,
    String notes = '',
  });

  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus nextStatus,
  });

  Future<OrderModel> cancelOrder({
    required String orderId,
    required String reason,
  });
}

class ApiOrderRepository implements OrderRepository {
  ApiOrderRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  void _notifyChanged({bool includeProducts = false}) =>
      DataSyncBus.instance.notify({
        SyncEvent.orders,
        if (includeProducts) SyncEvent.products,
        SyncEvent.customers,
        SyncEvent.dashboard,
        SyncEvent.reports,
        SyncEvent.auditLogs,
      });

  @override
  Future<PaginatedOrders> getOrders({
    String search = '',
    String status = 'All',
    String dateRange = 'All Time',
    int page = 1,
    int limit = 8,
  }) async {
    final res = await _client.get(
      ApiConfig.ordersPath,
      query: {
        'search': search,
        'status': status,
        'dateRange': dateRange,
        'page': '$page',
        'limit': '$limit',
      },
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? const {};
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];
    return PaginatedOrders(
      items: rawItems
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCount: (data['total_count'] as num?)?.toInt() ?? 0,
      hasMore: data['has_more'] as bool? ?? false,
      page: (data['page'] as num?)?.toInt() ?? page,
    );
  }

  @override
  Future<OrderDetailData> getOrderDetail(String orderId) async {
    final res = await _client.get('${ApiConfig.ordersPath}/$orderId');
    final data = (res['data'] as Map<String, dynamic>?) ?? const {};
    final order = OrderModel.fromJson(
      (data['order'] as Map<String, dynamic>?) ?? const {},
    );
    final rawPayments = (data['payments'] as List<dynamic>?) ?? const [];
    final payments = rawPayments
        .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return OrderDetailData(order: order, payments: payments);
  }

  @override
  Future<OrderModel> createOrder({
    required String customerId,
    required List<DraftOrderItem> items,
    String notes = '',
  }) async {
    final res = await _client.post(
      ApiConfig.ordersPath,
      body: {
        'customer_id': customerId,
        'items': items
            .map((e) => {'product_id': e.productId, 'qty': e.qty})
            .toList(),
        'notes': notes.trim(),
      },
    );
    _notifyChanged(includeProducts: true);
    return OrderModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus nextStatus,
  }) async {
    final res = await _client.patch(
      '${ApiConfig.ordersPath}/$orderId/status',
      body: {'status': nextStatus.value},
    );
    _notifyChanged();
    return OrderModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<OrderModel> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    final res = await _client.post(
      '${ApiConfig.ordersPath}/$orderId/cancel',
      body: {'reason': reason.trim()},
    );
    _notifyChanged(includeProducts: true);
    return OrderModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }
}
