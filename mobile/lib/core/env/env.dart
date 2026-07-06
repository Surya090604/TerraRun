import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed access to `.env` values. Fails loudly (not with a silent empty
/// string) if a required key is missing — better to crash in dev than ship
/// a build silently pointed at nothing.
abstract final class Env {
  static String get apiBaseUrl => _require('API_BASE_URL');

  /// OpenFreeMap requires no API key at all, so there's deliberately no
  /// `mapTilesToken`-style getter here — see ARCHITECTURE.md section 3.
  /// The map style URL itself is a plain constant in
  /// `features/map/presentation` once that feature exists, not env config,
  /// since it isn't a secret.

  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError(
        'Missing required .env key "$key". Copy mobile/.env.example to '
        'mobile/.env and fill it in — see SETUP.md.',
      );
    }
    return value;
  }
}
