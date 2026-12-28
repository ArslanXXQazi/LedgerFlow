import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';

sealed class ProductFormState extends Equatable {
  const ProductFormState();

  @override
  List<Object?> get props => [];
}

final class ProductFormInitial extends ProductFormState {
  const ProductFormInitial();
}

final class ProductFormSubmitting extends ProductFormState {
  const ProductFormSubmitting();
}

final class ProductFormSuccess extends ProductFormState {
  const ProductFormSuccess(this.product, this.message);

  final ProductModel product;
  final String message;

  @override
  List<Object?> get props => [product, message];
}

final class ProductFormError extends ProductFormState {
  const ProductFormError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ProductFormCubit extends Cubit<ProductFormState> {
  ProductFormCubit({ProductRepository? repository})
      : _repository = repository ?? ApiProductRepository(),
        super(const ProductFormInitial());

  final ProductRepository _repository;

  Future<void> save({
    ProductModel? existing,
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQty,
    required int lowStockThreshold,
    String description = '',
    String? imageLabel,
  }) async {
    emit(const ProductFormSubmitting());
    try {
      if (existing == null) {
        final (iconName, colorHex) = _styleForCategory(category);
        final created = await _repository.createProduct(
          name: name,
          sku: sku,
          category: category,
          price: price,
          stockQty: stockQty,
          lowStockThreshold: lowStockThreshold,
          description: description,
          imageLabel: imageLabel,
          iconName: iconName,
          colorHex: colorHex,
        );
        if (!isClosed) {
          emit(ProductFormSuccess(created, 'Product created successfully.'));
        }
      } else {
        final updated = await _repository.updateProduct(
          id: existing.id,
          name: name,
          sku: sku,
          category: category,
          price: price,
          lowStockThreshold: lowStockThreshold,
          description: description,
          imageLabel: imageLabel,
        );
        if (!isClosed) {
          emit(
            ProductFormSuccess(
              updated,
              existing.price != updated.price
                  ? 'Product updated (price change logged).'
                  : 'Product updated successfully.',
            ),
          );
        }
      }
    } on AppException catch (e) {
      if (!isClosed) emit(ProductFormError(e.message));
    } catch (_) {
      if (!isClosed) emit(const ProductFormError('Failed to save product.'));
    }
  }

  (String, int) _styleForCategory(String category) {
    return switch (category) {
      'Grocery' => ('rice_bowl', 0xFF0F766E),
      'Beverages' => ('local_drink', 0xFF2563EB),
      'Snacks' => ('cookie', 0xFFD97706),
      'Dairy' => ('egg_alt', 0xFF0284C7),
      'Personal Care' => ('spa', 0xFF7C3AED),
      _ => ('inventory_2', 0xFF0F766E),
    };
  }
}
