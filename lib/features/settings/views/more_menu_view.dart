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
    final fullName = user?.fullName ?? 'Guest';

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        title: const CustomText.title('More'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          // Matching Gradient Profile Header with soft ambient bubbles
          FadeSlideEntrance(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    AppColors.primaryLight.withValues(alpha: 0.55),
                  ],
                ),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: FloatingBubblesBackdrop(
                        color: AppColors.primary,
                        phase: 1.4,
                        compact: false,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF14B8A6), AppColors.primary],
                              ),
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.24),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: CustomText(
                              fullName.isNotEmpty
                                  ? fullName[0].toUpperCase()
                                  : 'U',
                              isHeading: true,
                              fontSize: 21,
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
                                  fontSize: 17,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(height: 1),
                                CustomText.caption(user?.email ?? ''),
                                const SizedBox(height: 6),
                                if (user != null)
                                  StatusBadge.role(user.role.value),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Operations
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 70),
            child: _MenuSection(
              label: 'OPERATIONS',
              items: [
                _MenuItemData(
                  icon: Icons.payments_outlined,
                  iconColor: AppColors.success,
                  iconBg: AppColors.successLight,
                  title: 'Payments',
                  subtitle: 'View cash, bank, Easypaisa & JazzCash receipts',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.payments),
                ),
              ],
            ),
          ),

          if (isOwner) ...[
            const SizedBox(height: AppSpacing.xl),
            FadeSlideEntrance(
              delay: const Duration(milliseconds: 140),
              child: _MenuSection(
                label: 'OWNER CONTROLS',
                items: [
                  _MenuItemData(
                    icon: Icons.badge_outlined,
                    iconColor: AppColors.info,
                    iconBg: AppColors.infoLight,
                    title: 'Staff Management',
                    subtitle: 'Add staff accounts and control access status',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.staff),
                  ),
                  _MenuItemData(
                    icon: Icons.bar_chart_rounded,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primaryLight,
                    title: 'Sales Reports',
                    subtitle: 'Revenue, collections, top items & categories',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.reports),
                  ),
                  _MenuItemData(
                    icon: Icons.history_rounded,
                    iconColor: AppColors.purple,
                    iconBg: AppColors.purpleLight,
                    title: 'Audit Logs',
                    subtitle: 'Review price changes, cancellations & stock edits',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.auditLogs),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 210),
            child: _MenuSection(
              label: 'PREFERENCES',
              items: [
                _MenuItemData(
                  icon: Icons.settings_outlined,
                  iconColor: AppColors.textPrimary,
                  iconBg: AppColors.surfaceMuted,
                  title: 'Profile & Settings',
                  subtitle: 'Server info, clear business data & sign out',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.settings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemData {
  const _MenuItemData({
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
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({
    required this.label,
    required this.items,
  });

  final String label;
  final List<_MenuItemData> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: CustomText.caption(
            label,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.9,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  _MenuTile(data: items[i]),
                  if (i < items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 66,
                      endIndent: AppSpacing.md,
                      color: AppColors.border.withValues(alpha: 0.7),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.data});

  final _MenuItemData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: data.iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, size: 21, color: data.iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      data.title,
                      fontWeight: FontWeight.w500,
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(height: 2),
                    CustomText.caption(data.subtitle),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
