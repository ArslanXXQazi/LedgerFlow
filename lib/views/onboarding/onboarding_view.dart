import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../view_models/onboarding/onboarding_cubit.dart';
import '../../view_models/onboarding/onboarding_state.dart';
import 'widgets/onboarding_page_content.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.isCompleted != current.isCompleted ||
          previous.currentPage != current.currentPage,
      listener: (context, state) {
        if (state.isCompleted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
          return;
        }
        if (_pageController.hasClients &&
            _pageController.page?.round() != state.currentPage) {
          _pageController.animateToPage(
            state.currentPage,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();

        return Scaffold(
          body: SafeArea(
            child: switch (state.status) {
              OnboardingStatus.initial || OnboardingStatus.loading =>
                const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.primary),
                      SizedBox(height: AppSpacing.lg),
                      CustomText.subtitle('Loading onboarding from API...'),
                    ],
                  ),
                ),
              OnboardingStatus.error => Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ErrorStateView(
                          title: 'Could not reach server',
                          message: state.errorMessage ??
                              'Unable to fetch onboarding slides.',
                          onRetry: cubit.loadSlides,
                        ),
                      ),
                      CustomButton.text(
                        text: 'Continue to Sign In',
                        onPressed: cubit.skipOnboarding,
                      ),
                    ],
                  ),
                ),
              OnboardingStatus.loaded => Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: CustomButton.text(
                          text: state.isLastPage ? '' : AppStrings.skip,
                          foregroundColor: AppColors.textSecondary,
                          isDisabled: state.isLastPage,
                          onPressed: cubit.skipOnboarding,
                        ),
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: state.slides.length,
                        onPageChanged: cubit.onPageChanged,
                        itemBuilder: (_, index) => OnboardingPageContent(
                          item: state.slides[index],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              state.totalPages,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: state.currentPage == index ? 28 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: state.currentPage == index
                                      ? AppColors.primary
                                      : AppColors.border,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          CustomButton(
                            text: state.isLastPage
                                ? AppStrings.getStarted
                                : AppStrings.next,
                            onPressed: cubit.nextPage,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            },
          ),
        );
      },
    );
  }
}
