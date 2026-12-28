import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../repositories/settings_repository.dart';

sealed class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

final class SettingsReady extends SettingsState {
  const SettingsReady();
}

final class SettingsResetting extends SettingsState {
  const SettingsResetting();
}

final class SettingsResetSuccess extends SettingsState {
  const SettingsResetSuccess();
}

final class SettingsError extends SettingsState {
  const SettingsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({SettingsRepository? repository})
      : _repository = repository ?? SettingsRepository(),
        super(const SettingsReady());

  final SettingsRepository _repository;

  Future<void> clearBusinessData() async {
    emit(const SettingsResetting());
    try {
      await _repository.clearBusinessData();
      if (!isClosed) {
        emit(const SettingsResetSuccess());
        emit(const SettingsReady());
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(SettingsError(e.message));
        emit(const SettingsReady());
      }
    } catch (_) {
      if (!isClosed) {
        emit(const SettingsError('Failed to clear business data.'));
        emit(const SettingsReady());
      }
    }
  }
}
