import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/category_model.dart';

/// REST endpoints (Node.js / Express):
/// - GET    /api/categories       (Owner & Staff)
/// - POST   /api/categories       (Owner)
/// - PUT    /api/categories/:id   (Owner — cascades rename to products)
/// - DELETE /api/categories/:id   (Owner — guarded if products use it)
abstract class CategoryRepository {
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel> createCategory(String name);
  Future<CategoryModel> updateCategory({
    required String id,
    required String name,
  });
  Future<void> deleteCategory(String id);
}

class ApiCategoryRepository implements CategoryRepository {
  ApiCategoryRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  void _notifyChanged() => DataSyncBus.instance.notify({
        SyncEvent.categories,
        SyncEvent.products,
        SyncEvent.auditLogs,
      });

  @override
  Future<List<CategoryModel>> getCategories() async {
    final res = await _client.get(ApiConfig.categoriesPath);
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CategoryModel> createCategory(String name) async {
    final res = await _client.post(
      ApiConfig.categoriesPath,
      body: {'name': name.trim()},
    );
    _notifyChanged();
    return CategoryModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<CategoryModel> updateCategory({
    required String id,
    required String name,
  }) async {
    final res = await _client.put(
      '${ApiConfig.categoriesPath}/$id',
      body: {'name': name.trim()},
    );
    _notifyChanged();
    return CategoryModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _client.delete('${ApiConfig.categoriesPath}/$id');
    _notifyChanged();
  }
}
