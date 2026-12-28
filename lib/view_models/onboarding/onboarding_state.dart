import 'package:equatable/equatable.dart';

import '../../models/onboarding_model.dart';

enum OnboardingStatus { initial, loading, loaded, error }

class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.slides = const [],
    this.currentPage = 0,
    this.isCompleted = false,
    this.errorMessage,
  });

  final OnboardingStatus status;
  final List<OnboardingModel> slides;
  final int currentPage;
  final bool isCompleted;
  final String? errorMessage;

  int get totalPages => slides.length;
  bool get isLastPage => slides.isNotEmpty && currentPage >= slides.length - 1;

  OnboardingState copyWith({
    OnboardingStatus? status,
    List<OnboardingModel>? slides,
    int? currentPage,
    bool? isCompleted,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      slides: slides ?? this.slides,
      currentPage: currentPage ?? this.currentPage,
      isCompleted: isCompleted ?? this.isCompleted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        slides,
        currentPage,
        isCompleted,
        errorMessage,
      ];
}
