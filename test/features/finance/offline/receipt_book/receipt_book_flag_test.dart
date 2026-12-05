import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/referential_pull_models.dart';

/// FAC-01 — le drapeau du carnet descend avec l'école ; absent, il est faux.
void main() {
  test('lu sur l école', () {
    expect(
      RefSchoolDto.fromJson({
        'id': 's',
        'name': 'École',
        'receiptBookNumbering': true,
      }).receiptBookNumbering,
      isTrue,
    );
  });

  test('absent ou nul : carnet désactivé', () {
    expect(
      RefSchoolDto.fromJson({'id': 's', 'name': 'École'}).receiptBookNumbering,
      isFalse,
    );
    expect(
      RefSchoolDto.fromJson({
        'id': 's',
        'name': 'École',
        'receiptBookNumbering': null,
      }).receiptBookNumbering,
      isFalse,
    );
  });
}
