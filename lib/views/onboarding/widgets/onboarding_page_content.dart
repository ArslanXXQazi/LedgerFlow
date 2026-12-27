import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../../models/onboarding_model.dart';

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({
    super.key,
    required this.item,
  });

  final OnboardingModel item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              size: 84,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 40),
          CustomText.heading(
            item.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          CustomText.subtitle(
            item.subtitle,
            fontSize: 16,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
