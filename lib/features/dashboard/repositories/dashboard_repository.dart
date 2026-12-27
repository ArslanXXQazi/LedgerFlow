import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/models/order_model.dart';
import '../models/dashboard_summary_model.dart';

/// Future REST endpoint:
/// - GET /api/dashboard/summary -> role-scoped KPI summary, alerts & recent orders
abstract class DashboardRepository {
  Future<DashboardSummaryModel> getSummary();
}

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({MockDatabase? db})
      : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<DashboardSummaryModel> getSummary() async {
    // GET /api/dashboard/summary
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    final user = _db.requireAuthenticatedUser();
    final now = DateTime.now();

    final orders = List<OrderModel>.from(_db.rawOrders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final nonCancelled =
        orders.where((o) => o.status != OrderStatus.cancelled).toList();

    final todaySales = nonCancelled
        .where((o) => Formatters.isSameDay(o.createdAt, now))
        .fold<double>(0, (sum, o) => sum + o.totalAmount);

    final monthSales = nonCancelled
        .where((o) => Formatters.isSameMonth(o.createdAt, now))
        .fold<double>(0, (sum, o) => sum + o.totalAmount);

    final totalPendingDues = _db.rawCustomers
        .map(_db.enrichCustomer)
        .fold<double>(0, (sum, c) => sum + (c.currentDue > 0 ? c.currentDue : 0));

    final pendingOrdersCount =
        orders.where((o) => o.status == OrderStatus.pending).length;

    final myOrdersTodayCount = orders
        .where(
          (o) =>
              o.createdByUserId == user.id &&
              Formatters.isSameDay(o.createdAt, now),
        )
        .length;

    final pendingDeliveryOrders =
        orders.where((o) => o.status == OrderStatus.confirmed).toList();

    final activeOrdersCount = orders
        .where(
          (o) =>
              o.status == OrderStatus.pending ||
              o.status == OrderStatus.confirmed,
        )
        .length;

    final lowStockProducts = _db.rawProducts
        .where((p) => p.isActive && p.needsAlert)
        .toList()
      ..sort((a, b) => a.stockQty.compareTo(b.stockQty));

    return DashboardSummaryModel(
      todaySales: user.isOwner ? todaySales : 0,
      monthSales: user.isOwner ? monthSales : 0,
      totalPendingDues: user.isOwner ? totalPendingDues : 0,
      pendingOrdersCount: pendingOrdersCount,
      myOrdersTodayCount: myOrdersTodayCount,
      pendingDeliveriesCount: pendingDeliveryOrders.length,
      activeOrdersCount: activeOrdersCount,
      lowStockCount: lowStockProducts.length,
      lowStockProducts: lowStockProducts,
      pendingDeliveryOrders: pendingDeliveryOrders.take(5).toList(),
      recentOrders: orders.take(5).toList(),
    );
  }
}
