import 'package:equatable/equatable.dart';

import '../../features/auth/models/user_model.dart';

enum SignInStatus { initial, loading, success, failure }

class SignInState extends Equatable {
  const SignInState({
    this.status = SignInStatus.initial,
    this.isPasswordVisible = false,
    this.errorMessage,
    this.user,
  });

  final SignInStatus status;
  final bool isPasswordVisible;
  final String? errorMessage;
  final UserModel? user;

  SignInState copyWith({
    SignInStatus? status,
    bool? isPasswordVisible,
    String? errorMessage,
    UserModel? user,
    bool clearError = false,
  }) {
    return SignInState(
      status: status ?? this.status,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [status, isPasswordVisible, errorMessage, user];
}
