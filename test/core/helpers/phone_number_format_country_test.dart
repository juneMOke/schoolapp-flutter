import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';

void main() {
  group('PhoneCountry.ofE164', () {
    test('reconnaît chaque pays proposé', () {
      expect(PhoneCountry.ofE164('+243816939060'), PhoneCountry.congoDrc);
      expect(
        PhoneCountry.ofE164('+242061234567'),
        PhoneCountry.congoBrazzaville,
      );
      expect(PhoneCountry.ofE164('+32470123456'), PhoneCountry.belgium);
      expect(PhoneCountry.ofE164('+33612345678'), PhoneCountry.france);
    });

    test('rien pour une valeur nationale, vide ou d\'un pays non proposé', () {
      expect(PhoneCountry.ofE164('0816939060'), isNull);
      expect(PhoneCountry.ofE164(''), isNull);
      expect(PhoneCountry.ofE164('+15551234567'), isNull);
    });
  });

  group('trunkPrefix', () {
    test('Brazzaville garde son 0, Kinshasa le retire', () {
      expect(
        PhoneNumberFormat.nationalPartOf(
          '+242061234567',
          country: PhoneCountry.congoBrazzaville,
        ),
        '061234567',
      );
      expect(PhoneNumberFormat.nationalPartOf('0816939060'), '816939060');
    });

    test('+242 et +243 aux mêmes neuf derniers chiffres restent distincts', () {
      expect(
        PhoneNumberFormat.sameNumber('+242816939060', '+243816939060'),
        isFalse,
      );
    });
  });

  group('isCompleteE164', () {
    test('longueur exacte du pays proposé', () {
      expect(PhoneNumberFormat.isCompleteE164('+243816939060'), isTrue);
      expect(PhoneNumberFormat.isCompleteE164('+24381693906'), isFalse);
      expect(PhoneNumberFormat.isCompleteE164('+242061234567'), isTrue);
    });

    test('un 08… national est lu comme +243 8…', () {
      expect(PhoneNumberFormat.isCompleteE164('0816939060'), isTrue);
    });

    test('Autre pays : 8 à 15 chiffres', () {
      expect(PhoneNumberFormat.isCompleteE164('+15551234567'), isTrue);
      expect(PhoneNumberFormat.isCompleteE164('+1555123'), isFalse);
      expect(PhoneNumberFormat.isCompleteE164('+1234567890123456'), isFalse);
    });

    test('vide : incomplet', () {
      expect(PhoneNumberFormat.isCompleteE164(''), isFalse);
    });
  });
}
