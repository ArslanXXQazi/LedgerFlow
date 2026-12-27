import 'package:flutter_bloc/flutter_bloc.dart';

import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit() : super(const SignInState());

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
    // TODO: Replace with actual authentication repository call.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!isClosed) {
      emit(state.copyWith(status: SignInStatus.success));
    }
  }
}
