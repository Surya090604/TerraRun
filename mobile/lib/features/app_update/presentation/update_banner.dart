import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../application/app_update_controller.dart';
import '../application/app_update_state.dart';
import '../domain/entities/app_release.dart';

/// Drop this into any screen (Home, by default) — it renders nothing unless
/// an update is actually available, so it's safe to include unconditionally.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateControllerProvider);

    return switch (state) {
      AppUpdateAvailable(:final release) => _Banner(release: release),
      _ => const SizedBox.shrink(),
    };
  }
}

class _Banner extends ConsumerWidget {
  const _Banner({required this.release});

  final AppRelease release;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.system_update_alt_rounded, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Update available', style: AppTypography.dark.label),
                Text(
                  'Version ${release.version} is ready to install.',
                  style: AppTypography.dark.caption.copyWith(color: AppColors.textSecondaryDark),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => ref.read(appUpdateControllerProvider.notifier).dismiss(release.version),
            child: const Text('Later'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => launchUrl(Uri.parse(release.apkDownloadUrl), mode: LaunchMode.externalApplication),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
