import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../features/auth/repositories/api_auth_repository.dart';
import '../../features/auth/repositories/auth_repository.dart';
import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit({AuthRepository? repository})
      : _repository = repository ?? ApiAuthRepository(),
        super(const SignInState());

  final AuthRepository _repository;

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      emit(
        state.copyWith(
          status: SignInStatus.failure,
          errorMessage: 'Please enter both email and password.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SignInStatus.loading, clearError: true));
    try {
      final user = await _repository.login(
        email: trimmedEmail,
        password: password,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignInStatus.success,
            user: user,
            clearError: true,
          ),
        );
      }
    } on AppException catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignInStatus.failure,
            errorMessage: e.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignInStatus.failure,
            errorMessage: 'Unable to sign in. Please try again.',
          ),
        );
      }
    }
  }
}
