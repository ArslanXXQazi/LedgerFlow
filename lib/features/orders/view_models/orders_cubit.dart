import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

sealed class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

final class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

final class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

final class OrdersLoaded extends OrdersState {
  const OrdersLoaded({
    required this.orders,
    required this.totalCount,
    required this.hasMore,
    required this.page,
    this.isLoadingMore = false,
  });

  final List<OrderModel> orders;
  final int totalCount;
  final bool hasMore;
  final int page;
  final bool isLoadingMore;

  OrdersLoaded copyWith({bool? isLoadingMore}) => OrdersLoaded(
        orders: orders,
        totalCount: totalCount,
        hasMore: hasMore,
        page: page,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );

  @override
  List<Object?> get props => [orders, totalCount, hasMore, page, isLoadingMore];
}

final class OrdersEmpty extends OrdersState {
  const OrdersEmpty({required this.hasFilters});

  final bool hasFilters;

  @override
  List<Object?> get props => [hasFilters];
}

final class OrdersError extends OrdersState {
  const OrdersError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({OrderRepository? repository})
      : _repository = repository ?? MockOrderRepository(),
        super(const OrdersInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.orders},
      () => load(silent: true),
    );
  }

  final OrderRepository _repository;
  late final void Function() _unsubscribe;

  String search = '';
  String status = 'All';
  String dateRange = 'All Time';
  int _page = 1;
  static const int _limit = 8;

  bool get hasFilters =>
      search.trim().isNotEmpty || status != 'All' || dateRange != 'All Time';

  Future<void> load({bool silent = false}) async {
    _page = 1;
    if (!silent) emit(const OrdersLoading());
    try {
      final res = await _repository.getOrders(
        search: search,
        status: status,
        dateRange: dateRange,
        page: _page,
        limit: _limit,
      );
      if (isClosed) return;
      if (res.items.isEmpty) {
        emit(OrdersEmpty(hasFilters: hasFilters));
      } else {
        emit(
          OrdersLoaded(
            orders: res.items,
            totalCount: res.totalCount,
            hasMore: res.hasMore,
            page: res.page,
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) emit(OrdersError(e.message));
    } catch (_) {
      if (!isClosed) emit(const OrdersError('Failed to load orders.'));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! OrdersLoaded || !current.hasMore || current.isLoadingMore) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = _page + 1;
      final res = await _repository.getOrders(
        search: search,
        status: status,
        dateRange: dateRange,
        page: nextPage,
        limit: _limit,
      );
      if (isClosed) return;
      _page = nextPage;
      emit(
        OrdersLoaded(
          orders: res.items,
          totalCount: res.totalCount,
          hasMore: res.hasMore,
          page: res.page,
        ),
      );
    } on AppException catch (e) {
      if (!isClosed) emit(OrdersError(e.message));
    }
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setStatus(String value) {
    status = value;
    load();
  }

  void setDateRange(String value) {
    dateRange = value;
    load();
  }

  void clearFilters() {
    search = '';
    status = 'All';
    dateRange = 'All Time';
    load();
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
