import '../../../core/errors/app_exception.dart';
import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../../core/utils/formatters.dart';
import '../../payments/models/payment_model.dart';
import '../../products/models/stock_movement_model.dart';
import '../models/order_item_model.dart';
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

/// Future REST endpoints (Node.js / Express):
/// - GET    /api/orders?search=&status=&dateRange=&page=1&limit=8
/// - GET    /api/orders/:id
/// - POST   /api/orders              (atomic stock check & deduction + snapshots)
/// - PATCH  /api/orders/:id/status   (state machine enforcement)
/// - POST   /api/orders/:id/cancel   (Owner only; restores stock + logs reason)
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

class MockOrderRepository implements OrderRepository {
  MockOrderRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<PaginatedOrders> getOrders({
    String search = '',
    String status = 'All',
    String dateRange = 'All Time',
    int page = 1,
    int limit = 8,
  }) async {
    // GET /api/orders
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    _db.requireAuthenticatedUser();
    final now = DateTime.now();
    final query = search.trim().toLowerCase();

    var list = _db.rawOrders.where((o) {
      if (status != 'All' && o.status.value != status.toLowerCase()) {
        return false;
      }
      if (dateRange == 'Today' && !Formatters.isSameDay(o.createdAt, now)) {
        return false;
      }
      if (dateRange == 'Last 7 Days' &&
          o.createdAt.isBefore(now.subtract(const Duration(days: 7)))) {
        return false;
      }
      if (dateRange == 'This Month' &&
          !Formatters.isSameMonth(o.createdAt, now)) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchNo = o.orderNo.toLowerCase().contains(query);
        final matchCustomer = o.customerName.toLowerCase().contains(query);
        if (!matchNo && !matchCustomer) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final total = list.length;
    final end = (page * limit).clamp(0, total);
    final items = list.take(end).map((o) => o.copyWith()).toList();
    return PaginatedOrders(
      items: items,
      totalCount: total,
      hasMore: end < total,
      page: page,
    );
  }

  @override
  Future<OrderDetailData> getOrderDetail(String orderId) async {
    // GET /api/orders/:id
    await _db.simulateRequest(minMs: 300, maxMs: 550);
    _db.requireAuthenticatedUser();
    final idx = _db.rawOrders.indexWhere((o) => o.id == orderId);
    if (idx == -1) throw AppException.notFound('Order not found.');

    final order = _db.rawOrders[idx].copyWith();
    final payments = _db.rawPayments
        .where((p) => p.orderId == order.id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return OrderDetailData(order: order, payments: payments);
  }

  @override
  Future<OrderModel> createOrder({
    required String customerId,
    required List<DraftOrderItem> items,
    String notes = '',
  }) async {
    // POST /api/orders (atomic validation before any mutation)
    await _db.simulateRequest(minMs: 600, maxMs: 900);
    final user = _db.requireAuthenticatedUser();

    if (items.isEmpty) {
      throw AppException.badRequest('Please add at least one product to cart.');
    }

    final custIdx = _db.rawCustomers.indexWhere((c) => c.id == customerId);
    if (custIdx == -1) {
      throw AppException.notFound('Selected customer does not exist.');
    }
    final customer = _db.rawCustomers[custIdx];

    // Phase 1: Validate every item atomically without mutating state.
    final validatedPairs = <({int prodIdx, int qty})>[];
    for (final draft in items) {
      if (draft.qty <= 0) {
        throw AppException.badRequest('Item quantity must be greater than 0.');
      }
      final prodIdx =
          _db.rawProducts.indexWhere((p) => p.id == draft.productId);
      if (prodIdx == -1) {
        throw AppException.notFound('One of the selected products was not found.');
      }
      final product = _db.rawProducts[prodIdx];
      if (!product.isActive) {
        throw AppException.badRequest('${product.name} is inactive.');
      }
      if (product.stockQty < draft.qty) {
        throw AppException.badRequest(
          'Insufficient stock for ${product.name}. Available: ${product.stockQty}.',
        );
      }
      validatedPairs.add((prodIdx: prodIdx, qty: draft.qty));
    }

    // Phase 2: All validated — build snapshots, deduct stock & record logs.
    final orderId = _db.nextId('o');
    final orderNo = _db.nextOrderNo();
    final now = DateTime.now();
    final orderItems = <OrderItemModel>[];

    for (final pair in validatedPairs) {
      final product = _db.rawProducts[pair.prodIdx];
      final previousQty = product.stockQty;
      final newQty = previousQty - pair.qty;
      _db.rawProducts[pair.prodIdx] = product.copyWith(
        stockQty: newQty,
        updatedAt: now,
      );
      orderItems.add(
        OrderItemModel(
          productId: product.id,
          productNameSnapshot: product.name,
          unitPriceSnapshot: product.price,
          qty: pair.qty,
        ),
      );
      _db.addStockMovement(
        productId: product.id,
        productName: product.name,
        type: StockMovementType.orderCreated,
        qtyDelta: -pair.qty,
        previousQty: previousQty,
        newQty: newQty,
        user: user,
        orderId: orderId,
        orderNo: orderNo,
        note: 'Deducted for order $orderNo.',
      );
    }

    final newOrder = OrderModel(
      id: orderId,
      orderNo: orderNo,
      customerId: customer.id,
      customerName: customer.name,
      createdByUserId: user.id,
      createdByName: user.fullName,
      status: OrderStatus.pending,
      items: orderItems,
      paidAmount: 0,
      notes: notes.trim(),
      createdAt: now,
      updatedAt: now,
    );

    _db.rawOrders.insert(0, newOrder);
    _db.addAuditLog(
      action: 'order_created',
      entityType: 'order',
      entityId: newOrder.id,
      summary:
          'Created order $orderNo for ${customer.name} (${Formatters.currency(newOrder.totalAmount)}).',
      user: user,
    );

    DataSyncBus.instance.notify({
      SyncEvent.orders,
      SyncEvent.products,
      SyncEvent.customers,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return newOrder.copyWith();
  }

  @override
  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus nextStatus,
  }) async {
    // PATCH /api/orders/:id/status
    await _db.simulateRequest(minMs: 450, maxMs: 750);
    final user = _db.requireAuthenticatedUser();
    final idx = _db.rawOrders.indexWhere((o) => o.id == orderId);
    if (idx == -1) throw AppException.notFound('Order not found.');

    final existing = _db.rawOrders[idx];
    if (existing.status.isFinal) {
      throw AppException.badRequest(
        'Cannot modify a ${existing.status.value} order.',
      );
    }

    final validTransition = (existing.status == OrderStatus.pending &&
            nextStatus == OrderStatus.confirmed) ||
        (existing.status == OrderStatus.confirmed &&
            nextStatus == OrderStatus.delivered);

    if (!validTransition) {
      throw AppException.badRequest(
        'Invalid status transition from ${existing.status.value} to ${nextStatus.value}.',
      );
    }

    final updated = existing.copyWith(
      status: nextStatus,
      updatedAt: DateTime.now(),
    );
    _db.rawOrders[idx] = updated;

    _db.addAuditLog(
      action: 'order_status_changed',
      entityType: 'order',
      entityId: updated.id,
      summary:
          'Updated ${updated.orderNo} status: ${existing.status.value} → ${nextStatus.value}.',
      user: user,
    );

    DataSyncBus.instance.notify({
      SyncEvent.orders,
      SyncEvent.customers,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return updated.copyWith();
  }

  @override
  Future<OrderModel> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    // POST /api/orders/:id/cancel (Owner only)
    await _db.simulateRequest(minMs: 500, maxMs: 850);
    final owner = _db.requireOwner();

    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      throw AppException.badRequest('Cancellation reason is required.');
    }

    final idx = _db.rawOrders.indexWhere((o) => o.id == orderId);
    if (idx == -1) throw AppException.notFound('Order not found.');

    final existing = _db.rawOrders[idx];
    if (existing.status == OrderStatus.cancelled) {
      throw AppException.badRequest('Order is already cancelled.');
    }
    if (existing.status == OrderStatus.delivered) {
      throw AppException.badRequest('Delivered orders cannot be cancelled.');
    }

    final now = DateTime.now();
    // Restore ordered stock quantities automatically.
    for (final item in existing.items) {
      final prodIdx =
          _db.rawProducts.indexWhere((p) => p.id == item.productId);
      if (prodIdx != -1) {
        final product = _db.rawProducts[prodIdx];
        final prevQty = product.stockQty;
        final newQty = prevQty + item.qty;
        _db.rawProducts[prodIdx] = product.copyWith(
          stockQty: newQty,
          updatedAt: now,
        );
        _db.addStockMovement(
          productId: product.id,
          productName: product.name,
          type: StockMovementType.orderCancelled,
          qtyDelta: item.qty,
          previousQty: prevQty,
          newQty: newQty,
          user: owner,
          orderId: existing.id,
          orderNo: existing.orderNo,
          note: 'Restored after cancelling ${existing.orderNo}.',
        );
      }
    }

    final updated = existing.copyWith(
      status: OrderStatus.cancelled,
      cancelReason: trimmedReason,
      updatedAt: now,
    );
    _db.rawOrders[idx] = updated;

    final refundNote = existing.paidAmount > 0
        ? ' (${Formatters.currency(existing.paidAmount)} refund review flagged)'
        : '';
    _db.addAuditLog(
      action: 'order_cancelled',
      entityType: 'order',
      entityId: updated.id,
      summary:
          'Cancelled ${updated.orderNo}$refundNote. Reason: $trimmedReason',
      user: owner,
    );

    DataSyncBus.instance.notify({
      SyncEvent.orders,
      SyncEvent.products,
      SyncEvent.customers,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return updated.copyWith();
  }
}
