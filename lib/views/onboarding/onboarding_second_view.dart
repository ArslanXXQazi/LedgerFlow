import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../models/onboarding_model.dart';
import 'widgets/onboarding_page_content.dart';

class OnboardingSecondView extends StatelessWidget {
  const OnboardingSecondView({super.key});

  static const _item = OnboardingModel(
    title: AppStrings.onboardingTwoTitle,
    subtitle: AppStrings.onboardingTwoSubtitle,
    icon: Icons.insights_rounded,
  );

  @override
  Widget build(BuildContext context) {
    return const OnboardingPageContent(item: _item);
  }
}
