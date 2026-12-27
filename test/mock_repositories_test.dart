import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerflow/core/errors/app_exception.dart';
import 'package:ledgerflow/core/mock_data/mock_database.dart';
import 'package:ledgerflow/features/audit_logs/repositories/audit_log_repository.dart';
import 'package:ledgerflow/features/auth/repositories/auth_repository.dart';
import 'package:ledgerflow/features/customers/repositories/customer_repository.dart';
import 'package:ledgerflow/features/orders/models/order_model.dart';
import 'package:ledgerflow/features/orders/repositories/order_repository.dart';
import 'package:ledgerflow/features/payments/models/payment_model.dart';
import 'package:ledgerflow/features/payments/repositories/payment_repository.dart';
import 'package:ledgerflow/features/products/repositories/product_repository.dart';
import 'package:ledgerflow/features/reports/repositories/report_repository.dart';
import 'package:ledgerflow/features/staff/repositories/staff_repository.dart';

void main() {
  final db = MockDatabase.instance;
  final authRepo = MockAuthRepository(db: db);
  final productRepo = MockProductRepository(db: db);
  final customerRepo = MockCustomerRepository(db: db);
  final orderRepo = MockOrderRepository(db: db);
  final paymentRepo = MockPaymentRepository(db: db);
  final staffRepo = MockStaffRepository(db: db);
  final reportRepo = MockReportRepository(db: db);
  final auditRepo = MockAuditLogRepository(db: db);

  setUp(() {
    db.resetDemoData();
    db.currentUser = null;
  });

  test('Inactive staff account is blocked from login with 403', () async {
    await expectLater(
      authRepo.login(email: 'inactive@ledgerflow.app', password: '123456'),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
  });

  test('RBAC blocks staff from owner-only endpoints', () async {
    await authRepo.login(email: 'staff@ledgerflow.app', password: '123456');

    await expectLater(
      staffRepo.getStaff(),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
    await expectLater(
      reportRepo.getSummary(),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
    await expectLater(
      auditRepo.getAuditLogs(),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
    await expectLater(
      orderRepo.cancelOrder(orderId: 'o_09', reason: 'Test'),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
  });

  test('Order creation is atomic, deducts stock, and cancel restores stock',
      () async {
    await authRepo.login(email: 'owner@ledgerflow.app', password: '123456');

    final riceBefore = await productRepo.getProductById('p_01');
    final milkBefore = await productRepo.getProductById('p_07');
    expect(milkBefore.stockQty, 0);

    // Must fail without deducting rice stock!
    await expectLater(
      orderRepo.createOrder(
        customerId: 'c_01',
        items: const [
          DraftOrderItem(productId: 'p_01', qty: 2),
          DraftOrderItem(productId: 'p_07', qty: 1),
        ],
      ),
      throwsA(isA<AppException>()),
    );
    expect((await productRepo.getProductById('p_01')).stockQty, riceBefore.stockQty);

    // Valid order deducts stock and snapshots price
    final order = await orderRepo.createOrder(
      customerId: 'c_01',
      items: const [DraftOrderItem(productId: 'p_01', qty: 2)],
    );
    expect(order.orderNo, 'KF-2026-0011');
    expect(
      (await productRepo.getProductById('p_01')).stockQty,
      riceBefore.stockQty - 2,
    );

    // Edit price -> logs price_changed, leaves order snapshot intact
    await productRepo.updateProduct(
      id: 'p_01',
      name: riceBefore.name,
      sku: riceBefore.sku,
      category: riceBefore.category,
      price: 1800,
      lowStockThreshold: riceBefore.lowStockThreshold,
    );
    final detail = await orderRepo.getOrderDetail(order.id);
    expect(detail.order.items.first.unitPriceSnapshot, riceBefore.price);
    final logs = await auditRepo.getAuditLogs(entityType: 'product');
    expect(logs.any((l) => l.action == 'price_changed'), isTrue);

    // Overpayment blocked
    await expectLater(
      paymentRepo.addPayment(
        orderId: order.id,
        amount: order.totalAmount + 100,
        method: PaymentMethod.cash,
      ),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 400),
      ),
    );

    // Partial payment then cancel flags refund review and restores stock
    await paymentRepo.addPayment(
      orderId: order.id,
      amount: 1000,
      method: PaymentMethod.easypaisa,
    );
    final cancelled = await orderRepo.cancelOrder(
      orderId: order.id,
      reason: 'Customer postponed order',
    );
    expect(cancelled.status, OrderStatus.cancelled);
    expect(cancelled.needsRefundReview, isTrue);
    expect((await productRepo.getProductById('p_01')).stockQty, riceBefore.stockQty);
  });

  test('Duplicate customer phone rejected with 409', () async {
    await authRepo.login(email: 'owner@ledgerflow.app', password: '123456');

    await expectLater(
      customerRepo.createCustomer(
        name: 'Duplicate Shop',
        phone: '03004521890',
        address: 'Lahore',
        openingBalance: 0,
      ),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 409),
      ),
    );
  });

  test('simulateNetworkError fails requests cleanly', () async {
    db.simulateNetworkError = true;
    await expectLater(
      authRepo.login(email: 'owner@ledgerflow.app', password: '123456'),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 503),
      ),
    );
    db.resetDemoData();
    expect(db.simulateNetworkError, isFalse);
  });
}
