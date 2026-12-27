import 'package:equatable/equatable.dart';

enum SignInStatus { initial, loading, success, failure }

class SignInState extends Equatable {
  const SignInState({
    this.status = SignInStatus.initial,
    this.isPasswordVisible = false,
    this.errorMessage,
  });

  final SignInStatus status;
  final bool isPasswordVisible;
  final String? errorMessage;

  SignInState copyWith({
    SignInStatus? status,
    bool? isPasswordVisible,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SignInState(
      status: status ?? this.status,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, isPasswordVisible, errorMessage];
}
