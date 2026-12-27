import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../models/onboarding_model.dart';
import 'widgets/onboarding_page_content.dart';

class OnboardingFirstView extends StatelessWidget {
  const OnboardingFirstView({super.key});

  static const _item = OnboardingModel(
    title: AppStrings.onboardingOneTitle,
    subtitle: AppStrings.onboardingOneSubtitle,
    icon: Icons.receipt_long_rounded,
  );

  @override
  Widget build(BuildContext context) {
    return const OnboardingPageContent(item: _item);
  }
}
