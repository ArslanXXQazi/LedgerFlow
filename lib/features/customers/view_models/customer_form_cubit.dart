import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

sealed class CustomerFormState extends Equatable {
  const CustomerFormState();

  @override
  List<Object?> get props => [];
}

final class CustomerFormInitial extends CustomerFormState {
  const CustomerFormInitial();
}

final class CustomerFormSubmitting extends CustomerFormState {
  const CustomerFormSubmitting();
}

final class CustomerFormSuccess extends CustomerFormState {
  const CustomerFormSuccess(this.customer, this.message);

  final CustomerModel customer;
  final String message;

  @override
  List<Object?> get props => [customer, message];
}

final class CustomerFormError extends CustomerFormState {
  const CustomerFormError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CustomerFormCubit extends Cubit<CustomerFormState> {
  CustomerFormCubit({CustomerRepository? repository})
      : _repository = repository ?? MockCustomerRepository(),
        super(const CustomerFormInitial());

  final CustomerRepository _repository;

  Future<void> save({
    CustomerModel? existing,
    required String name,
    required String phone,
    required String address,
    required double openingBalance,
  }) async {
    emit(const CustomerFormSubmitting());
    try {
      if (existing == null) {
        final created = await _repository.createCustomer(
          name: name,
          phone: phone,
          address: address,
          openingBalance: openingBalance,
        );
        if (!isClosed) {
          emit(CustomerFormSuccess(created, 'Customer added successfully.'));
        }
      } else {
        final updated = await _repository.updateCustomer(
          id: existing.id,
          name: name,
          phone: phone,
          address: address,
          openingBalance: openingBalance,
        );
        if (!isClosed) {
          emit(CustomerFormSuccess(updated, 'Customer updated successfully.'));
        }
      }
    } on AppException catch (e) {
      if (!isClosed) emit(CustomerFormError(e.message));
    } catch (_) {
      if (!isClosed) emit(const CustomerFormError('Failed to save customer.'));
    }
  }
}
