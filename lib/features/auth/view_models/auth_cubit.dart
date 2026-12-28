import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../models/user_model.dart';
import '../repositories/api_auth_repository.dart';
import '../repositories/auth_repository.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({AuthRepository? repository})
      : _repository = repository ?? ApiAuthRepository(),
        super(const AuthInitial());

  final AuthRepository _repository;

  UserModel? get currentUser {
    final s = state;
    return s is AuthAuthenticated ? s.user : _repository.getCurrentUser();
  }

  void restoreSession() {
    final user = _repository.getCurrentUser();
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  void setAuthenticatedUser(UserModel user) {
    emit(AuthAuthenticated(user));
  }

  Future<bool> login({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(email: email, password: password);
      if (!isClosed) emit(AuthAuthenticated(user));
      return true;
    } on AppException catch (e) {
      if (!isClosed) emit(AuthError(e.message));
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(const AuthError('Unable to sign in. Please try again.'));
      }
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (!isClosed) emit(AuthAuthenticated(user));
      return true;
    } on AppException catch (e) {
      if (!isClosed) emit(AuthError(e.message));
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(const AuthError('Unable to create account. Please try again.'));
      }
      return false;
    }
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    try {
      await _repository.logout();
    } finally {
      if (!isClosed) emit(const AuthUnauthenticated());
    }
  }
}
