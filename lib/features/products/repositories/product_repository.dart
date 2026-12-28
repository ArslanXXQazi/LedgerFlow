import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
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

/// REST endpoints (Node.js / Express):
/// - GET    /api/products
/// - GET    /api/products/active
/// - GET    /api/products/:id
/// - GET    /api/products/:id/stock-movements
/// - POST   /api/products                 (Owner)
/// - PUT    /api/products/:id             (Owner)
/// - POST   /api/products/:id/adjust-stock (Owner)
/// - PATCH  /api/products/:id/status      (Owner)
/// - DELETE /api/products/:id             (Owner)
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

  Future<void> deleteProduct(String productId);
}

class ApiProductRepository implements ProductRepository {
  ApiProductRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  void _notifyChanged() => DataSyncBus.instance.notify({
        SyncEvent.products,
        SyncEvent.dashboard,
        SyncEvent.reports,
        SyncEvent.auditLogs,
      });

  @override
  Future<PaginatedProducts> getProducts({
    String search = '',
    String category = 'All',
    bool lowStockOnly = false,
    bool includeInactive = false,
    int page = 1,
    int limit = 8,
  }) async {
    final res = await _client.get(
      ApiConfig.productsPath,
      query: {
        'search': search,
        'category': category,
        'lowStock': '$lowStockOnly',
        'includeInactive': '$includeInactive',
        'page': '$page',
        'limit': '$limit',
      },
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? const {};
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];
    return PaginatedProducts(
      items: rawItems
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCount: (data['total_count'] as num?)?.toInt() ?? 0,
      hasMore: data['has_more'] as bool? ?? false,
      page: (data['page'] as num?)?.toInt() ?? page,
    );
  }

  @override
  Future<List<ProductModel>> getActiveProducts() async {
    final res = await _client.get('${ApiConfig.productsPath}/active');
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    final res = await _client.get('${ApiConfig.productsPath}/$id');
    return ProductModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<List<StockMovementModel>> getStockMovements(String productId) async {
    final res = await _client.get(
      '${ApiConfig.productsPath}/$productId/stock-movements',
    );
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => StockMovementModel.fromJson(e as Map<String, dynamic>))
        .toList();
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
    final res = await _client.post(
      ApiConfig.productsPath,
      body: {
        'name': name.trim(),
        'sku': sku.trim(),
        'category': category,
        'price': price,
        'stock_qty': stockQty,
        'low_stock_threshold': lowStockThreshold,
        'description': description.trim(),
        'image_label': imageLabel,
        'icon_name': iconName,
        'color_hex': colorHex,
      },
    );
    _notifyChanged();
    return ProductModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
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
    final res = await _client.put(
      '${ApiConfig.productsPath}/$id',
      body: {
        'name': name.trim(),
        'sku': sku.trim(),
        'category': category,
        'price': price,
        'low_stock_threshold': lowStockThreshold,
        'description': description.trim(),
        'image_label': ?imageLabel,
      },
    );
    _notifyChanged();
    return ProductModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<ProductModel> adjustStock({
    required String productId,
    required StockAdjustMode mode,
    required int quantity,
    String note = '',
  }) async {
    final res = await _client.post(
      '${ApiConfig.productsPath}/$productId/adjust-stock',
      body: {
        'mode': mode.name,
        'quantity': quantity,
        'note': note.trim(),
      },
    );
    _notifyChanged();
    return ProductModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<ProductModel> setProductActive({
    required String productId,
    required bool isActive,
  }) async {
    final res = await _client.patch(
      '${ApiConfig.productsPath}/$productId/status',
      body: {'is_active': isActive},
    );
    _notifyChanged();
    return ProductModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _client.delete('${ApiConfig.productsPath}/$productId');
    _notifyChanged();
  }
}
