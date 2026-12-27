import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../features/auth/view_models/auth_cubit.dart';
import '../../view_models/auth/sign_in_cubit.dart';
import '../../view_models/auth/sign_in_state.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<SignInCubit>().signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, state) {
        if (state.status == SignInStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state.status == SignInStatus.success && state.user != null) {
          context.read<AuthCubit>().setAuthenticatedUser(state.user!);
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.mainShell,
            (_) => false,
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<SignInCubit>();
        final isLoading = state.status == SignInStatus.loading;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 32,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const CustomText.heading(
                      AppStrings.signInTitle,
                      fontSize: 28,
                    ),
                    const SizedBox(height: 8),
                    const CustomText.subtitle(
                      AppStrings.signInSubtitle,
                    ),
                    const SizedBox(height: 32),
                    CustomTextFormField(
                      controller: _emailController,
                      labelText: AppStrings.email,
                      prefixIcon: const Icon(Icons.email_outlined),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!value.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextFormField(
                      controller: _passwordController,
                      labelText: AppStrings.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      obscureText: !state.isPasswordVisible,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _onSubmit(),
                      suffixIcon: IconButton(
                        onPressed: cubit.togglePasswordVisibility,
                        icon: Icon(
                          state.isPasswordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    CustomButton(
                      text: AppStrings.signIn,
                      isLoading: isLoading,
                      onPressed: _onSubmit,
                    ),
                    const SizedBox(height: 20),
                    const CustomText.caption(
                      'Quick Demo Login:',
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          avatar: const Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 16,
                            color: AppColors.primaryDark,
                          ),
                          backgroundColor: AppColors.primaryLight,
                          label: const Text('Use Owner Demo'),
                          labelStyle: const TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () {
                            _emailController.text = 'owner@ledgerflow.app';
                            _passwordController.text = '123456';
                          },
                        ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.badge_outlined,
                            size: 16,
                            color: AppColors.info,
                          ),
                          backgroundColor: AppColors.infoLight,
                          label: const Text('Use Staff Demo'),
                          labelStyle: const TextStyle(
                            color: AppColors.info,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () {
                            _emailController.text = 'staff@ledgerflow.app';
                            _passwordController.text = '123456';
                          },
                        ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.block_outlined,
                            size: 16,
                            color: AppColors.error,
                          ),
                          backgroundColor: AppColors.errorLight,
                          label: const Text('Inactive Demo'),
                          labelStyle: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () {
                            _emailController.text = 'inactive@ledgerflow.app';
                            _passwordController.text = '123456';
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CustomText.body(
                          AppStrings.noAccount,
                          color: AppColors.textSecondary,
                        ),
                        CustomButton.text(
                          text: AppStrings.signUp,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          onPressed: () {
                            Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.signUp);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
