import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/report_summary_model.dart';
import '../repositories/report_repository.dart';

sealed class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

final class ReportsInitial extends ReportsState {
  const ReportsInitial();
}

final class ReportsLoading extends ReportsState {
  const ReportsLoading();
}

final class ReportsLoaded extends ReportsState {
  const ReportsLoaded({
    required this.summary,
    required this.range,
  });

  final ReportSummaryModel summary;
  final String range;

  @override
  List<Object?> get props => [summary, range];
}

final class ReportsError extends ReportsState {
  const ReportsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({ReportRepository? repository})
      : _repository = repository ?? MockReportRepository(),
        super(const ReportsInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.reports},
      () => load(silent: true),
    );
  }

  final ReportRepository _repository;
  late final void Function() _unsubscribe;

  String range = 'This Month';

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const ReportsLoading());
    try {
      final summary = await _repository.getSummary(range: range);
      if (!isClosed) emit(ReportsLoaded(summary: summary, range: range));
    } on AppException catch (e) {
      if (!isClosed) emit(ReportsError(e.message));
    } catch (_) {
      if (!isClosed) emit(const ReportsError('Failed to load reports.'));
    }
  }

  void setRange(String value) {
    range = value;
    load();
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
