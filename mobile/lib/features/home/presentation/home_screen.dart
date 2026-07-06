import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../app_update/presentation/update_banner.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/application/auth_state.dart';
import '../../auth/domain/entities/app_user.dart';

/// The Home dashboard. Profile/progression stats (level, XP, territory
/// count, streak) come from the authenticated user already held in
/// `AuthController` — no extra network round-trip needed for those. "Latest
/// activity" and "today's distance" are honestly empty until the Run
/// Tracking feature (Phase 2) exists; this screen does not fabricate data.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return switch (authState) {
      AuthAuthenticated(:final user) => _HomeContent(user: user),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary))),
    };
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const UpdateBanner(),
                  _Header(user: user),
                  const SizedBox(height: AppSpacing.xl),
                  _StatsGrid(user: user),
                  const SizedBox(height: AppSpacing.xl),
                  _QuickStartCard(),
                  const SizedBox(height: AppSpacing.xl),
                  _LatestActivitySection(),
                  const SizedBox(height: AppSpacing.xxl),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.darkSurfaceElevated,
          backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
          child: user.avatarUrl == null
              ? Text(
                  user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
                  style: AppTypography.dark.title,
                )
              : null,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back,', style: AppTypography.dark.body.copyWith(color: AppColors.textSecondaryDark)),
              Text(user.displayName, style: AppTypography.dark.title),
            ],
          ),
        ),
        _LevelBadge(level: user.level),
      ],
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Text('Lv. $level', style: AppTypography.dark.label.copyWith(color: AppColors.primary)),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final distanceKm = (user.totalDistanceMeters / 1000).toStringAsFixed(1);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.6,
      children: [
        _StatCard(label: 'Total distance', value: '$distanceKm km', icon: Icons.route_outlined),
        _StatCard(label: 'Territory owned', value: '${user.territoryCount}', icon: Icons.hexagon_outlined, valueColor: AppColors.territoryOwned),
        _StatCard(label: 'Current streak', value: '${user.currentStreakDays}d', icon: Icons.local_fire_department_outlined, valueColor: AppColors.primary),
        _StatCard(label: 'Total runs', value: '${user.totalRuns}', icon: Icons.directions_run_rounded),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, this.valueColor});

  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: AppColors.textSecondaryDark, size: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTypography.dark.statNumber.copyWith(color: valueColor ?? AppColors.textPrimaryDark)),
                Text(label, style: AppTypography.dark.caption.copyWith(color: AppColors.textSecondaryDark)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStartCard extends StatelessWidget {
  const _QuickStartCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          // Run Tracking (Phase 2) isn't implemented yet — see ROADMAP.md.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Run tracking is coming in the next milestone.')),
          );
        },
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text('Start a run', style: AppTypography.dark.title.copyWith(color: AppColors.onPrimary)),
      ),
    );
  }
}

class _LatestActivitySection extends StatelessWidget {
  const _LatestActivitySection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Latest activity', style: AppTypography.dark.title),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Icon(Icons.map_outlined, color: AppColors.textTertiaryDark, size: 32),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'No runs yet',
                  style: AppTypography.dark.body.copyWith(color: AppColors.textSecondaryDark),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your first run will show up here.',
                  style: AppTypography.dark.caption.copyWith(color: AppColors.textTertiaryDark),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
