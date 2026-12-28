import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/models/user_model.dart';

class StaffCard extends StatelessWidget {
  const StaffCard({
    super.key,
    required this.member,
    required this.isCurrentUser,
    required this.isSubmitting,
    required this.onToggleStatus,
    this.onDelete,
  });

  final UserModel member;
  final bool isCurrentUser;
  final bool isSubmitting;
  final VoidCallback onToggleStatus;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      color: member.isActive ? AppColors.surface : AppColors.surfaceMuted,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: member.isActive
                ? AppColors.primaryLight
                : AppColors.border,
            child: CustomText(
              member.fullName.isNotEmpty
                  ? member.fullName[0].toUpperCase()
                  : 'U',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: member.isActive
                  ? AppColors.primaryDark
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: CustomText(
                        member.fullName,
                        fontWeight: FontWeight.w500,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusBadge.role(member.role.value),
                  ],
                ),
                const SizedBox(height: 2),
                CustomText.caption(member.email),
                if (member.phone.isNotEmpty)
                  CustomText.caption(member.phone),
              ],
            ),
          ),
          if (!isCurrentUser) ...[
            Switch(
              value: member.isActive,
              activeThumbColor: AppColors.primary,
              onChanged: isSubmitting ? null : (_) => onToggleStatus(),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Delete Staff',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
                onPressed: isSubmitting ? null : onDelete,
              ),
          ] else
            const StatusBadge(
              label: 'You',
              backgroundColor: AppColors.successLight,
              textColor: AppColors.success,
            ),
        ],
      ),
    );
  }
}
