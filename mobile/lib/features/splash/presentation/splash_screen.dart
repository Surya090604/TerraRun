import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Shown for the brief window while `AuthController` checks for a persisted
/// session. Navigation away from here is entirely driven by
/// `core/router/app_router.dart`'s redirect — this widget never navigates
/// itself.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: const Icon(Icons.map_outlined, color: AppColors.onPrimary, size: 48),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('TerraRun', style: AppTypography.dark.displayMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Run. Capture. Conquer.',
              style: AppTypography.dark.body.copyWith(color: AppColors.textSecondaryDark),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
