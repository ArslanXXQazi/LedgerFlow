import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/api_config.dart';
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
    final isOwner = user?.isOwner ?? false;

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Profile & Settings')),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsResetSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('All business data cleared from server.'),
                backgroundColor: AppColors.success,
              ),
            );
          } else if (state is SettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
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
                        isHeading: true,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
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
                'SERVER CONNECTION',
                fontWeight: FontWeight.w500,
                letterSpacing: 0.8,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      'Connected Backend API',
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 4),
                    CustomText.caption(ApiConfig.baseUrl),
                    const SizedBox(height: 2),
                    const CustomText.caption(
                      'All modules are connected live to your Node.js + Express backend (no dummy data).',
                    ),
                  ],
                ),
              ),
              if (isOwner) ...[
                const SizedBox(height: AppSpacing.xl),
                const CustomText.caption(
                  'OWNER DATA CONTROLS',
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.8,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        'Clear Business Data',
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 4),
                      const CustomText.caption(
                        'Deletes all products, customers, orders, payments, and audit logs on the server. User accounts and onboarding remain intact.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomButton.outlined(
                        text: 'Clear Business Data',
                        isLoading: isResetting,
                        foregroundColor: AppColors.warning,
                        borderColor: AppColors.warning,
                        prefixIcon: const Icon(
                          Icons.delete_sweep_outlined,
                          size: 18,
                        ),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Clear All Business Data?',
                            message:
                                'This permanently clears products, customers, orders, payments, and logs from the backend storage.',
                            confirmLabel: 'Clear Now',
                            isDestructive: true,
                          );
                          if (ok) await cubit.clearBusinessData();
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              CustomButton(
                text: 'Sign Out',
                backgroundColor: AppColors.error,
                prefixIcon: const Icon(Icons.logout_rounded, size: 18),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Sign Out?',
                    message: 'Your session token will be revoked on the server.',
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
