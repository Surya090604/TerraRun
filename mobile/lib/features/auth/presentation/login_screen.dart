import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../application/auth_controller.dart';
import '../application/auth_state.dart';
import '../domain/repositories/auth_repository.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final isSigningIn = authState is AuthSigningIn;

    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next case AuthError(:final message)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message), backgroundColor: AppColors.error));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              const Spacer(flex: 3),
              Text('Claim your city.', style: AppTypography.dark.displayMedium, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Sign in to start capturing territory.',
                style: AppTypography.dark.body.copyWith(color: AppColors.textSecondaryDark),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 2),
              _SignInButton(
                label: 'Continue with Google',
                icon: Icons.g_mobiledata_rounded,
                isLoading: isSigningIn,
                onPressed: () => ref.read(authControllerProvider.notifier).signIn(AuthSignInMethod.google),
              ),
              if (Platform.isIOS) ...[
                const SizedBox(height: AppSpacing.md),
                _SignInButton(
                  label: 'Continue with Apple',
                  icon: Icons.apple_rounded,
                  isLoading: isSigningIn,
                  isPrimary: false,
                  onPressed: () => ref.read(authControllerProvider.notifier).signIn(AuthSignInMethod.apple),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                'By continuing you agree to TerraRun\'s Terms and Privacy Policy.',
                style: AppTypography.dark.caption.copyWith(color: AppColors.textTertiaryDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  const _SignInButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.isLoading,
    this.isPrimary = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onPrimary),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Text(label),
            ],
          );

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: isPrimary
          ? ElevatedButton(onPressed: isLoading ? null : onPressed, child: child)
          : OutlinedButton(onPressed: isLoading ? null : onPressed, child: child),
    );
  }
}
