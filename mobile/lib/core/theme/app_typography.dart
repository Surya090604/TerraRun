import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

/// A single modern type scale built on Inter — screens must use these named
/// styles (`AppTypography.of(context).headline`, etc.) rather than ad hoc
/// `TextStyle(...)` literals, so type sizing/weight stays consistent.
class AppTypography {
  const AppTypography._({required this.color});

  final Color color;

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  TextStyle get displayLarge =>
      _style(fontSize: 40, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.5, height: 1.1);

  TextStyle get displayMedium =>
      _style(fontSize: 32, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.4, height: 1.15);

  TextStyle get headline =>
      _style(fontSize: 24, fontWeight: FontWeight.w600, color: color, letterSpacing: -0.2, height: 1.2);

  TextStyle get title => _style(fontSize: 18, fontWeight: FontWeight.w600, color: color, height: 1.3);

  TextStyle get bodyLarge => _style(fontSize: 16, fontWeight: FontWeight.w400, color: color, height: 1.4);

  TextStyle get body => _style(fontSize: 14, fontWeight: FontWeight.w400, color: color, height: 1.4);

  TextStyle get label =>
      _style(fontSize: 13, fontWeight: FontWeight.w500, color: color, letterSpacing: 0.2, height: 1.3);

  TextStyle get caption =>
      _style(fontSize: 12, fontWeight: FontWeight.w400, color: color, letterSpacing: 0.1, height: 1.3);

  TextStyle get statNumber =>
      _style(fontSize: 28, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.5, height: 1.0);

  static const AppTypography dark = AppTypography._(color: Color(0xFFFFFFFF));
  static const AppTypography light = AppTypography._(color: Color(0xFF14171A));
}
