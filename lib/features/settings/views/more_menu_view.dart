import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';

class MoreMenuView extends StatelessWidget {
  const MoreMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().currentUser;
    final isOwner = user?.isOwner ?? false;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        title: const CustomText.title('More'),
      ),
      body: ListView(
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
            'OPERATIONS',
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
          ),
          const SizedBox(height: AppSpacing.sm),
          _MenuTile(
            icon: Icons.payments_outlined,
            iconColor: AppColors.success,
            iconBg: AppColors.successLight,
            title: 'Payments',
            subtitle: 'View cash, bank, Easypaisa & JazzCash receipts',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.payments),
          ),
          if (isOwner) ...[
            const SizedBox(height: AppSpacing.xl),
            const CustomText.caption(
              'OWNER CONTROLS',
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
            ),
            const SizedBox(height: AppSpacing.sm),
            _MenuTile(
              icon: Icons.badge_outlined,
              iconColor: AppColors.info,
              iconBg: AppColors.infoLight,
              title: 'Staff Management',
              subtitle: 'Add staff accounts and control access status',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.staff),
            ),
            _MenuTile(
              icon: Icons.bar_chart_rounded,
              iconColor: AppColors.primary,
              iconBg: AppColors.primaryLight,
              title: 'Sales Reports',
              subtitle: 'Revenue, collections, top items & categories',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.reports),
            ),
            _MenuTile(
              icon: Icons.history_rounded,
              iconColor: AppColors.purple,
              iconBg: AppColors.purpleLight,
              title: 'Audit Logs',
              subtitle: 'Review price changes, cancellations & stock edits',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.auditLogs),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          const CustomText.caption(
            'PREFERENCES',
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
          ),
          const SizedBox(height: AppSpacing.sm),
          _MenuTile(
            icon: Icons.settings_outlined,
            iconColor: AppColors.textPrimary,
            iconBg: AppColors.surfaceMuted,
            title: 'Profile & Settings',
            subtitle: 'Simulate network errors, reset demo data & sign out',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(title, fontWeight: FontWeight.w500, fontSize: 14.5),
                const SizedBox(height: 2),
                CustomText.caption(subtitle),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
