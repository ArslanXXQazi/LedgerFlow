import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/data_sync_bus.dart';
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

/// REST endpoints (Node.js / Express):
/// - GET    /api/customers
/// - GET    /api/customers/:id
/// - GET    /api/customers/:id/ledger
/// - POST   /api/customers
/// - PUT    /api/customers/:id
/// - DELETE /api/customers/:id (Owner)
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
  Future<void> deleteCustomer(String id);
}

class ApiCustomerRepository implements CustomerRepository {
  ApiCustomerRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  void _notifyChanged() => DataSyncBus.instance.notify({
        SyncEvent.customers,
        SyncEvent.dashboard,
        SyncEvent.reports,
        SyncEvent.auditLogs,
      });

  @override
  Future<List<CustomerModel>> getCustomers({
    String search = '',
    String filter = 'All',
  }) async {
    final res = await _client.get(
      ApiConfig.customersPath,
      query: {'search': search, 'filter': filter},
    );
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CustomerLedgerData> getCustomerLedger(String customerId) async {
    final res = await _client.get(
      '${ApiConfig.customersPath}/$customerId/ledger',
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? const {};
    final customer = CustomerModel.fromJson(
      (data['customer'] as Map<String, dynamic>?) ?? const {},
    );
    final rawEntries = (data['entries'] as List<dynamic>?) ?? const [];
    final entries = rawEntries
        .map((e) => CustomerLedgerEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return CustomerLedgerData(customer: customer, entries: entries);
  }

  @override
  Future<CustomerModel> createCustomer({
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  }) async {
    final res = await _client.post(
      ApiConfig.customersPath,
      body: {
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'opening_balance': openingBalance,
      },
    );
    _notifyChanged();
    return CustomerModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<CustomerModel> updateCustomer({
    required String id,
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  }) async {
    final res = await _client.put(
      '${ApiConfig.customersPath}/$id',
      body: {
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'opening_balance': openingBalance,
      },
    );
    _notifyChanged();
    return CustomerModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<void> deleteCustomer(String id) async {
    await _client.delete('${ApiConfig.customersPath}/$id');
    _notifyChanged();
  }
}
