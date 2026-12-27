import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

sealed class CustomersState extends Equatable {
  const CustomersState();

  @override
  List<Object?> get props => [];
}

final class CustomersInitial extends CustomersState {
  const CustomersInitial();
}

final class CustomersLoading extends CustomersState {
  const CustomersLoading();
}

final class CustomersLoaded extends CustomersState {
  const CustomersLoaded(this.customers);

  final List<CustomerModel> customers;

  @override
  List<Object?> get props => [customers];
}

final class CustomersEmpty extends CustomersState {
  const CustomersEmpty({required this.hasFilters});

  final bool hasFilters;

  @override
  List<Object?> get props => [hasFilters];
}

final class CustomersError extends CustomersState {
  const CustomersError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CustomersCubit extends Cubit<CustomersState> {
  CustomersCubit({CustomerRepository? repository})
      : _repository = repository ?? MockCustomerRepository(),
        super(const CustomersInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.customers},
      () => load(silent: true),
    );
  }

  final CustomerRepository _repository;
  late final void Function() _unsubscribe;

  String search = '';
  String filter = 'All';

  bool get hasFilters => search.trim().isNotEmpty || filter != 'All';

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const CustomersLoading());
    try {
      final list = await _repository.getCustomers(
        search: search,
        filter: filter,
      );
      if (isClosed) return;
      if (list.isEmpty) {
        emit(CustomersEmpty(hasFilters: hasFilters));
      } else {
        emit(CustomersLoaded(list));
      }
    } on AppException catch (e) {
      if (!isClosed) emit(CustomersError(e.message));
    } catch (_) {
      if (!isClosed) emit(const CustomersError('Failed to load customers.'));
    }
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setFilter(String value) {
    filter = value;
    load();
  }

  void clearFilters() {
    search = '';
    filter = 'All';
    load();
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
