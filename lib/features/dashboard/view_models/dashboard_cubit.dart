import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/dashboard_summary_model.dart';
import '../repositories/dashboard_repository.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.summary);

  final DashboardSummaryModel summary;

  @override
  List<Object?> get props => [summary];
}

final class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({DashboardRepository? repository})
      : _repository = repository ?? MockDashboardRepository(),
        super(const DashboardInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.dashboard},
      () => load(silent: true),
    );
  }

  final DashboardRepository _repository;
  late final void Function() _unsubscribe;

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const DashboardLoading());
    try {
      final summary = await _repository.getSummary();
      if (!isClosed) emit(DashboardLoaded(summary));
    } on AppException catch (e) {
      if (!isClosed) emit(DashboardError(e.message));
    } catch (_) {
      if (!isClosed) {
        emit(const DashboardError('Failed to load dashboard data.'));
      }
    }
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
