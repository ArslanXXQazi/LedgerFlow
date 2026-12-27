import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/audit_log_model.dart';
import '../repositories/audit_log_repository.dart';

sealed class AuditLogsState extends Equatable {
  const AuditLogsState();

  @override
  List<Object?> get props => [];
}

final class AuditLogsInitial extends AuditLogsState {
  const AuditLogsInitial();
}

final class AuditLogsLoading extends AuditLogsState {
  const AuditLogsLoading();
}

final class AuditLogsLoaded extends AuditLogsState {
  const AuditLogsLoaded(this.logs);

  final List<AuditLogModel> logs;

  @override
  List<Object?> get props => [logs];
}

final class AuditLogsEmpty extends AuditLogsState {
  const AuditLogsEmpty({required this.hasFilters});

  final bool hasFilters;

  @override
  List<Object?> get props => [hasFilters];
}

final class AuditLogsError extends AuditLogsState {
  const AuditLogsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class AuditLogsCubit extends Cubit<AuditLogsState> {
  AuditLogsCubit({AuditLogRepository? repository})
      : _repository = repository ?? MockAuditLogRepository(),
        super(const AuditLogsInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.auditLogs},
      () => load(silent: true),
    );
  }

  final AuditLogRepository _repository;
  late final void Function() _unsubscribe;

  String entityType = 'All';
  String search = '';

  bool get hasFilters => search.trim().isNotEmpty || entityType != 'All';

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const AuditLogsLoading());
    try {
      final list = await _repository.getAuditLogs(
        entityType: entityType,
        search: search,
      );
      if (isClosed) return;
      if (list.isEmpty) {
        emit(AuditLogsEmpty(hasFilters: hasFilters));
      } else {
        emit(AuditLogsLoaded(list));
      }
    } on AppException catch (e) {
      if (!isClosed) emit(AuditLogsError(e.message));
    } catch (_) {
      if (!isClosed) emit(const AuditLogsError('Failed to load audit logs.'));
    }
  }

  void setEntityType(String value) {
    entityType = value;
    load();
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void clearFilters() {
    entityType = 'All';
    search = '';
    load();
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}
