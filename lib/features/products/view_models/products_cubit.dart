import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';

sealed class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

final class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsLoaded extends ProductsState {
  const ProductsLoaded({
    required this.products,
    required this.totalCount,
    required this.hasMore,
    required this.page,
    this.isLoadingMore = false,
  });

  final List<ProductModel> products;
  final int totalCount;
  final bool hasMore;
  final int page;
  final bool isLoadingMore;

  ProductsLoaded copyWith({
    List<ProductModel>? products,
    int? totalCount,
    bool? hasMore,
    int? page,
    bool? isLoadingMore,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props =>
      [products, totalCount, hasMore, page, isLoadingMore];
}

final class ProductsEmpty extends ProductsState {
  const ProductsEmpty({required this.hasFilters});

  final bool hasFilters;

  @override
  List<Object?> get props => [hasFilters];
}

final class ProductsError extends ProductsState {
  const ProductsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({ProductRepository? repository})
      : _repository = repository ?? MockProductRepository(),
        super(const ProductsInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.products},
      () => load(silent: true),
    );
  }

  final ProductRepository _repository;
  late final void Function() _unsubscribe;

  String search = '';
  String category = 'All';
  bool lowStockOnly = false;
  bool includeInactive = false;
  int _page = 1;
  static const int _limit = 8;

  bool get hasActiveFilters =>
      search.trim().isNotEmpty ||
      category != 'All' ||
      lowStockOnly ||
      includeInactive;

  Future<void> load({bool silent = false}) async {
    _page = 1;
    if (!silent) emit(const ProductsLoading());
    try {
      final res = await _repository.getProducts(
        search: search,
        category: category,
        lowStockOnly: lowStockOnly,
        includeInactive: includeInactive,
        page: _page,
        limit: _limit,
      );
      if (isClosed) return;
      if (res.items.isEmpty) {
        emit(ProductsEmpty(hasFilters: hasActiveFilters));
      } else {
        emit(
          ProductsLoaded(
            products: res.items,
            totalCount: res.totalCount,
            hasMore: res.hasMore,
            page: res.page,
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    } catch (_) {
      if (!isClosed) emit(const ProductsError('Failed to load products.'));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsLoaded || !current.hasMore || current.isLoadingMore) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = _page + 1;
      final res = await _repository.getProducts(
        search: search,
        category: category,
        lowStockOnly: lowStockOnly,
        includeInactive: includeInactive,
        page: nextPage,
        limit: _limit,
      );
      if (isClosed) return;
      _page = nextPage;
      emit(
        ProductsLoaded(
          products: res.items,
          totalCount: res.totalCount,
          hasMore: res.hasMore,
          page: res.page,
        ),
      );
    } on AppException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    }
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setCategory(String value) {
    category = value;
    load();
  }

  void toggleLowStockOnly() {
    lowStockOnly = !lowStockOnly;
    load();
  }

  void toggleIncludeInactive() {
    includeInactive = !includeInactive;
    load();
  }

  void clearFilters() {
    search = '';
    category = 'All';
    lowStockOnly = false;
    includeInactive = false;
    load();
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
