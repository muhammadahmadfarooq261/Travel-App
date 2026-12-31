import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/auth_controller.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/primary_button.dart';
import 'widgets/onboarding_slideshow.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const String _imagePath = 'assets/Untitled.jpg';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Column(
        children: [
          // Top image (fills the whole area, no stretching)
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
              child: const SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: OnboardingSlideshow(fallbackAsset: _imagePath),
              ),
            ),
          ),

          // Text + button
          Expanded(
            flex: 4,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Column(
                  children: [
                    const Spacer(),
                    FadeSlideIn(
                      index: 1,
                      child: Text(
                      AppStrings.onboardingTitle,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(fontSize: 34),
                    ),
                    ),
                    const SizedBox(height: 10),
                    FadeSlideIn(
                      index: 2,
                      child: Text(
                        AppStrings.onboardingSubtitle,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 15),
                      ),
                    ),
                    const Spacer(),
                    FadeSlideIn(
                      index: 3,
                      child: PrimaryButton(
                        label: AppStrings.getStarted,
                        onPressed: () async {
                          await AuthController.instance.markOnboardingSeen();
                          if (!context.mounted) return;
                          Navigator.pushReplacementNamed(context, AppRoutes.login);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
