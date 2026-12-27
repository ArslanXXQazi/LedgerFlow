import '../../../core/errors/app_exception.dart';
import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../orders/models/order_model.dart';
import '../models/customer_ledger_entry.dart';
import '../models/customer_model.dart';

class CustomerLedgerData {
  const CustomerLedgerData({
    required this.customer,
    required this.entries,
  });

  final CustomerModel customer;
  final List<CustomerLedgerEntry> entries;
}

/// Future REST endpoints (Node.js / Express):
/// - GET    /api/customers?search=&filter=all|has_dues|settled
/// - GET    /api/customers/:id/ledger
/// - POST   /api/customers
/// - PUT    /api/customers/:id
abstract class CustomerRepository {
  Future<List<CustomerModel>> getCustomers({
    String search = '',
    String filter = 'All',
  });
  Future<CustomerLedgerData> getCustomerLedger(String customerId);
  Future<CustomerModel> createCustomer({
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  });
  Future<CustomerModel> updateCustomer({
    required String id,
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  });
}

class MockCustomerRepository implements CustomerRepository {
  MockCustomerRepository({MockDatabase? db})
      : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  String _normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9]'), '');

  @override
  Future<List<CustomerModel>> getCustomers({
    String search = '',
    String filter = 'All',
  }) async {
    // GET /api/customers
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    _db.requireAuthenticatedUser();
    final query = search.trim().toLowerCase();

    var list = _db.rawCustomers.map(_db.enrichCustomer).where((c) {
      if (filter == 'Has Dues' && !c.hasDue) return false;
      if (filter == 'Settled' && c.hasDue) return false;
      if (query.isNotEmpty) {
        final matchName = c.name.toLowerCase().contains(query);
        final matchPhone = c.phone.toLowerCase().contains(query);
        if (!matchName && !matchPhone) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.currentDue.compareTo(a.currentDue));

    return list;
  }

  @override
  Future<CustomerLedgerData> getCustomerLedger(String customerId) async {
    // GET /api/customers/:id/ledger
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    _db.requireAuthenticatedUser();
    final idx = _db.rawCustomers.indexWhere((c) => c.id == customerId);
    if (idx == -1) throw AppException.notFound('Customer not found.');

    final customer = _db.enrichCustomer(_db.rawCustomers[idx]);

    final rawEvents = <_RawLedgerEvent>[];
    if (customer.openingBalance > 0) {
      rawEvents.add(
        _RawLedgerEvent(
          id: 'open_${customer.id}',
          type: LedgerEntryType.opening,
          title: 'Opening Balance',
          subtitle: 'Brought forward balance',
          amount: customer.openingBalance,
          timestamp: customer.createdAt,
        ),
      );
    }

    for (final order in _db.rawOrders.where(
      (o) =>
          o.customerId == customer.id && o.status != OrderStatus.cancelled,
    )) {
      rawEvents.add(
        _RawLedgerEvent(
          id: 'ord_${order.id}',
          type: LedgerEntryType.orderDebit,
          title: 'Order ${order.orderNo}',
          subtitle:
              '${order.totalItemCount} item(s) • ${order.status.value.toUpperCase()}',
          amount: order.totalAmount,
          timestamp: order.createdAt,
          orderId: order.id,
        ),
      );
    }

    for (final payment
        in _db.rawPayments.where((p) => p.customerId == customer.id)) {
      rawEvents.add(
        _RawLedgerEvent(
          id: 'pay_${payment.id}',
          type: LedgerEntryType.paymentCredit,
          title: 'Payment • ${payment.method.label}',
          subtitle: payment.referenceNo.isNotEmpty
              ? '${payment.orderNo} • Ref: ${payment.referenceNo}'
              : payment.orderNo,
          amount: payment.amount,
          timestamp: payment.createdAt,
          orderId: payment.orderId,
          paymentMethod: payment.method.value,
        ),
      );
    }

    rawEvents.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    double running = 0;
    final entries = <CustomerLedgerEntry>[];
    for (final ev in rawEvents) {
      if (ev.type == LedgerEntryType.paymentCredit) {
        running -= ev.amount;
      } else {
        running += ev.amount;
      }
      entries.add(
        CustomerLedgerEntry(
          id: ev.id,
          type: ev.type,
          title: ev.title,
          subtitle: ev.subtitle,
          amount: ev.amount,
          runningBalance: running,
          timestamp: ev.timestamp,
          orderId: ev.orderId,
          paymentMethod: ev.paymentMethod,
        ),
      );
    }

    // Show newest first in UI statement
    return CustomerLedgerData(
      customer: customer,
      entries: entries.reversed.toList(),
    );
  }

  @override
  Future<CustomerModel> createCustomer({
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  }) async {
    // POST /api/customers
    await _db.simulateRequest(minMs: 500, maxMs: 800);
    final user = _db.requireAuthenticatedUser();
    final norm = _normalizePhone(phone);

    final duplicate = _db.rawCustomers.any(
      (c) => _normalizePhone(c.phone) == norm,
    );
    if (duplicate) {
      throw AppException.conflict(
        'A customer with phone "${phone.trim()}" already exists (409).',
      );
    }
    if (openingBalance < 0) {
      throw AppException.badRequest('Opening balance cannot be negative.');
    }

    final customer = CustomerModel(
      id: _db.nextId('c'),
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
      openingBalance: openingBalance,
      createdAt: DateTime.now(),
    );
    _db.rawCustomers.insert(0, customer);

    _db.addAuditLog(
      action: 'customer_created',
      entityType: 'customer',
      entityId: customer.id,
      summary: 'Added customer ${customer.name} (${customer.phone}).',
      user: user,
    );
    DataSyncBus.instance.notify({
      SyncEvent.customers,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return _db.enrichCustomer(customer);
  }

  @override
  Future<CustomerModel> updateCustomer({
    required String id,
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  }) async {
    // PUT /api/customers/:id
    await _db.simulateRequest(minMs: 500, maxMs: 800);
    final user = _db.requireAuthenticatedUser();

    final idx = _db.rawCustomers.indexWhere((c) => c.id == id);
    if (idx == -1) throw AppException.notFound('Customer not found.');

    final norm = _normalizePhone(phone);
    final duplicate = _db.rawCustomers.any(
      (c) => c.id != id && _normalizePhone(c.phone) == norm,
    );
    if (duplicate) {
      throw AppException.conflict(
        'Another customer already uses phone "${phone.trim()}" (409).',
      );
    }
    if (openingBalance < 0) {
      throw AppException.badRequest('Opening balance cannot be negative.');
    }

    final updated = _db.rawCustomers[idx].copyWith(
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
      openingBalance: openingBalance,
    );
    _db.rawCustomers[idx] = updated;

    _db.addAuditLog(
      action: 'customer_updated',
      entityType: 'customer',
      entityId: updated.id,
      summary: 'Updated customer ${updated.name}.',
      user: user,
    );
    DataSyncBus.instance.notify({
      SyncEvent.customers,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return _db.enrichCustomer(updated);
  }
}

class _RawLedgerEvent {
  _RawLedgerEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.timestamp,
    this.orderId,
    this.paymentMethod,
  });

  final String id;
  final LedgerEntryType type;
  final String title;
  final String subtitle;
  final double amount;
  final DateTime timestamp;
  final String? orderId;
  final String? paymentMethod;
}
