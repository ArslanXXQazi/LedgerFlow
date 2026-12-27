import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../view_models/settings_cubit.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Profile & Settings')),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsResetSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Demo data reset to initial seed state.'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();
          final isResetting = state is SettingsResetting;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primaryLight,
                      child: CustomText(
                        user?.fullName.isNotEmpty == true
                            ? user!.fullName[0].toUpperCase()
                            : 'U',
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText.title(
                            user?.fullName ?? 'Guest',
                            fontSize: 17,
                          ),
                          CustomText.caption(user?.email ?? ''),
                          if (user?.phone.isNotEmpty == true)
                            CustomText.caption(user!.phone),
                          const SizedBox(height: 6),
                          if (user != null) StatusBadge.role(user.role.value),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const CustomText.caption(
                'DEMO & TESTING CONTROLS',
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.error,
                  title: const CustomText(
                    'Simulate Network Error',
                    fontWeight: FontWeight.w600,
                  ),
                  subtitle: const CustomText.caption(
                    'When ON, all mock API requests fail so you can test Error states and Retry buttons.',
                  ),
                  value: state.simulateNetworkError,
                  onChanged: cubit.toggleSimulateNetworkError,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      'Reset Demo Data',
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 4),
                    const CustomText.caption(
                      'Restore all 12 products, 6 customers, 10 orders, payments, stock movements, and audit logs to defaults.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomButton.outlined(
                      text: 'Reset Demo Data',
                      isLoading: isResetting,
                      foregroundColor: AppColors.warning,
                      borderColor: AppColors.warning,
                      prefixIcon: const Icon(Icons.restart_alt_rounded, size: 18),
                      onPressed: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Reset Demo Data?',
                          message:
                              'All changes made in this session will be reverted to initial seed data.',
                          confirmLabel: 'Reset Now',
                          isDestructive: true,
                        );
                        if (ok) await cubit.resetDemoData();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText('About LedgerFlow', fontWeight: FontWeight.w600),
                    SizedBox(height: 4),
                    CustomText.caption(
                      'Version 1.0.0 (Dummy Frontend • API-Ready Repository Architecture)',
                    ),
                    SizedBox(height: 2),
                    CustomText.caption(
                      'All repositories use in-memory MockDatabase with JSON serialization ready for Dio / Express backend swap.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              CustomButton(
                text: 'Sign Out',
                backgroundColor: AppColors.error,
                prefixIcon: const Icon(Icons.logout_rounded, size: 18),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Sign Out?',
                    message: 'You will return to the Sign In screen.',
                    confirmLabel: 'Sign Out',
                    isDestructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  await context.read<AuthCubit>().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.signIn,
                      (_) => false,
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
