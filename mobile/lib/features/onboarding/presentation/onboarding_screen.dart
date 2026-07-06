import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../application/onboarding_controller.dart';

class _OnboardingSlide {
  const _OnboardingSlide({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;
}

const _slides = [
  _OnboardingSlide(
    icon: Icons.directions_run_rounded,
    title: 'Every run counts',
    description: 'Your GPS route during a run is the mechanic — no extra steps, just run.',
  ),
  _OnboardingSlide(
    icon: Icons.hexagon_outlined,
    title: 'Capture territory',
    description: 'Run through a hex cell enough and it becomes yours. Neighbors can take it back.',
  ),
  _OnboardingSlide(
    icon: Icons.shield_outlined,
    title: 'Defend what\'s yours',
    description: 'Owned territory shows on the live map in blue. Enemy territory shows in red.',
  ),
  _OnboardingSlide(
    icon: Icons.trending_up_rounded,
    title: 'Level up',
    description: 'Distance and captures earn XP. Keep your streak alive to climb faster.',
  ),
];

class OnboardingScreen extends HookConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageController = usePageController();
    final currentPage = useState(0);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: TextButton(
                  onPressed: () => ref.read(onboardingControllerProvider.notifier).completeOnboarding(),
                  child: Text('Skip', style: AppTypography.dark.label.copyWith(color: AppColors.textSecondaryDark)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => currentPage.value = index,
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.darkSurfaceElevated,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                            border: Border.all(color: AppColors.darkBorder),
                          ),
                          child: Icon(slide.icon, size: 56, color: AppColors.primary),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(slide.title, style: AppTypography.dark.headline, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          slide.description,
                          style: AppTypography.dark.body.copyWith(color: AppColors.textSecondaryDark),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: currentPage.value == index ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: currentPage.value == index ? AppColors.primary : AppColors.darkBorder,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (currentPage.value == _slides.length - 1) {
                      ref.read(onboardingControllerProvider.notifier).completeOnboarding();
                    } else {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(currentPage.value == _slides.length - 1 ? 'Get started' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
