import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import 'custom_button.dart';
import 'custom_text.dart';

/// Clean pulsing skeleton placeholder list for loading states.
class LoadingShimmerList extends StatefulWidget {
  const LoadingShimmerList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 84,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  @override
  State<LoadingShimmerList> createState() => _LoadingShimmerListState();
}

class _LoadingShimmerListState extends State<LoadingShimmerList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.45 + (_controller.value * 0.45);
        return ListView.separated(
          padding: widget.padding,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: widget.itemCount,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, __) => Container(
            height: widget.itemHeight,
            decoration: BoxDecoration(
              color: AppColors.border.withValues(alpha: alpha),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
          ),
        );
      },
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.xl),
            CustomText.title(title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            CustomText.subtitle(subtitle, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              CustomButton(
                text: actionLabel,
                isFullWidth: false,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Something went wrong',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: const BoxDecoration(
                color: AppColors.errorLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 44,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            CustomText.title(title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            CustomText.subtitle(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xl),
            CustomButton(
              text: 'Retry',
              isFullWidth: false,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
              prefixIcon: const Icon(Icons.refresh_rounded, size: 18),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
