import '../../../core/errors/app_exception.dart';
import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';

enum StockAdjustMode { restock, remove, setExact }

class PaginatedProducts {
  const PaginatedProducts({
    required this.items,
    required this.totalCount,
    required this.hasMore,
    required this.page,
  });

  final List<ProductModel> items;
  final int totalCount;
  final bool hasMore;
  final int page;
}

/// Future REST endpoints (Node.js / Express):
/// - GET    /api/products?search=&category=&lowStock=&includeInactive=&page=1&limit=8
/// - GET    /api/products/:id
/// - GET    /api/products/:id/stock-movements
/// - POST   /api/products                 (Owner only)
/// - PUT    /api/products/:id             (Owner only; logs price_changed)
/// - POST   /api/products/:id/adjust-stock (Owner only)
/// - PATCH  /api/products/:id/status      (Owner only; soft delete/restore)
abstract class ProductRepository {
  Future<PaginatedProducts> getProducts({
    String search = '',
    String category = 'All',
    bool lowStockOnly = false,
    bool includeInactive = false,
    int page = 1,
    int limit = 8,
  });

  Future<List<ProductModel>> getActiveProducts();
  Future<ProductModel> getProductById(String id);
  Future<List<StockMovementModel>> getStockMovements(String productId);

  Future<ProductModel> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQty,
    required int lowStockThreshold,
    String description = '',
    String? imageLabel,
    String iconName = 'inventory_2',
    int colorHex = 0xFF0F766E,
  });

  Future<ProductModel> updateProduct({
    required String id,
    required String name,
    required String sku,
    required String category,
    required double price,
    required int lowStockThreshold,
    String description = '',
    String? imageLabel,
  });

  Future<ProductModel> adjustStock({
    required String productId,
    required StockAdjustMode mode,
    required int quantity,
    String note = '',
  });

  Future<ProductModel> setProductActive({
    required String productId,
    required bool isActive,
  });
}

class MockProductRepository implements ProductRepository {
  MockProductRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<PaginatedProducts> getProducts({
    String search = '',
    String category = 'All',
    bool lowStockOnly = false,
    bool includeInactive = false,
    int page = 1,
    int limit = 8,
  }) async {
    // GET /api/products
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    final user = _db.requireAuthenticatedUser();
    final allowInactive = includeInactive && user.isOwner;
    final query = search.trim().toLowerCase();

    var list = _db.rawProducts.where((p) {
      if (!allowInactive && !p.isActive) return false;
      if (category != 'All' && p.category != category) return false;
      if (lowStockOnly && !p.needsAlert) return false;
      if (query.isNotEmpty) {
        final matchName = p.name.toLowerCase().contains(query);
        final matchSku = p.sku.toLowerCase().contains(query);
        if (!matchName && !matchSku) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final total = list.length;
    final end = (page * limit).clamp(0, total);
    final items = list.take(end).map((p) => p.copyWith()).toList();
    return PaginatedProducts(
      items: items,
      totalCount: total,
      hasMore: end < total,
      page: page,
    );
  }

  @override
  Future<List<ProductModel>> getActiveProducts() async {
    await _db.simulateRequest(minMs: 250, maxMs: 450);
    _db.requireAuthenticatedUser();
    return _db.rawProducts
        .where((p) => p.isActive)
        .map((p) => p.copyWith())
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    // GET /api/products/:id
    await _db.simulateRequest(minMs: 250, maxMs: 500);
    _db.requireAuthenticatedUser();
    final idx = _db.rawProducts.indexWhere((p) => p.id == id);
    if (idx == -1) {
      throw AppException.notFound('Product not found.');
    }
    return _db.rawProducts[idx].copyWith();
  }

  @override
  Future<List<StockMovementModel>> getStockMovements(String productId) async {
    // GET /api/products/:id/stock-movements
    await _db.simulateRequest(minMs: 250, maxMs: 500);
    _db.requireAuthenticatedUser();
    final list = _db.rawStockMovements
        .where((m) => m.productId == productId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<ProductModel> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQty,
    required int lowStockThreshold,
    String description = '',
    String? imageLabel,
    String iconName = 'inventory_2',
    int colorHex = 0xFF0F766E,
  }) async {
    // POST /api/products
    await _db.simulateRequest(minMs: 500, maxMs: 800);
    final owner = _db.requireOwner();

    final trimmedSku = sku.trim().toUpperCase();
    final skuExists = _db.rawProducts.any(
      (p) => p.sku.toUpperCase() == trimmedSku,
    );
    if (skuExists) {
      throw AppException.conflict('A product with SKU "$trimmedSku" already exists.');
    }
    if (price <= 0) {
      throw AppException.badRequest('Price must be greater than 0.');
    }
    if (stockQty < 0) {
      throw AppException.badRequest('Initial stock cannot be negative.');
    }

    final product = ProductModel(
      id: _db.nextId('p'),
      name: name.trim(),
      sku: trimmedSku,
      category: category,
      price: price,
      stockQty: stockQty,
      lowStockThreshold: lowStockThreshold,
      description: description.trim(),
      imageLabel: imageLabel,
      iconName: iconName,
      colorHex: colorHex,
      isActive: true,
      updatedAt: DateTime.now(),
    );

    _db.rawProducts.insert(0, product);
    if (stockQty > 0) {
      _db.addStockMovement(
        productId: product.id,
        productName: product.name,
        type: StockMovementType.restock,
        qtyDelta: stockQty,
        previousQty: 0,
        newQty: stockQty,
        user: owner,
        note: 'Opening stock added on product creation.',
      );
    }
    _db.addAuditLog(
      action: 'product_created',
      entityType: 'product',
      entityId: product.id,
      summary: 'Created product ${product.name} (${product.sku}).',
      user: owner,
    );
    DataSyncBus.instance.notify({
      SyncEvent.products,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return product.copyWith();
  }

  @override
  Future<ProductModel> updateProduct({
    required String id,
    required String name,
    required String sku,
    required String category,
    required double price,
    required int lowStockThreshold,
    String description = '',
    String? imageLabel,
  }) async {
    // PUT /api/products/:id
    await _db.simulateRequest(minMs: 500, maxMs: 800);
    final owner = _db.requireOwner();

    final idx = _db.rawProducts.indexWhere((p) => p.id == id);
    if (idx == -1) throw AppException.notFound('Product not found.');

    final existing = _db.rawProducts[idx];
    final trimmedSku = sku.trim().toUpperCase();
    final duplicate = _db.rawProducts.any(
      (p) => p.id != id && p.sku.toUpperCase() == trimmedSku,
    );
    if (duplicate) {
      throw AppException.conflict('SKU "$trimmedSku" is already in use.');
    }
    if (price <= 0) {
      throw AppException.badRequest('Price must be greater than 0.');
    }

    final updated = existing.copyWith(
      name: name.trim(),
      sku: trimmedSku,
      category: category,
      price: price,
      lowStockThreshold: lowStockThreshold,
      description: description.trim(),
      imageLabel: imageLabel ?? existing.imageLabel,
      updatedAt: DateTime.now(),
    );
    _db.rawProducts[idx] = updated;

    if (existing.price != updated.price) {
      _db.addAuditLog(
        action: 'price_changed',
        entityType: 'product',
        entityId: updated.id,
        summary:
            '${updated.name} price changed from Rs. ${existing.price.round()} to Rs. ${updated.price.round()}.',
        user: owner,
      );
    } else {
      _db.addAuditLog(
        action: 'product_updated',
        entityType: 'product',
        entityId: updated.id,
        summary: 'Updated product details for ${updated.name}.',
        user: owner,
      );
    }

    DataSyncBus.instance.notify({
      SyncEvent.products,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return updated.copyWith();
  }

  @override
  Future<ProductModel> adjustStock({
    required String productId,
    required StockAdjustMode mode,
    required int quantity,
    String note = '',
  }) async {
    // POST /api/products/:id/adjust-stock
    await _db.simulateRequest(minMs: 450, maxMs: 750);
    final owner = _db.requireOwner();

    final idx = _db.rawProducts.indexWhere((p) => p.id == productId);
    if (idx == -1) throw AppException.notFound('Product not found.');
    if (mode != StockAdjustMode.setExact && quantity <= 0) {
      throw AppException.badRequest('Quantity must be greater than 0.');
    }
    if (mode == StockAdjustMode.setExact && quantity < 0) {
      throw AppException.badRequest('Stock cannot be negative.');
    }

    final existing = _db.rawProducts[idx];
    final int newQty = switch (mode) {
      StockAdjustMode.restock => existing.stockQty + quantity,
      StockAdjustMode.remove => existing.stockQty - quantity,
      StockAdjustMode.setExact => quantity,
    };

    if (newQty < 0) {
      throw AppException.badRequest(
        'Stock cannot become negative. Available: ${existing.stockQty}.',
      );
    }

    final delta = newQty - existing.stockQty;
    final updated = existing.copyWith(
      stockQty: newQty,
      updatedAt: DateTime.now(),
    );
    _db.rawProducts[idx] = updated;

    final type = mode == StockAdjustMode.restock
        ? StockMovementType.restock
        : StockMovementType.adjustment;
    final trimmedNote = note.trim();
    _db.addStockMovement(
      productId: updated.id,
      productName: updated.name,
      type: type,
      qtyDelta: delta,
      previousQty: existing.stockQty,
      newQty: newQty,
      user: owner,
      note: trimmedNote.isEmpty ? 'Manual ${mode.name} update.' : trimmedNote,
    );
    _db.addAuditLog(
      action: mode == StockAdjustMode.restock ? 'restock' : 'stock_adjusted',
      entityType: 'product',
      entityId: updated.id,
      summary:
          '${updated.name} stock ${delta >= 0 ? '+$delta' : '$delta'} (${existing.stockQty} → $newQty).',
      user: owner,
    );

    DataSyncBus.instance.notify({
      SyncEvent.products,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return updated.copyWith();
  }

  @override
  Future<ProductModel> setProductActive({
    required String productId,
    required bool isActive,
  }) async {
    // PATCH /api/products/:id/status
    await _db.simulateRequest(minMs: 400, maxMs: 700);
    final owner = _db.requireOwner();

    final idx = _db.rawProducts.indexWhere((p) => p.id == productId);
    if (idx == -1) throw AppException.notFound('Product not found.');

    final existing = _db.rawProducts[idx];
    final updated = existing.copyWith(
      isActive: isActive,
      updatedAt: DateTime.now(),
    );
    _db.rawProducts[idx] = updated;

    _db.addAuditLog(
      action: isActive ? 'product_restored' : 'product_deactivated',
      entityType: 'product',
      entityId: updated.id,
      summary:
          '${isActive ? 'Restored' : 'Deactivated'} product ${updated.name}.',
      user: owner,
    );
    DataSyncBus.instance.notify({
      SyncEvent.products,
      SyncEvent.dashboard,
      SyncEvent.reports,
      SyncEvent.auditLogs,
    });
    return updated.copyWith();
  }
}
