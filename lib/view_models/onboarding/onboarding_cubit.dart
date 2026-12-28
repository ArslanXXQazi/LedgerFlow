import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/local_storage_service.dart';
import '../../features/onboarding/repositories/onboarding_repository.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({OnboardingRepository? repository})
      : _repository = repository ?? ApiOnboardingRepository(),
        super(const OnboardingState());

  final OnboardingRepository _repository;

  Future<void> loadSlides() async {
    emit(
      state.copyWith(
        status: OnboardingStatus.loading,
        clearError: true,
        currentPage: 0,
      ),
    );
    try {
      final slides = await _repository.getOnboardingSlides();
      if (isClosed) return;
      if (slides.isEmpty) {
        emit(
          state.copyWith(
            status: OnboardingStatus.error,
            errorMessage: 'No onboarding slides returned by the server.',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: OnboardingStatus.loaded,
          slides: slides,
          currentPage: 0,
          clearError: true,
        ),
      );
    } on AppException catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: OnboardingStatus.error,
            errorMessage: e.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: OnboardingStatus.error,
            errorMessage: 'Failed to load onboarding slides.',
          ),
        );
      }
    }
  }

  void onPageChanged(int index) {
    if (index >= 0 && index < state.totalPages) {
      emit(state.copyWith(currentPage: index));
    }
  }

  void nextPage() {
    if (state.slides.isEmpty) {
      completeOnboarding();
      return;
    }
    if (state.isLastPage) {
      completeOnboarding();
    } else {
      emit(state.copyWith(currentPage: state.currentPage + 1));
    }
  }

  void skipOnboarding() {
    completeOnboarding();
  }

  Future<void> completeOnboarding() async {
    await LocalStorageService.instance.setOnboardingSeen();
    if (!isClosed) emit(state.copyWith(isCompleted: true));
  }
}
