import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'custom_button.dart';
import 'custom_text.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: CustomText.title(title),
      content: CustomText.subtitle(message),
      actions: [
        CustomButton.text(
          text: cancelLabel,
          foregroundColor: AppColors.textSecondary,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        CustomButton(
          text: confirmLabel,
          isFullWidth: false,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          backgroundColor:
              isDestructive ? AppColors.error : AppColors.primary,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}
