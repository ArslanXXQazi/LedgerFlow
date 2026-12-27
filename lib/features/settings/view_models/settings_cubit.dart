import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/settings_repository.dart';

sealed class SettingsState extends Equatable {
  const SettingsState({required this.simulateNetworkError});

  final bool simulateNetworkError;

  @override
  List<Object?> get props => [simulateNetworkError];
}

final class SettingsReady extends SettingsState {
  const SettingsReady({required super.simulateNetworkError});
}

final class SettingsResetting extends SettingsState {
  const SettingsResetting({required super.simulateNetworkError});
}

final class SettingsResetSuccess extends SettingsState {
  const SettingsResetSuccess({required super.simulateNetworkError});
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({SettingsRepository? repository})
      : _repository = repository ?? SettingsRepository(),
        super(
          SettingsReady(
            simulateNetworkError:
                (repository ?? SettingsRepository()).simulateNetworkError,
          ),
        );

  final SettingsRepository _repository;

  void toggleSimulateNetworkError(bool enabled) {
    _repository.setSimulateNetworkError(enabled);
    emit(SettingsReady(simulateNetworkError: enabled));
  }

  Future<void> resetDemoData() async {
    emit(SettingsResetting(simulateNetworkError: state.simulateNetworkError));
    await _repository.resetDemoData();
    if (!isClosed) {
      emit(const SettingsResetSuccess(simulateNetworkError: false));
      emit(const SettingsReady(simulateNetworkError: false));
    }
  }
}
