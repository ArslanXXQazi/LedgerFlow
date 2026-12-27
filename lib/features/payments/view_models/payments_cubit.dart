import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/payment_model.dart';
import '../repositories/payment_repository.dart';

sealed class PaymentsState extends Equatable {
  const PaymentsState();

  @override
  List<Object?> get props => [];
}

final class PaymentsInitial extends PaymentsState {
  const PaymentsInitial();
}

final class PaymentsLoading extends PaymentsState {
  const PaymentsLoading();
}

final class PaymentsLoaded extends PaymentsState {
  const PaymentsLoaded(this.payments);

  final List<PaymentModel> payments;

  double get totalCollected =>
      payments.fold<double>(0, (sum, p) => sum + p.amount);

  @override
  List<Object?> get props => [payments];
}

final class PaymentsEmpty extends PaymentsState {
  const PaymentsEmpty({required this.hasFilters});

  final bool hasFilters;

  @override
  List<Object?> get props => [hasFilters];
}

final class PaymentsError extends PaymentsState {
  const PaymentsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class PaymentsCubit extends Cubit<PaymentsState> {
  PaymentsCubit({PaymentRepository? repository})
      : _repository = repository ?? MockPaymentRepository(),
        super(const PaymentsInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.payments},
      () => load(silent: true),
    );
  }

  final PaymentRepository _repository;
  late final void Function() _unsubscribe;

  String search = '';
  String method = 'All';

  bool get hasFilters => search.trim().isNotEmpty || method != 'All';

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const PaymentsLoading());
    try {
      final list = await _repository.getPayments(
        search: search,
        method: method,
      );
      if (isClosed) return;
      if (list.isEmpty) {
        emit(PaymentsEmpty(hasFilters: hasFilters));
      } else {
        emit(PaymentsLoaded(list));
      }
    } on AppException catch (e) {
      if (!isClosed) emit(PaymentsError(e.message));
    } catch (_) {
      if (!isClosed) emit(const PaymentsError('Failed to load payments.'));
    }
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setMethod(String value) {
    method = value;
    load();
  }

  void clearFilters() {
    search = '';
    method = 'All';
    load();
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
