import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../view_models/staff_cubit.dart';
import '../widgets/add_staff_sheet.dart';
import '../widgets/staff_card.dart';

class StaffListView extends StatelessWidget {
  const StaffListView({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthCubit>().currentUser?.id;

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Staff Management')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_staff',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Staff'),
        onPressed: () async {
          final payload = await showAddStaffSheet(context);
          if (payload != null && context.mounted) {
            await context.read<StaffCubit>().addStaff(
                  fullName: payload.fullName,
                  email: payload.email,
                  phone: payload.phone,
                  password: payload.password,
                );
          }
        },
      ),
      body: BlocConsumer<StaffCubit, StaffState>(
        listener: (context, state) {
          if (state is StaffLoaded) {
            if (state.actionError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.actionError!),
                  backgroundColor: AppColors.error,
                ),
              );
            } else if (state.actionMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.actionMessage!),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          final cubit = context.read<StaffCubit>();

          return switch (state) {
            StaffInitial() || StaffLoading() =>
              const LoadingShimmerList(itemCount: 4, itemHeight: 78),
            StaffError(:final message) => RefreshIndicator(
                onRefresh: () => cubit.load(),
                child: ErrorStateView(
                  title: 'Access Denied / Error',
                  message: message,
                  onRetry: () => cubit.load(),
                ),
              ),
            StaffLoaded(:final members, :final isSubmitting) =>
              RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => cubit.load(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    96,
                  ),
                  itemCount: members.length,
                  itemBuilder: (_, index) {
                    final member = members[index];
                    return StaffCard(
                      member: member,
                      isCurrentUser: member.id == currentUserId,
                      isSubmitting: isSubmitting,
                      onToggleStatus: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: member.isActive
                              ? 'Deactivate Staff?'
                              : 'Activate Staff?',
                          message: member.isActive
                              ? '${member.fullName} will be blocked from signing in until reactivated.'
                              : 'Allow ${member.fullName} to sign in again?',
                          confirmLabel:
                              member.isActive ? 'Deactivate' : 'Activate',
                          isDestructive: member.isActive,
                        );
                        if (ok) await cubit.toggleStatus(member.id);
                      },
                      onDelete: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Delete Staff Account?',
                          message:
                              'Permanently remove ${member.fullName} (${member.email})?',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                        );
                        if (ok) await cubit.deleteStaff(member.id);
                      },
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}
