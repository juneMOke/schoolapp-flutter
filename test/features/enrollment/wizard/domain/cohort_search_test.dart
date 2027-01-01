import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_search_result.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/cohort_search.dart';

ReenrollmentCandidate _c(
  String id,
  String last,
  String first, {
  String? surname,
  String matricule = 'GO-25-0001',
  String? reenrolled,
}) => ReenrollmentCandidate(
  studentId: id,
  matriculationNumber: matricule,
  firstName: first,
  lastName: last,
  surname: surname,
  gender: 'MALE',
  dateOfBirth: '2013-02-18',
  reenrolledEnrollmentId: reenrolled,
);

void main() {
  final pool = [
    _c('a', 'ILUNGA', 'Patrick', surname: 'TSHIALA', matricule: 'GO-25-0676'),
    _c('b', 'ILUNGA', 'Emmanuel', surname: 'KANKU', matricule: 'GO-24-0948'),
    _c('c', 'MBUYI', 'Benoît', matricule: 'GO-25-0112'),
  ];

  test('R8 : un mot du nom, sans accents ni casse', () {
    expect(CohortSearch.filter(pool, 'ilunga').map((c) => c.studentId), [
      'a',
      'b',
    ]);
    expect(CohortSearch.filter(pool, 'benoit').single.studentId, 'c');
    expect(CohortSearch.filter(pool, 'kanku ilu').single.studentId, 'b');
  });

  test('R8 : le matricule, même en partie', () {
    expect(CohortSearch.filter(pool, '0676').single.studentId, 'a');
    const annual = ReenrollmentCandidate(
      studentId: 'd',
      matriculationNumber: 'GO-2025-000700',
      annualMatriculationNumber: 'GO-P5-000700',
      firstName: 'Ruth',
      lastName: 'MOKE',
      gender: 'FEMALE',
      dateOfBirth: '2015-01-01',
    );
    for (final q in ['go-p5-0007', '2025-000700']) {
      expect(CohortSearch.filter([annual], q), [annual]);
    }
  });

  test('moins de deux lettres : rien', () {
    expect(CohortSearch.filter(pool, 'i'), isEmpty);
  });

  test('déjà réinscrit ou brouillon en cours : jamais proposé', () {
    final open = CohortSearch.open(
      ReenrollmentSearchResult(
        candidates: [
          ...pool,
          _c('d', 'KASA', 'Joël', reenrolled: 'eX'),
        ],
        localDossiers: const [],
      ),
      draftStudentId: 'c',
    );
    expect(open.map((c) => c.studentId), ['a', 'b']);
  });

  test('contrat §4b : issue → année réussie', () {
    expect(CohortSearch.validatedOf('PROMOTED'), isTrue);
    expect(CohortSearch.validatedOf('REPEATING'), isFalse);
    expect(CohortSearch.validatedOf('ADJOURNED'), isNull);
    expect(CohortSearch.validatedOf(null), isNull);
  });

  test('l année d avant', () {
    expect(CohortSearch.previousYearName('2026-2027'), '2025-2026');
    expect(CohortSearch.previousYearName(null), isNull);
  });
}
