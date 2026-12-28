import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../features/auth/view_models/auth_cubit.dart';
import '../../view_models/splash/splash_cubit.dart';
import '../../view_models/splash/splash_state.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state.status != SplashStatus.completed) return;

        switch (state.destination) {
          case SplashDestination.mainShell:
            if (state.authenticatedUser != null) {
              context
                  .read<AuthCubit>()
                  .setAuthenticatedUser(state.authenticatedUser!);
            }
            Navigator.of(context).pushReplacementNamed(AppRoutes.mainShell);
          case SplashDestination.signIn:
            Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
          case SplashDestination.onboarding:
            Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 64,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const CustomText.heading(
                AppStrings.appName,
                fontSize: 32,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
              const SizedBox(height: 8),
              CustomText.subtitle(
                AppStrings.splashTagline,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(height: 40),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
