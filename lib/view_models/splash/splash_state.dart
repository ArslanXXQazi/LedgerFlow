import 'package:equatable/equatable.dart';

import '../../features/auth/models/user_model.dart';

enum SplashStatus { initial, loading, completed }

enum SplashDestination { onboarding, signIn, mainShell }

class SplashState extends Equatable {
  const SplashState({
    this.status = SplashStatus.initial,
    this.destination = SplashDestination.onboarding,
    this.authenticatedUser,
  });

  final SplashStatus status;
  final SplashDestination destination;
  final UserModel? authenticatedUser;

  SplashState copyWith({
    SplashStatus? status,
    SplashDestination? destination,
    UserModel? authenticatedUser,
  }) {
    return SplashState(
      status: status ?? this.status,
      destination: destination ?? this.destination,
      authenticatedUser: authenticatedUser ?? this.authenticatedUser,
    );
  }

  @override
  List<Object?> get props => [status, destination, authenticatedUser];
}
