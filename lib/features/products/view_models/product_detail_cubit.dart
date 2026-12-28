import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';
import '../repositories/product_repository.dart';

sealed class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

final class ProductDetailInitial extends ProductDetailState {
  const ProductDetailInitial();
}

final class ProductDetailLoading extends ProductDetailState {
  const ProductDetailLoading();
}

final class ProductDetailLoaded extends ProductDetailState {
  const ProductDetailLoaded({
    required this.product,
    required this.movements,
    this.isSubmitting = false,
    this.actionMessage,
    this.actionError,
  });

  final ProductModel product;
  final List<StockMovementModel> movements;
  final bool isSubmitting;
  final String? actionMessage;
  final String? actionError;

  ProductDetailLoaded copyWith({
    ProductModel? product,
    List<StockMovementModel>? movements,
    bool? isSubmitting,
    String? actionMessage,
    String? actionError,
    bool clearFeedback = false,
  }) {
    return ProductDetailLoaded(
      product: product ?? this.product,
      movements: movements ?? this.movements,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: clearFeedback ? null : (actionMessage ?? this.actionMessage),
      actionError: clearFeedback ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props =>
      [product, movements, isSubmitting, actionMessage, actionError];
}

final class ProductDetailError extends ProductDetailState {
  const ProductDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({
    required this.productId,
    ProductRepository? repository,
  })  : _repository = repository ?? ApiProductRepository(),
        super(const ProductDetailInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.products},
      () => load(silent: true),
    );
  }

  final String productId;
  final ProductRepository _repository;
  late final void Function() _unsubscribe;

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const ProductDetailLoading());
    try {
      final results = await Future.wait([
        _repository.getProductById(productId),
        _repository.getStockMovements(productId),
      ]);
      if (isClosed) return;
      emit(
        ProductDetailLoaded(
          product: results[0] as ProductModel,
          movements: results[1] as List<StockMovementModel>,
        ),
      );
    } on AppException catch (e) {
      if (!isClosed) emit(ProductDetailError(e.message));
    } catch (_) {
      if (!isClosed) emit(const ProductDetailError('Failed to load product.'));
    }
  }

  Future<bool> adjustStock({
    required StockAdjustMode mode,
    required int quantity,
    String note = '',
  }) async {
    final current = state;
    if (current is! ProductDetailLoaded) return false;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _repository.adjustStock(
        productId: productId,
        mode: mode,
        quantity: quantity,
        note: note,
      );
      final updated = await _repository.getProductById(productId);
      final movements = await _repository.getStockMovements(productId);
      if (!isClosed) {
        emit(
          ProductDetailLoaded(
            product: updated,
            movements: movements,
            actionMessage: 'Stock updated successfully.',
          ),
        );
      }
      return true;
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
      return false;
    }
  }

  Future<bool> toggleActive() async {
    final current = state;
    if (current is! ProductDetailLoaded) return false;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final target = !current.product.isActive;
      final updated = await _repository.setProductActive(
        productId: productId,
        isActive: target,
      );
      if (!isClosed) {
        emit(
          current.copyWith(
            product: updated,
            isSubmitting: false,
            actionMessage: target
                ? 'Product restored to active catalog.'
                : 'Product deactivated.',
          ),
        );
      }
      return true;
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
      return false;
    }
  }

  Future<bool> deleteProduct() async {
    final current = state;
    if (current is! ProductDetailLoaded) return false;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _repository.deleteProduct(productId);
      return true;
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
      return false;
    }
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
