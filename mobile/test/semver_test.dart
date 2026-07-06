import 'package:flutter_test/flutter_test.dart';
import 'package:terrarun/core/utils/semver.dart';

void main() {
  group('Semver.parse', () {
    test('parses a plain MAJOR.MINOR.PATCH string', () {
      final v = Semver.parse('1.2.3');
      expect(v, const Semver(1, 2, 3));
    });

    test('parses a "v"-prefixed tag', () {
      final v = Semver.parse('v0.1.0');
      expect(v, const Semver(0, 1, 0));
    });

    test('throws FormatException on malformed input', () {
      expect(() => Semver.parse('not-a-version'), throwsFormatException);
      expect(() => Semver.parse('1.2'), throwsFormatException);
      expect(() => Semver.parse('1.2.3.4'), throwsFormatException);
    });
  });

  group('Semver comparison', () {
    test('isNewerThan compares major first', () {
      expect(const Semver(2, 0, 0).isNewerThan(const Semver(1, 9, 9)), isTrue);
      expect(const Semver(1, 9, 9).isNewerThan(const Semver(2, 0, 0)), isFalse);
    });

    test('isNewerThan compares minor when major is equal', () {
      expect(const Semver(1, 2, 0).isNewerThan(const Semver(1, 1, 9)), isTrue);
    });

    test('isNewerThan compares patch when major and minor are equal', () {
      expect(const Semver(1, 1, 2).isNewerThan(const Semver(1, 1, 1)), isTrue);
    });

    test('equal versions are not "newer"', () {
      expect(const Semver(1, 0, 0).isNewerThan(const Semver(1, 0, 0)), isFalse);
    });
  });
}
