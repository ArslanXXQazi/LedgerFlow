import 'package:flutter_bloc/flutter_bloc.dart';

import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit() : super(const SignUpState());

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
    // TODO: Replace with actual authentication repository call.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!isClosed) {
      emit(state.copyWith(status: SignUpStatus.success));
    }
  }
}
