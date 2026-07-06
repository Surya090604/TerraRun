import 'package:flutter/widgets.dart';

/// TerraRun's color tokens. Never use raw `Color(0xFF...)` literals in a
/// screen or widget — everything references these so a palette change is a
/// one-file edit. Dark is the primary/default theme; light values are the
/// dark-appropriate inverses, not simply "Material light defaults".
abstract final class AppColors {
  // --- Dark theme (default) ---
  static const Color darkBackground = Color(0xFF0B0D10);
  static const Color darkSurface = Color(0xFF15181C);
  static const Color darkSurfaceElevated = Color(0xFF1D2126);
  static const Color darkBorder = Color(0xFF2A2F36);

  // --- Light theme ---
  static const Color lightBackground = Color(0xFFF7F7F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE3E5E8);

  // --- Brand / action ---
  static const Color primary = Color(0xFFFF5A1F); // orange — run/capture actions
  static const Color primaryMuted = Color(0xFFB33F16);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // --- Territory ---
  static const Color territoryOwned = Color(0xFF3B82F6); // blue — your territory
  static const Color territoryEnemy = Color(0xFFEF4444); // red — enemy territory
  static const Color territoryNeutral = Color(0xFF6B7280); // neutral gray

  // --- Text (dark theme) ---
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFA0A6AE);
  static const Color textTertiaryDark = Color(0xFF6B7280);

  // --- Text (light theme) ---
  static const Color textPrimaryLight = Color(0xFF14171A);
  static const Color textSecondaryLight = Color(0xFF565D66);
  static const Color textTertiaryLight = Color(0xFF8A909A);

  // --- Semantic ---
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // --- Neutral scale (chrome, dividers, disabled states) ---
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray900 = Color(0xFF111827);
}
