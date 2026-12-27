import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/models/order_model.dart';
import '../models/report_summary_model.dart';

/// Future REST endpoint (Owner only):
/// - GET /api/reports/summary?range=all|today|week|month
abstract class ReportRepository {
  Future<ReportSummaryModel> getSummary({String range = 'This Month'});
}

class MockReportRepository implements ReportRepository {
  MockReportRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<ReportSummaryModel> getSummary({String range = 'This Month'}) async {
    // GET /api/reports/summary (Owner only)
    await _db.simulateRequest(minMs: 400, maxMs: 700);
    _db.requireOwner();
    final now = DateTime.now();

    bool inRange(DateTime dt) {
      return switch (range) {
        'Today' => Formatters.isSameDay(dt, now),
        'Last 7 Days' => !dt.isBefore(now.subtract(const Duration(days: 7))),
        'This Month' => Formatters.isSameMonth(dt, now),
        _ => true,
      };
    }

    final rangedOrders = _db.rawOrders.where((o) => inRange(o.createdAt)).toList();
    final nonCancelled =
        rangedOrders.where((o) => o.status != OrderStatus.cancelled).toList();
    final cancelledOrders =
        rangedOrders.where((o) => o.status == OrderStatus.cancelled).length;

    final totalSales =
        nonCancelled.fold<double>(0, (sum, o) => sum + o.totalAmount);

    final rangedPayments =
        _db.rawPayments.where((p) => inRange(p.createdAt)).toList();
    final totalCollected =
        rangedPayments.fold<double>(0, (sum, p) => sum + p.amount);

    final totalPendingDues = _db.rawCustomers
        .map(_db.enrichCustomer)
        .fold<double>(0, (sum, c) => sum + (c.currentDue > 0 ? c.currentDue : 0));

    final lowStockItems =
        _db.rawProducts.where((p) => p.isActive && p.needsAlert).length;

    // Top products
    final prodAmounts = <String, ({double amount, int qty})>{};
    final catAmounts = <String, ({double amount, int qty})>{};
    for (final order in nonCancelled) {
      for (final item in order.items) {
        final prev = prodAmounts[item.productNameSnapshot] ??
            (amount: 0.0, qty: 0);
        prodAmounts[item.productNameSnapshot] = (
          amount: prev.amount + item.lineTotal,
          qty: prev.qty + item.qty,
        );

        final match =
            _db.rawProducts.where((p) => p.id == item.productId);
        final cat = match.isNotEmpty ? match.first.category : 'Other';
        final prevCat = catAmounts[cat] ?? (amount: 0.0, qty: 0);
        catAmounts[cat] = (
          amount: prevCat.amount + item.lineTotal,
          qty: prevCat.qty + item.qty,
        );
      }
    }

    final topProducts = prodAmounts.entries
        .map(
          (e) => NamedMetric(
            label: e.key,
            amount: e.value.amount,
            count: e.value.qty,
          ),
        )
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final salesByCategory = catAmounts.entries
        .map(
          (e) => NamedMetric(
            label: e.key,
            amount: e.value.amount,
            count: e.value.qty,
          ),
        )
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    // Payments by method
    final methodMap = <String, ({double amount, int count})>{};
    for (final payment in rangedPayments) {
      final prev = methodMap[payment.method.label] ?? (amount: 0.0, count: 0);
      methodMap[payment.method.label] = (
        amount: prev.amount + payment.amount,
        count: prev.count + 1,
      );
    }
    final paymentsByMethod = methodMap.entries
        .map(
          (e) => NamedMetric(
            label: e.key,
            amount: e.value.amount,
            count: e.value.count,
          ),
        )
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return ReportSummaryModel(
      totalSales: totalSales,
      totalCollected: totalCollected,
      totalPendingDues: totalPendingDues,
      totalOrders: nonCancelled.length,
      cancelledOrders: cancelledOrders,
      lowStockItems: lowStockItems,
      topProducts: topProducts.take(5).toList(),
      salesByCategory: salesByCategory,
      paymentsByMethod: paymentsByMethod,
    );
  }
}
