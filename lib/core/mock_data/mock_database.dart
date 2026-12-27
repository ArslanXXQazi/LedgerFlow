import 'dart:math';

import '../../features/audit_logs/models/audit_log_model.dart';
import '../../features/auth/models/user_model.dart';
import '../../features/customers/models/customer_model.dart';
import '../../features/orders/models/order_model.dart';
import '../../features/payments/models/payment_model.dart';
import '../../features/products/models/product_model.dart';
import '../../features/products/models/stock_movement_model.dart';
import '../errors/app_exception.dart';
import '../utils/data_sync_bus.dart';
import 'mock_seed_data.dart';

/// Singleton in-memory database shared across all mock repositories so every
/// screen stays live and synchronized without a backend.
class MockDatabase {
  MockDatabase._() {
    _loadSeed();
  }

  static final MockDatabase instance = MockDatabase._();

  final Random _random = Random();

  bool simulateNetworkError = false;
  UserModel? currentUser;

  final List<UserModel> _users = [];
  final List<ProductModel> _products = [];
  final List<CustomerModel> _customers = [];
  final List<OrderModel> _orders = [];
  final List<PaymentModel> _payments = [];
  final List<StockMovementModel> _stockMovements = [];
  final List<AuditLogModel> _auditLogs = [];

  int _idCounter = 1000;
  int _orderSequence = 11;

  void _loadSeed() {
    final seed = MockSeedData.build();
    _users
      ..clear()
      ..addAll(seed.users);
    _products
      ..clear()
      ..addAll(seed.products);
    _customers
      ..clear()
      ..addAll(seed.customers);
    _orders
      ..clear()
      ..addAll(seed.orders);
    _payments
      ..clear()
      ..addAll(seed.payments);
    _stockMovements
      ..clear()
      ..addAll(seed.stockMovements);
    _auditLogs
      ..clear()
      ..addAll(seed.auditLogs);
    _idCounter = 1000;
    _orderSequence = 11;
    _recomputeOrdersPaidAmount();
  }

  void _recomputeOrdersPaidAmount() {
    for (var i = 0; i < _orders.length; i++) {
      final order = _orders[i];
      final paid = _payments
          .where((p) => p.orderId == order.id)
          .fold<double>(0, (sum, p) => sum + p.amount);
      _orders[i] = order.copyWith(paidAmount: paid);
    }
  }

  /// Resets all in-memory data back to initial seed state.
  void resetDemoData() {
    final prevUserEmail = currentUser?.email;
    simulateNetworkError = false;
    _loadSeed();
    if (prevUserEmail != null) {
      final match = _users.where((u) => u.email == prevUserEmail);
      currentUser = match.isNotEmpty ? match.first.sanitized() : null;
    }
    DataSyncBus.instance.notify({SyncEvent.all});
  }

  /// Simulates realistic REST API latency (400-900ms, or custom ms).
  Future<void> simulateRequest({int? minMs, int? maxMs}) async {
    final low = minMs ?? 400;
    final high = maxMs ?? 800;
    final delayMs = low + _random.nextInt(max(1, high - low + 1));
    await Future<void>.delayed(Duration(milliseconds: delayMs));
    if (simulateNetworkError) {
      throw AppException.network();
    }
  }

  String nextId(String prefix) => '${prefix}_${_idCounter++}';

  String nextOrderNo() {
    final numStr = (_orderSequence++).toString().padLeft(4, '0');
    return 'KF-2026-$numStr';
  }

  UserModel requireAuthenticatedUser() {
    final user = currentUser;
    if (user == null) {
      throw AppException.unauthorized('Session expired. Please sign in again.');
    }
    return user;
  }

  UserModel requireOwner() {
    final user = requireAuthenticatedUser();
    if (!user.isOwner) {
      throw AppException.forbidden();
    }
    return user;
  }

  // Raw accessors intended for MockRepositories only (return copies on reads).
  List<UserModel> get rawUsers => _users;
  List<ProductModel> get rawProducts => _products;
  List<CustomerModel> get rawCustomers => _customers;
  List<OrderModel> get rawOrders => _orders;
  List<PaymentModel> get rawPayments => _payments;
  List<StockMovementModel> get rawStockMovements => _stockMovements;
  List<AuditLogModel> get rawAuditLogs => _auditLogs;

  /// Dynamically computes a customer's totals from non-cancelled orders and payments.
  CustomerModel enrichCustomer(CustomerModel base) {
    final customerOrders = _orders.where((o) => o.customerId == base.id);
    final totalOrders = customerOrders.length;
    final totalBilled = customerOrders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold<double>(0, (sum, o) => sum + o.totalAmount);
    final totalPaid = _payments
        .where((p) => p.customerId == base.id)
        .fold<double>(0, (sum, p) => sum + p.amount);
    return base.copyWith(
      totalOrders: totalOrders,
      totalBilled: totalBilled,
      totalPaid: totalPaid,
    );
  }

  void addStockMovement({
    required String productId,
    required String productName,
    required StockMovementType type,
    required int qtyDelta,
    required int previousQty,
    required int newQty,
    required UserModel user,
    String? orderId,
    String? orderNo,
    String note = '',
  }) {
    _stockMovements.insert(
      0,
      StockMovementModel(
        id: nextId('sm'),
        productId: productId,
        productName: productName,
        type: type,
        qtyDelta: qtyDelta,
        previousQty: previousQty,
        newQty: newQty,
        userId: user.id,
        userName: user.fullName,
        orderId: orderId,
        orderNo: orderNo,
        note: note,
        createdAt: DateTime.now(),
      ),
    );
  }

  void addAuditLog({
    required String action,
    required String entityType,
    required String entityId,
    required String summary,
    required UserModel user,
  }) {
    _auditLogs.insert(
      0,
      AuditLogModel(
        id: nextId('al'),
        action: action,
        entityType: entityType,
        entityId: entityId,
        summary: summary,
        userId: user.id,
        userName: user.fullName,
        userRole: user.role.value,
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Syncs an order's paidAmount from recorded payments.
  void syncOrderPaidAmount(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    final paid = _payments
        .where((p) => p.orderId == orderId)
        .fold<double>(0, (sum, p) => sum + p.amount);
    _orders[index] = _orders[index].copyWith(
      paidAmount: paid,
      updatedAt: DateTime.now(),
    );
  }
}
