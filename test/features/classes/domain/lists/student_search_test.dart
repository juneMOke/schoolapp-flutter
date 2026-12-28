import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_age.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';

import '../../lists_builders.dart';

void main() {
  final judith = student(
    's1',
    last: 'ÉLONGA',
    surname: 'NŒLLA',
    first: 'Gloria',
    matricule: 'ET-26-24994',
    guardian: guardianBanza,
  );

  bool finds(String text, {bool withPhone = true}) =>
      StudentSearch.matches(judith, text, withPhone: withPhone);

  test('nom, post-nom, prénom et matricule, sans accents ni majuscules', () {
    expect(finds('elonga'), isTrue);
    expect(finds('NOELLA'), isTrue);
    expect(finds('gloria élonga'), isTrue);
    expect(finds('26-24994'), isTrue);
    expect(finds('ngoie'), isFalse);
  });

  test('téléphone : au pays, à l’international, avec espaces', () {
    expect(finds('0896558'), isTrue);
    expect(finds('+243 89 655'), isTrue);
    expect(finds('8945'), isTrue);
    expect(finds('89'), isFalse, reason: 'deux chiffres : trop court');
  });

  test('sans droit, le téléphone n’est pas un critère', () {
    expect(finds('0896558', withPhone: false), isFalse);
  });

  test('surlignage : la place d’origine, accents et ligatures compris', () {
    expect(StudentSearch.highlights('BANZA KABEYA', 'kabe'), [(6, 10)]);
    expect(StudentSearch.highlights('ÉLONGA NŒLLA', 'elo noel'), [
      (0, 3),
      (7, 10),
    ]);
    expect(StudentSearch.highlights('BANZA', 'zz'), isEmpty);
    expect(StudentSearch.highlights('BANZA', ''), isEmpty);
  });

  test('dans l’école : placés et sans classe, par nom', () {
    final hits = StudentSearch.inSchool(schoolBoard(), 'da', withPhone: true);
    expect(hits.map((h) => h.student.id), ['u1', 'u2']);
    expect(hits.first.classroom, isNull);
    expect(hits.first.level.name, '1ère primaire');
    expect(
      StudentSearch.inSchool(schoolBoard(), ' ', withPhone: true),
      isEmpty,
    );
  });

  test('âge révolu au jour dit, moyenne des âges connus', () {
    final today = DateTime(2026, 12, 27);
    expect(StudentAge.at(DateTime(2020, 12, 27), today), 6);
    expect(StudentAge.at(DateTime(2020, 12, 28), today), 5);
    expect(StudentAge.at(null, today), isNull);
    expect(StudentAge.at(DateTime(2027), today), isNull);
    expect(StudentAge.mean([DateTime(2020), DateTime(2019), null], today), 6.5);
    expect(StudentAge.mean([null], today), isNull);
  });
}
