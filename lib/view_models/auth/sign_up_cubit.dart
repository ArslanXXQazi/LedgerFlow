import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../features/auth/repositories/api_auth_repository.dart';
import '../../features/auth/repositories/auth_repository.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit({AuthRepository? repository})
      : _repository = repository ?? ApiAuthRepository(),
        super(const SignUpState());

  final AuthRepository _repository;

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void toggleConfirmPasswordVisibility() {
    emit(
      state.copyWith(isConfirmPasswordVisible: !state.isConfirmPasswordVisible),
    );
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    if (trimmedName.isEmpty ||
        trimmedEmail.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'Please fill in all fields.',
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'Passwords do not match.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SignUpStatus.loading, clearError: true));
    try {
      final user = await _repository.signUp(
        fullName: trimmedName,
        email: trimmedEmail,
        password: password,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignUpStatus.success,
            user: user,
            clearError: true,
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignUpStatus.failure,
            errorMessage: e.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignUpStatus.failure,
            errorMessage: 'Unable to create account. Please try again.',
          ),
        );
      }
    }
  }
}
