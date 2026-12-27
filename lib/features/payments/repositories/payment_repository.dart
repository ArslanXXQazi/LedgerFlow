import '../../../core/errors/app_exception.dart';
import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/models/order_model.dart';
import '../models/payment_model.dart';

/// Future REST endpoints (Node.js / Express):
/// - GET  /api/payments?search=&method=
/// - POST /api/orders/:orderId/payments  (enforces overpayment guard)
abstract class PaymentRepository {
  Future<List<PaymentModel>> getPayments({
    String search = '',
    String method = 'All',
  });

  Future<PaymentModel> addPayment({
    required String orderId,
    required double amount,
    required PaymentMethod method,
    String referenceNo = '',
    String? receiptLabel,
    String note = '',
  });
}

class MockPaymentRepository implements PaymentRepository {
  MockPaymentRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<List<PaymentModel>> getPayments({
    String search = '',
    String method = 'All',
  }) async {
    // GET /api/payments
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    _db.requireAuthenticatedUser();
    final query = search.trim().toLowerCase();

    return _db.rawPayments.where((p) {
      if (method != 'All' && p.method.value != method.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchOrder = p.orderNo.toLowerCase().contains(query);
        final matchCust = p.customerName.toLowerCase().contains(query);
        final matchRef = p.referenceNo.toLowerCase().contains(query);
        if (!matchOrder && !matchCust && !matchRef) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<PaymentModel> addPayment({
    required String orderId,
    required double amount,
    required PaymentMethod method,
    String referenceNo = '',
    String? receiptLabel,
    String note = '',
  }) async {
    // POST /api/orders/:orderId/payments
    await _db.simulateRequest(minMs: 550, maxMs: 850);
    final user = _db.requireAuthenticatedUser();

    if (amount <= 0) {
      throw AppException.badRequest('Payment amount must be greater than 0.');
    }

    final idx = _db.rawOrders.indexWhere((o) => o.id == orderId);
    if (idx == -1) throw AppException.notFound('Order not found.');

    final order = _db.rawOrders[idx];
    if (order.status == OrderStatus.cancelled) {
      throw AppException.badRequest(
        'Payments cannot be added to a cancelled order.',
      );
    }

    final remainingDue = order.dueAmount;
    if (remainingDue <= 0) {
      throw AppException.badRequest('This order is already fully paid.');
    }

    // Strict overpayment guard
    if (amount > remainingDue) {
      throw AppException.badRequest(
        'Overpayment blocked: amount exceeds remaining due (${Formatters.currency(remainingDue)}).',
      );
    }

    final payment = PaymentModel(
      id: _db.nextId('pay'),
      orderId: order.id,
      orderNo: order.orderNo,
      customerId: order.customerId,
      customerName: order.customerName,
      amount: amount,
      method: method,
      referenceNo: referenceNo.trim(),
      receiptLabel: receiptLabel,
      receivedByUserId: user.id,
      receivedByName: user.fullName,
      note: note.trim(),
      createdAt: DateTime.now(),
    );

    _db.rawPayments.insert(0, payment);
    _db.syncOrderPaidAmount(order.id);
    _db.addAuditLog(
      action: 'payment_recorded',
      entityType: 'payment',
      entityId: payment.id,
      summary:
          'Recorded ${Formatters.currency(amount)} (${method.label}) for ${order.orderNo}.',
      user: user,
    );

    DataSyncBus.instance.notify({
      SyncEvent.payments,
      SyncEvent.orders,
      SyncEvent.customers,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return payment;
  }
}
