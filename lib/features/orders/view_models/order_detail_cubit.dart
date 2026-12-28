import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../payments/models/payment_model.dart';
import '../../payments/repositories/payment_repository.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

sealed class OrderDetailState extends Equatable {
  const OrderDetailState();

  @override
  List<Object?> get props => [];
}

final class OrderDetailInitial extends OrderDetailState {
  const OrderDetailInitial();
}

final class OrderDetailLoading extends OrderDetailState {
  const OrderDetailLoading();
}

final class OrderDetailLoaded extends OrderDetailState {
  const OrderDetailLoaded({
    required this.order,
    required this.payments,
    this.isSubmitting = false,
    this.actionMessage,
    this.actionError,
  });

  final OrderModel order;
  final List<PaymentModel> payments;
  final bool isSubmitting;
  final String? actionMessage;
  final String? actionError;

  OrderDetailLoaded copyWith({
    OrderModel? order,
    List<PaymentModel>? payments,
    bool? isSubmitting,
    String? actionMessage,
    String? actionError,
    bool clearFeedback = false,
  }) {
    return OrderDetailLoaded(
      order: order ?? this.order,
      payments: payments ?? this.payments,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: clearFeedback ? null : (actionMessage ?? this.actionMessage),
      actionError: clearFeedback ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props =>
      [order, payments, isSubmitting, actionMessage, actionError];
}

final class OrderDetailError extends OrderDetailState {
  const OrderDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit({
    required this.orderId,
    OrderRepository? repository,
    PaymentRepository? paymentRepository,
  })  : _repository = repository ?? ApiOrderRepository(),
        _paymentRepository = paymentRepository ?? ApiPaymentRepository(),
        super(const OrderDetailInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.orders, SyncEvent.payments},
      () => load(silent: true),
    );
  }

  final String orderId;
  final OrderRepository _repository;
  final PaymentRepository _paymentRepository;
  late final void Function() _unsubscribe;

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const OrderDetailLoading());
    try {
      final data = await _repository.getOrderDetail(orderId);
      if (!isClosed) {
        emit(OrderDetailLoaded(order: data.order, payments: data.payments));
      }
    } on AppException catch (e) {
      if (!isClosed) emit(OrderDetailError(e.message));
    } catch (_) {
      if (!isClosed) emit(const OrderDetailError('Failed to load order.'));
    }
  }

  Future<void> updateStatus(OrderStatus nextStatus) async {
    final current = state;
    if (current is! OrderDetailLoaded) return;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _repository.updateOrderStatus(
        orderId: orderId,
        nextStatus: nextStatus,
      );
      final data = await _repository.getOrderDetail(orderId);
      if (!isClosed) {
        emit(
          OrderDetailLoaded(
            order: data.order,
            payments: data.payments,
            actionMessage: 'Order marked as ${nextStatus.value}.',
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
    }
  }

  Future<void> cancelOrder(String reason) async {
    final current = state;
    if (current is! OrderDetailLoaded) return;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _repository.cancelOrder(orderId: orderId, reason: reason);
      final data = await _repository.getOrderDetail(orderId);
      if (!isClosed) {
        emit(
          OrderDetailLoaded(
            order: data.order,
            payments: data.payments,
            actionMessage: 'Order cancelled and stock restored.',
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
    }
  }

  Future<void> deletePayment(String paymentId) async {
    final current = state;
    if (current is! OrderDetailLoaded) return;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _paymentRepository.deletePayment(paymentId);
      final data = await _repository.getOrderDetail(orderId);
      if (!isClosed) {
        emit(
          OrderDetailLoaded(
            order: data.order,
            payments: data.payments,
            actionMessage: 'Payment removed and order balance updated.',
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
    }
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
