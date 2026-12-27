import 'package:flutter_bloc/flutter_bloc.dart';

import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashState());

  Future<void> initializeApp() async {
    emit(state.copyWith(status: SplashStatus.loading));
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!isClosed) {
      emit(state.copyWith(status: SplashStatus.completed));
    }
  }
}
