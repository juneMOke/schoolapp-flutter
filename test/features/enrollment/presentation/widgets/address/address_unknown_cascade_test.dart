import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/address/address_unknown_cascade.dart';

void main() {
  test('« Inconnu(e) » en tête de chaque liste, sans doublon', () {
    expect(AddressUnknownCascade.options(['Lemba', 'UNKNOWN', 'Limete']), [
      'UNKNOWN',
      'Lemba',
      'Limete',
    ]);
  });

  test('sous un niveau inconnu, seule « Inconnu(e) » reste offerte', () {
    expect(AddressUnknownCascade.options(['Lemba'], parent: 'UNKNOWN'), [
      'UNKNOWN',
    ]);
    expect(AddressUnknownCascade.options(['Lemba'], parent: 'Kinshasa'), [
      'UNKNOWN',
      'Lemba',
    ]);
  });

  test('sentinelle reconnue après trim, sans tenir compte de la casse', () {
    expect(AddressUnknown.matches(' unknown '), isTrue);
    expect(AddressUnknown.matches('Lemba'), isFalse);
    expect(AddressUnknown.matches(null), isFalse);
    expect(
      AddressUnknownCascade.anyUnknown(['Kinshasa', null, 'UNKNOWN']),
      isTrue,
    );
  });
}
