import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_builder.dart';

void main() {
  // Vu dans la vraie application : le serveur n'envoie pas `catalogLevelCode`.
  for (final (code, catalog, expected) in [
    ('CTEB7', null, 'CTEB7'),
    ('M3', null, 'M3'),
    ('HG-SCI-1', null, 'HG-SCI-1'),
    ('G1-dfdb', null, null),
    ('G1-1234', null, null),
    ('', null, null),
    ('G1-dfdb', 'P1', 'P1'),
  ]) {
    test('code $code, catalogue $catalog : $expected', () {
      expect(
        ClassesBoardBuilder.catalogCodeOf((
          id: 'l',
          name: 'Niveau',
          code: code,
          catalogCode: catalog,
          cycleId: 'c',
          cycleName: 'Cycle',
          cycleCode: 'C',
        )),
        expected,
      );
    });
  }
}
