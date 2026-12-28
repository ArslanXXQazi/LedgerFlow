import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../auth/models/user_model.dart';
import '../repositories/staff_repository.dart';

sealed class StaffState extends Equatable {
  const StaffState();

  @override
  List<Object?> get props => [];
}

final class StaffInitial extends StaffState {
  const StaffInitial();
}

final class StaffLoading extends StaffState {
  const StaffLoading();
}

final class StaffLoaded extends StaffState {
  const StaffLoaded({
    required this.members,
    this.isSubmitting = false,
    this.actionMessage,
    this.actionError,
  });

  final List<UserModel> members;
  final bool isSubmitting;
  final String? actionMessage;
  final String? actionError;

  StaffLoaded copyWith({
    List<UserModel>? members,
    bool? isSubmitting,
    String? actionMessage,
    String? actionError,
    bool clearFeedback = false,
  }) =>
      StaffLoaded(
        members: members ?? this.members,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        actionMessage:
            clearFeedback ? null : (actionMessage ?? this.actionMessage),
        actionError: clearFeedback ? null : (actionError ?? this.actionError),
      );

  @override
  List<Object?> get props =>
      [members, isSubmitting, actionMessage, actionError];
}

final class StaffError extends StaffState {
  const StaffError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StaffCubit extends Cubit<StaffState> {
  StaffCubit({StaffRepository? repository})
      : _repository = repository ?? ApiStaffRepository(),
        super(const StaffInitial()) {
    _unsubscribe = DataSyncBus.instance.subscribe(
      {SyncEvent.staff},
      () => load(silent: true),
    );
  }

  final StaffRepository _repository;
  late final void Function() _unsubscribe;

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const StaffLoading());
    try {
      final members = await _repository.getStaff();
      if (!isClosed) emit(StaffLoaded(members: members));
    } on AppException catch (e) {
      if (!isClosed) emit(StaffError(e.message));
    } catch (_) {
      if (!isClosed) emit(const StaffError('Failed to load staff list.'));
    }
  }

  Future<bool> addStaff({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final current = state;
    if (current is! StaffLoaded) return false;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _repository.createStaff(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      final members = await _repository.getStaff();
      if (!isClosed) {
        emit(
          StaffLoaded(
            members: members,
            actionMessage: 'Staff member added successfully.',
          ),
        );
      }
      return true;
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
      return false;
    }
  }

  Future<void> toggleStatus(String userId) async {
    final current = state;
    if (current is! StaffLoaded) return;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final updated = await _repository.toggleStaffStatus(userId: userId);
      final members = await _repository.getStaff();
      if (!isClosed) {
        emit(
          StaffLoaded(
            members: members,
            actionMessage:
                '${updated.fullName} is now ${updated.isActive ? 'active' : 'deactivated'}.',
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(current.copyWith(isSubmitting: false, actionError: e.message));
      }
    }
  }

  Future<void> deleteStaff(String userId) async {
    final current = state;
    if (current is! StaffLoaded) return;
    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _repository.deleteStaff(userId: userId);
      final members = await _repository.getStaff();
      if (!isClosed) {
        emit(
          StaffLoaded(
            members: members,
            actionMessage: 'Staff member deleted.',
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
