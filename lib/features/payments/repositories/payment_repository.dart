import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/payment_model.dart';

/// REST endpoints (Node.js / Express):
/// - GET    /api/payments
/// - POST   /api/orders/:orderId/payments
/// - DELETE /api/payments/:id (Owner)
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

  Future<void> deletePayment(String paymentId);
}

class ApiPaymentRepository implements PaymentRepository {
  ApiPaymentRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  void _notifyChanged() => DataSyncBus.instance.notify({
        SyncEvent.payments,
        SyncEvent.orders,
        SyncEvent.customers,
        SyncEvent.dashboard,
        SyncEvent.reports,
        SyncEvent.auditLogs,
      });

  @override
  Future<List<PaymentModel>> getPayments({
    String search = '',
    String method = 'All',
  }) async {
    final res = await _client.get(
      ApiConfig.paymentsPath,
      query: {'search': search, 'method': method},
    );
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
        .toList();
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
    final res = await _client.post(
      '${ApiConfig.ordersPath}/$orderId/payments',
      body: {
        'amount': amount,
        'method': method.value,
        'reference_no': referenceNo.trim(),
        'receipt_label': receiptLabel,
        'note': note.trim(),
      },
    );
    _notifyChanged();
    return PaymentModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<void> deletePayment(String paymentId) async {
    await _client.delete('${ApiConfig.paymentsPath}/$paymentId');
    _notifyChanged();
  }
}
