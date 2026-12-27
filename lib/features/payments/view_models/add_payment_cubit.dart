import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../models/payment_model.dart';
import '../repositories/payment_repository.dart';

sealed class AddPaymentState extends Equatable {
  const AddPaymentState();

  @override
  List<Object?> get props => [];
}

final class AddPaymentInitial extends AddPaymentState {
  const AddPaymentInitial();
}

final class AddPaymentSubmitting extends AddPaymentState {
  const AddPaymentSubmitting();
}

final class AddPaymentSuccess extends AddPaymentState {
  const AddPaymentSuccess(this.payment);

  final PaymentModel payment;

  @override
  List<Object?> get props => [payment];
}

final class AddPaymentError extends AddPaymentState {
  const AddPaymentError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class AddPaymentCubit extends Cubit<AddPaymentState> {
  AddPaymentCubit({PaymentRepository? repository})
      : _repository = repository ?? MockPaymentRepository(),
        super(const AddPaymentInitial());

  final PaymentRepository _repository;

  Future<void> submit({
    required String orderId,
    required double amount,
    required PaymentMethod method,
    String referenceNo = '',
    String? receiptLabel,
    String note = '',
  }) async {
    emit(const AddPaymentSubmitting());
    try {
      final payment = await _repository.addPayment(
        orderId: orderId,
        amount: amount,
        method: method,
        referenceNo: referenceNo,
        receiptLabel: receiptLabel,
        note: note,
      );
      if (!isClosed) emit(AddPaymentSuccess(payment));
    } on AppException catch (e) {
      if (!isClosed) emit(AddPaymentError(e.message));
    } catch (_) {
      if (!isClosed) {
        emit(const AddPaymentError('Unable to record payment.'));
      }
    }
  }
}
