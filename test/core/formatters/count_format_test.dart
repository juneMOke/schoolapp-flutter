import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';

void main() {
  test('les milliers se séparent par l’espace insécable', () {
    expect(formatCount(0), '0');
    expect(formatCount(468), '468');
    expect(formatCount(1500), '1 500');
    expect(formatCount(1234567), '1 234 567');
  });

  test('arrondi à l’unité, signe gardé', () {
    expect(formatCount(422.6), '423');
    expect(formatCount(-1500), '-1 500');
  });
}
