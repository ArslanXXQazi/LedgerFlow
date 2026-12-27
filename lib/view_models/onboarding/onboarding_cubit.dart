import 'package:flutter_bloc/flutter_bloc.dart';

import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({int totalPages = 3})
      : super(OnboardingState(totalPages: totalPages));

  void onPageChanged(int index) {
    if (index >= 0 && index < state.totalPages) {
      emit(state.copyWith(currentPage: index));
    }
  }

  void nextPage() {
    if (state.isLastPage) {
      completeOnboarding();
    } else {
      emit(state.copyWith(currentPage: state.currentPage + 1));
    }
  }

  void skipOnboarding() {
    completeOnboarding();
  }

  void completeOnboarding() {
    emit(state.copyWith(isCompleted: true));
  }
}
