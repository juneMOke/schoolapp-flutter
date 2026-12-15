import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';

ToProcess _t({
  int withoutGuardian = 21,
  int incomplete = 46,
  int deactivated = 13,
  ReenrollmentDue? reenrollment,
  ArrearsDue? arrears,
}) => ToProcess(
  withoutGuardian: withoutGuardian,
  incompleteDossiers: incomplete,
  missing: const [(gap: DossierGap.guardian, count: 21)],
  deactivated: deactivated,
  reenrollment: reenrollment,
  arrears: arrears,
);

ReenrollmentDue _due({int days = 10, bool passed = false, int pending = 64}) =>
    ReenrollmentDue(
      previousAcademicYearName: '2025-2026',
      pending: pending,
      notReenrolled: passed ? pending : 0,
      deadline: '2026-09-15',
      daysToDeadline: days,
      deadlinePassed: passed,
    );

final _arrears = ArrearsDue(
  students: 43,
  totals: MoneyBag.from(const Money(588000, 'USD')),
);

List<InsTdbPointKind> _kinds(List<InsTdbPoint> p) => [
  for (final x in p) x.kind,
];

void main() {
  test('l’ordre de la capture, quelle que soit la couleur (R4)', () {
    final points = insTdbPoints(
      _t(reenrollment: _due(days: 30), arrears: _arrears),
      drafts: 10,
    );
    expect(_kinds(points), [
      InsTdbPointKind.noGuardian,
      InsTdbPointKind.reenrollment,
      InsTdbPointKind.incomplete,
      InsTdbPointKind.drafts,
      InsTdbPointKind.arrears,
      InsTdbPointKind.deactivated,
    ]);
    expect(points.map((p) => p.urgency), [
      InsTdbUrgency.red,
      InsTdbUrgency.ocre,
      InsTdbUrgency.ocre,
      InsTdbUrgency.ocre,
      InsTdbUrgency.blue,
      InsTdbUrgency.blue,
    ]);
  });

  test('à 10 jours ou moins, la réinscription rougit et pulse (A9)', () {
    final at10 = insTdbPoints(_t(reenrollment: _due(days: 10)), drafts: 0)[1];
    expect(at10.urgency, InsTdbUrgency.red);
    expect(at10.pulses, isTrue);
    final at11 = insTdbPoints(_t(reenrollment: _due(days: 11)), drafts: 0)[1];
    expect(at11.urgency, InsTdbUrgency.ocre);
    expect(at11.pulses, isFalse);
  });

  test('passage effectué : le point disparaît', () {
    final points = insTdbPoints(
      _t(reenrollment: _due(days: -1, passed: true)),
      drafts: 0,
    );
    expect(_kinds(points), isNot(contains(InsTdbPointKind.reenrollment)));
  });

  test('aucune catégorie à 0 (A6), pas d’arriérés sans le serveur (§6)', () {
    final points = insTdbPoints(
      _t(withoutGuardian: 0, incomplete: 0, deactivated: 0),
      drafts: 0,
    );
    expect(points, isEmpty);
  });

  test('chaque point mène où il faut (I2)', () {
    final points = insTdbPoints(
      _t(reenrollment: _due(), arrears: _arrears),
      drafts: 1,
    );
    final byKind = {for (final p in points) p.kind: p.target};
    expect(
      byKind[InsTdbPointKind.noGuardian],
      const InsTdbListTarget(FirstEnrollmentList.withoutGuardian),
    );
    expect(
      byKind[InsTdbPointKind.incomplete],
      const InsTdbListTarget(FirstEnrollmentList.incomplete),
    );
    expect(
      byKind[InsTdbPointKind.deactivated],
      const InsTdbListTarget(FirstEnrollmentList.deactivated),
    );
    expect(
      (byKind[InsTdbPointKind.arrears]! as InsTdbStudentsTarget).filter.arrears,
      DirectoryArrears.withArrears,
    );
    expect(
      byKind[InsTdbPointKind.reenrollment],
      isA<InsTdbReenrollmentTarget>(),
    );
    expect(
      byKind[InsTdbPointKind.drafts],
      const InsTdbListTarget(FirstEnrollmentList.drafts),
    );
  });

  group('avenant U8 — la cible suit la source « Ancien élève »', () {
    const gap = InsTdbListTarget(
      FirstEnrollmentList.incomplete,
      missing: DossierGap.address,
    );

    test('CHECKBOX : Première inscription, sur la même liste', () {
      expect(gap.resolve(checkbox: true), gap);
      expect(
        gap.query,
        const FirstEnrollmentQuery(
          list: FirstEnrollmentList.incomplete,
          missing: DossierGap.address,
        ),
      );
    });

    test('module : l’onglet Élèves, filtré sur le même état', () {
      final students = gap.resolve(checkbox: false) as InsTdbStudentsTarget;
      expect(students.filter.dossier, DirectoryDossier.incomplete);
      expect(students.filter.missing, DossierGap.address);
      final noGuardian =
          const InsTdbListTarget(
                FirstEnrollmentList.withoutGuardian,
              ).resolve(checkbox: false)
              as InsTdbStudentsTarget;
      expect(noGuardian.filter.guardian, DirectoryGuardian.withoutGuardian);
    });

    test('les brouillons n’existent que dans Première inscription', () {
      const drafts = InsTdbListTarget(FirstEnrollmentList.drafts);
      expect(drafts.resolve(checkbox: false), drafts);
    });
  });
}
