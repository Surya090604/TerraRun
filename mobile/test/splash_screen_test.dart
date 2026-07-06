import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terrarun/core/utils/result.dart';
import 'package:terrarun/features/auth/application/auth_controller.dart';
import 'package:terrarun/features/auth/domain/entities/app_user.dart';
import 'package:terrarun/features/auth/domain/repositories/auth_repository.dart';
import 'package:terrarun/features/splash/presentation/splash_screen.dart';

/// A hand-written fake — no database, no Firebase, no HTTP — standing in
/// for AuthRepository so SplashScreen can be widget-tested in isolation.
/// This is exactly the payoff of depending on the abstract AuthRepository
/// interface rather than AuthRepositoryImpl directly.
class _FakeAuthRepository implements AuthRepository {
  @override
  Future<bool> hasPersistedSession() async => false;

  @override
  Future<Result<AppUser>> restoreSession() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> fetchCurrentUser() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> signIn(AuthSignInMethod method) async => throw UnimplementedError();

  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}

void main() {
  testWidgets('SplashScreen renders branding while a session check is in flight', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository()),
        ],
        child: const MaterialApp(home: SplashScreen()),
      ),
    );

    expect(find.text('TerraRun'), findsOneWidget);
    expect(find.text('Run. Capture. Conquer.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
