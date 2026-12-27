import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../customers/models/customer_model.dart';
import '../../customers/repositories/customer_repository.dart';
import '../../products/models/product_model.dart';
import '../../products/repositories/product_repository.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

sealed class CreateOrderState extends Equatable {
  const CreateOrderState();

  @override
  List<Object?> get props => [];
}

final class CreateOrderLoading extends CreateOrderState {
  const CreateOrderLoading();
}

final class CreateOrderReady extends CreateOrderState {
  const CreateOrderReady({
    required this.customers,
    required this.products,
    this.selectedCustomer,
    this.cart = const {},
    this.productSearch = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  final List<CustomerModel> customers;
  final List<ProductModel> products;
  final CustomerModel? selectedCustomer;
  final Map<String, int> cart;
  final String productSearch;
  final bool isSubmitting;
  final String? errorMessage;

  List<ProductModel> get filteredProducts {
    final q = productSearch.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q),
        )
        .toList();
  }

  int get totalItems => cart.values.fold(0, (sum, q) => sum + q);

  double get totalAmount {
    double sum = 0;
    for (final entry in cart.entries) {
      final prod = products.where((p) => p.id == entry.key);
      if (prod.isNotEmpty) {
        sum += prod.first.price * entry.value;
      }
    }
    return sum;
  }

  CreateOrderReady copyWith({
    List<CustomerModel>? customers,
    List<ProductModel>? products,
    CustomerModel? selectedCustomer,
    Map<String, int>? cart,
    String? productSearch,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CreateOrderReady(
      customers: customers ?? this.customers,
      products: products ?? this.products,
      selectedCustomer: selectedCustomer ?? this.selectedCustomer,
      cart: cart ?? this.cart,
      productSearch: productSearch ?? this.productSearch,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        customers,
        products,
        selectedCustomer,
        cart,
        productSearch,
        isSubmitting,
        errorMessage,
      ];
}

final class CreateOrderSuccess extends CreateOrderState {
  const CreateOrderSuccess(this.order);

  final OrderModel order;

  @override
  List<Object?> get props => [order];
}

final class CreateOrderError extends CreateOrderState {
  const CreateOrderError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CreateOrderCubit extends Cubit<CreateOrderState> {
  CreateOrderCubit({
    this.initialCustomerId,
    OrderRepository? orderRepo,
    CustomerRepository? customerRepo,
    ProductRepository? productRepo,
  })  : _orderRepo = orderRepo ?? MockOrderRepository(),
        _customerRepo = customerRepo ?? MockCustomerRepository(),
        _productRepo = productRepo ?? MockProductRepository(),
        super(const CreateOrderLoading());

  final String? initialCustomerId;
  final OrderRepository _orderRepo;
  final CustomerRepository _customerRepo;
  final ProductRepository _productRepo;

  Future<void> load() async {
    emit(const CreateOrderLoading());
    try {
      final results = await Future.wait([
        _customerRepo.getCustomers(),
        _productRepo.getActiveProducts(),
      ]);
      if (isClosed) return;
      final customers = results[0] as List<CustomerModel>;
      final products = results[1] as List<ProductModel>;
      CustomerModel? initialCustomer;
      if (initialCustomerId != null) {
        final match = customers.where((c) => c.id == initialCustomerId);
        if (match.isNotEmpty) initialCustomer = match.first;
      }
      emit(
        CreateOrderReady(
          customers: customers,
          products: products,
          selectedCustomer: initialCustomer,
        ),
      );
    } on AppException catch (e) {
      if (!isClosed) emit(CreateOrderError(e.message));
    } catch (_) {
      if (!isClosed) {
        emit(const CreateOrderError('Failed to load customers and products.'));
      }
    }
  }

  Future<void> refreshCustomers({CustomerModel? selectCustomer}) async {
    final current = state;
    if (current is! CreateOrderReady) return;
    try {
      final customers = await _customerRepo.getCustomers();
      if (isClosed) return;
      emit(
        current.copyWith(
          customers: customers,
          selectedCustomer: selectCustomer ?? current.selectedCustomer,
          clearError: true,
        ),
      );
    } on AppException catch (e) {
      if (!isClosed) emit(current.copyWith(errorMessage: e.message));
    }
  }

  void selectCustomer(CustomerModel customer) {
    final current = state;
    if (current is CreateOrderReady) {
      emit(current.copyWith(selectedCustomer: customer, clearError: true));
    }
  }

  void setProductSearch(String value) {
    final current = state;
    if (current is CreateOrderReady) {
      emit(current.copyWith(productSearch: value, clearError: true));
    }
  }

  void incrementItem(ProductModel product) {
    final current = state;
    if (current is! CreateOrderReady) return;
    final qty = current.cart[product.id] ?? 0;
    if (qty >= product.stockQty) {
      emit(
        current.copyWith(
          errorMessage:
              'Only ${product.stockQty} pcs available for ${product.name}.',
        ),
      );
      return;
    }
    final nextCart = Map<String, int>.from(current.cart);
    nextCart[product.id] = qty + 1;
    emit(current.copyWith(cart: nextCart, clearError: true));
  }

  void decrementItem(ProductModel product) {
    final current = state;
    if (current is! CreateOrderReady) return;
    final qty = current.cart[product.id] ?? 0;
    if (qty <= 0) return;
    final nextCart = Map<String, int>.from(current.cart);
    if (qty == 1) {
      nextCart.remove(product.id);
    } else {
      nextCart[product.id] = qty - 1;
    }
    emit(current.copyWith(cart: nextCart, clearError: true));
  }

  Future<void> placeOrder({String notes = ''}) async {
    final current = state;
    if (current is! CreateOrderReady || current.isSubmitting) return;
    if (current.selectedCustomer == null) {
      emit(current.copyWith(errorMessage: 'Please select a customer first.'));
      return;
    }
    if (current.cart.isEmpty) {
      emit(
        current.copyWith(
          errorMessage: 'Add at least one product to the cart.',
        ),
      );
      return;
    }

    emit(current.copyWith(isSubmitting: true, clearError: true));
    try {
      final draftItems = current.cart.entries
          .map((e) => DraftOrderItem(productId: e.key, qty: e.value))
          .toList();
      final order = await _orderRepo.createOrder(
        customerId: current.selectedCustomer!.id,
        items: draftItems,
        notes: notes,
      );
      if (!isClosed) emit(CreateOrderSuccess(order));
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, errorMessage: e.message));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          current.copyWith(
            isSubmitting: false,
            errorMessage: 'Unable to place order. Please try again.',
          ),
        );
      }
    }
  }
}
