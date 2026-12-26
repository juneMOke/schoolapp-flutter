import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_name_order.dart';

import '../hr_personnel_builders.dart';

/// Le même ordre que le serveur, sinon le PDF ne suit plus l'écran.
void main() {
  List<String> sorted(List<(String, String?)> names) {
    final members = [
      for (final (i, (last, middle)) in names.indexed)
        agent('a$i', lastName: last, middleName: middle),
    ]..sort(HrNameOrder.compare);
    return [for (final member in members) member.lastName];
  }

  test('un accent décomposé se range comme sa lettre nue', () {
    expect(sorted([('ELOKO', 'BAMBA'), ('E\u0301LOKO', 'ALOMA')]), [
      'E\u0301LOKO',
      'ELOKO',
    ]);
  });

  test('une lettre hors Latin-1 se range avec sa lettre nue', () {
    expect(sorted([('MWAMBA', null), ('MŬKENDI', null), ('MBUYI', null)]), [
      'MBUYI',
      'MŬKENDI',
      'MWAMBA',
    ]);
  });
}
