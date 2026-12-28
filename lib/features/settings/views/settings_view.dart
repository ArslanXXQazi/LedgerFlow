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
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              // Polished Profile Banner Card with ambient bubbles
              FadeSlideEntrance(
                child: _ProfileBannerCard(
                  fullName: user?.fullName ?? 'Guest',
                  email: user?.email ?? '',
                  phone: user?.phone ?? '',
                  role: user?.role.value,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Server Connection Section
              FadeSlideEntrance(
                delay: const Duration(milliseconds: 70),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel('SERVER CONNECTION'),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md + 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.successLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.cloud_done_outlined,
                                  size: 20,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      'Connected Backend API',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.5,
                                    ),
                                    SizedBox(height: 2),
                                    CustomText.caption(
                                      'Live Node.js + Express server',
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successLight,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusFull,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    LivePulseDot(
                                      color: AppColors.success,
                                      size: 7,
                                    ),
                                    SizedBox(width: 4),
                                    CustomText(
                                      'Live',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.success,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm + 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.link_rounded,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomText(
                                    ApiConfig.baseUrl,
                                    fontSize: 12.8,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (isOwner) ...[
                const SizedBox(height: AppSpacing.xl),
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('OWNER DATA CONTROLS'),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md + 2),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white,
                              AppColors.warningLight.withValues(alpha: 0.45),
                            ],
                          ),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.28),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.warning.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.warning
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.delete_sweep_outlined,
                                    size: 20,
                                    color: AppColors.warning,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        'Clear Business Data',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.5,
                                      ),
                                      SizedBox(height: 2),
                                      CustomText.caption(
                                        'Accounts & onboarding stay safe',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm + 4),
                            const CustomText.caption(
                              'Deletes all products, customers, orders, payments, and audit logs on the server. User accounts remain intact.',
                            ),
                            const SizedBox(height: AppSpacing.md),
                            CustomButton.outlined(
                              text: 'Clear Business Data',
                              isLoading: isResetting,
                              foregroundColor: AppColors.warning,
                              borderColor:
                                  AppColors.warning.withValues(alpha: 0.65),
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
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xl),
              // Compact App Info Card
              FadeSlideEntrance(
                delay: const Duration(milliseconds: 200),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md + 2,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          size: 19,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              'LedgerFlow',
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                            CustomText.caption(
                              'Smart Shop Orders & Ledger App',
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                        child: const CustomText.caption(
                          'v1.0.0',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              FadeSlideEntrance(
                delay: const Duration(milliseconds: 250),
                child: CustomButton(
                  text: 'Sign Out',
                  backgroundColor: AppColors.error,
                  prefixIcon: const Icon(Icons.logout_rounded, size: 18),
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Sign Out?',
                      message:
                          'Your session token will be revoked on the server.',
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
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: CustomText.caption(
        text,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.9,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _ProfileBannerCard extends StatelessWidget {
  const _ProfileBannerCard({
    required this.fullName,
    required this.email,
    required this.phone,
    this.role,
  });

  final String fullName;
  final String email;
  final String phone;
  final String? role;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppColors.primaryLight.withValues(alpha: 0.55),
          ],
        ),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            const Positioned.fill(
              child: FloatingBubblesBackdrop(
                color: AppColors.primary,
                phase: 0.8,
                compact: false,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF14B8A6), AppColors.primary],
                      ),
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: CustomText(
                      fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
                      isHeading: true,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText.title(
                          fullName,
                          fontSize: 17.5,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(height: 1),
                        CustomText.caption(email),
                        if (phone.isNotEmpty) CustomText.caption(phone),
                        if (role != null) ...[
                          const SizedBox(height: 7),
                          StatusBadge.role(role!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
