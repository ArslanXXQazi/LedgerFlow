import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/local_storage_service.dart';
import '../../features/auth/repositories/api_auth_repository.dart';
import '../../features/auth/services/auth_session_store.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    ApiAuthRepository? authRepository,
    AuthSessionStore? sessionStore,
    LocalStorageService? storage,
  })  : _authRepository = authRepository ?? ApiAuthRepository(),
        _sessionStore = sessionStore ?? AuthSessionStore.instance,
        _storage = storage ?? LocalStorageService.instance,
        super(const SplashState());

  final ApiAuthRepository _authRepository;
  final AuthSessionStore _sessionStore;
  final LocalStorageService _storage;

  Future<void> initializeApp() async {
    emit(state.copyWith(status: SplashStatus.loading));

    final delayFuture = Future<void>.delayed(const Duration(milliseconds: 1200));
    SplashDestination destination = SplashDestination.onboarding;
    var resolvedUser = _sessionStore.user;

    if (_sessionStore.hasSession) {
      final verified = await _authRepository.fetchCurrentProfile();
      if (verified != null) {
        resolvedUser = verified;
        destination = SplashDestination.mainShell;
      } else {
        resolvedUser = null;
        destination = SplashDestination.signIn;
      }
    } else if (_storage.hasSeenOnboarding) {
      destination = SplashDestination.signIn;
    } else {
      destination = SplashDestination.onboarding;
    }

    await delayFuture;
    if (!isClosed) {
      emit(
        SplashState(
          status: SplashStatus.completed,
          destination: destination,
          authenticatedUser: resolvedUser,
        ),
      );
    }
  }
}
