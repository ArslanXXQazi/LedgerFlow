import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/customer_ledger_entry.dart';
import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

sealed class CustomerLedgerState extends Equatable {
  const CustomerLedgerState();

  @override
  List<Object?> get props => [];
}

final class CustomerLedgerInitial extends CustomerLedgerState {
  const CustomerLedgerInitial();
}

final class CustomerLedgerLoading extends CustomerLedgerState {
  const CustomerLedgerLoading();
}

final class CustomerLedgerLoaded extends CustomerLedgerState {
  const CustomerLedgerLoaded({
    required this.customer,
    required this.entries,
    this.filter = 'All',
  });

  final CustomerModel customer;
  final List<CustomerLedgerEntry> entries;
  final String filter;

  List<CustomerLedgerEntry> get filteredEntries {
    if (filter == 'Orders') {
      return entries
          .where((e) => e.type == LedgerEntryType.orderDebit)
          .toList();
    }
    if (filter == 'Payments') {
      return entries
          .where((e) => e.type == LedgerEntryType.paymentCredit)
          .toList();
    }
    return entries;
  }

  CustomerLedgerLoaded copyWith({String? filter}) => CustomerLedgerLoaded(
        customer: customer,
        entries: entries,
        filter: filter ?? this.filter,
      );

  @override
  List<Object?> get props => [customer, entries, filter];
}

final class CustomerLedgerError extends CustomerLedgerState {
  const CustomerLedgerError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CustomerLedgerCubit extends Cubit<CustomerLedgerState> {
  CustomerLedgerCubit({
    required this.customerId,
    CustomerRepository? repository,
  })  : _repository = repository ?? ApiCustomerRepository(),
        super(const CustomerLedgerInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.customers, SyncEvent.orders, SyncEvent.payments},
      () => load(silent: true),
    );
  }

  final String customerId;
  final CustomerRepository _repository;
  late final void Function() _unsubscribe;
  String _filter = 'All';

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const CustomerLedgerLoading());
    try {
      final data = await _repository.getCustomerLedger(customerId);
      if (!isClosed) {
        emit(
          CustomerLedgerLoaded(
            customer: data.customer,
            entries: data.entries,
            filter: _filter,
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) emit(CustomerLedgerError(e.message));
    } catch (_) {
      if (!isClosed) {
        emit(const CustomerLedgerError('Failed to load customer ledger.'));
      }
    }
  }

  void setFilter(String value) {
    _filter = value;
    final current = state;
    if (current is CustomerLedgerLoaded) {
      emit(current.copyWith(filter: value));
    }
  }

  Future<String?> deleteCustomer() async {
    try {
      await _repository.deleteCustomer(customerId);
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Failed to delete customer.';
    }
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
