import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_compare.dart';

void main() {
  test('le numéro du tuteur se lit par groupes dans la comparaison', () {
    expect(
      assistantGuardianLine('ILUNGA NSIMBA JOSEPH · +243823594368'),
      'ILUNGA NSIMBA JOSEPH · +243 82 359 4368',
    );
    expect(assistantGuardianLine('ILUNGA NSIMBA'), 'ILUNGA NSIMBA');
    expect(assistantGuardianLine(null), '—');
  });
}
