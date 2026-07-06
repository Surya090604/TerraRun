/// 4pt-based spacing scale. Every `EdgeInsets`/`SizedBox`/`gap` in the app
/// should reference these constants — no magic numbers in widget code.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Standard screen edge padding.
  static const double screenPadding = lg;

  /// Standard corner radius for cards/buttons/sheets.
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 20;
  static const double radiusFull = 999;
}
