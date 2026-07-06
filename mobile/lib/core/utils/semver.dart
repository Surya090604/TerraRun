/// Minimal semantic-version comparison — just enough for "is X newer than Y"
/// on plain `MAJOR.MINOR.PATCH` strings (optionally prefixed with "v"). Not
/// a full semver implementation (no pre-release/build-metadata precedence
/// rules) since that's all TerraRun's own tags ever use; reach for the
/// `pub_semver` package instead if that ever changes.
class Semver implements Comparable<Semver> {
  const Semver(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// Parses "1.2.3" or "v1.2.3". Throws [FormatException] on anything else —
  /// deliberately strict, since a malformed version being silently treated
  /// as "0.0.0" could make every real version look like an update.
  factory Semver.parse(String raw) {
    final stripped = raw.startsWith('v') ? raw.substring(1) : raw;
    final parts = stripped.split('.');
    if (parts.length != 3) {
      throw FormatException('Not a MAJOR.MINOR.PATCH version string: "$raw"');
    }
    try {
      return Semver(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    } on FormatException {
      throw FormatException('Not a MAJOR.MINOR.PATCH version string: "$raw"');
    }
  }

  bool isNewerThan(Semver other) => compareTo(other) > 0;

  @override
  int compareTo(Semver other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  String toString() => '$major.$minor.$patch';

  @override
  bool operator ==(Object other) =>
      other is Semver && major == other.major && minor == other.minor && patch == other.patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);
}
