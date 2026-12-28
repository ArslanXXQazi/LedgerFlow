import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/custom_text.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.numericValue,
    this.valueBuilder,
    this.bubblePhase = 0,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  /// Optional numeric target for smooth count-up animation on load/refresh.
  final double? numericValue;
  final String Function(double current)? valueBuilder;

  /// Offsets the ambient bubble cycle so neighboring cards drift smoothly.
  final double bubblePhase;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    final tintEnd = Color.lerp(Colors.white, iconBgColor, 0.58)!;
    final borderColor = iconColor.withValues(alpha: 0.16);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, tintEnd],
        ),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            splashColor: iconColor.withValues(alpha: 0.10),
            highlightColor: iconColor.withValues(alpha: 0.05),
            child: Stack(
              children: [
                // Ambient floating bubbles inside card bounds
                Positioned.fill(
                  child: FloatingBubblesBackdrop(
                    color: iconColor,
                    phase: bubblePhase,
                    compact: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: iconColor.withValues(alpha: 0.14),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: iconColor.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(icon, size: 19, color: iconColor),
                          ),
                          const Spacer(),
                          if (onTap != null)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.65),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_outward_rounded,
                                size: 13,
                                color: iconColor.withValues(alpha: 0.72),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _AnimatedValueText(
                            fallbackValue: value,
                            numericValue: numericValue,
                            valueBuilder: valueBuilder,
                          ),
                          const SizedBox(height: 2),
                          CustomText.caption(
                            label,
                            fontSize: 11.8,
                            color: AppColors.textSecondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedValueText extends StatelessWidget {
  const _AnimatedValueText({
    required this.fallbackValue,
    this.numericValue,
    this.valueBuilder,
  });

  final String fallbackValue;
  final double? numericValue;
  final String Function(double current)? valueBuilder;

  @override
  Widget build(BuildContext context) {
    if (numericValue == null || valueBuilder == null) {
      return CustomText(
        fallbackValue,
        isHeading: true,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: numericValue!),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return CustomText(
          valueBuilder!(animated),
          isHeading: true,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: AppColors.textPrimary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

class QuickActionChip extends StatelessWidget {
  const QuickActionChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.accentColor = AppColors.primary,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusFull);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          splashColor: accentColor.withValues(alpha: 0.08),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              6,
              6,
              AppSpacing.md + 2,
              6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.11),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 15,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 8),
                CustomText(
                  label,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textBody,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
