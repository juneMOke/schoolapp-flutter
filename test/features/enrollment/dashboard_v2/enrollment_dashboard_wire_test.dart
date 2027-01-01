import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_rhythm_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

import 'enrollment_dashboard_v2_fixtures.dart';

RowCounts _sum(Iterable<RowCounts> rows) => rows.fold(
  RowCounts.zero,
  (a, r) => RowCounts(
    girls: a.girls + r.girls,
    boys: a.boys + r.boys,
    total: a.total + r.total,
    newStudents: a.newStudents + r.newStudents,
    formerStudents: a.formerStudents + r.formerStudents,
    incomplete: a.incomplete + r.incomplete,
    withoutGuardian: a.withoutGuardian + r.withoutGuardian,
    arrears: r.arrears == null ? a.arrears : (a.arrears ?? 0) + r.arrears!,
  ),
);

void main() {
  group('vue d’ensemble (§2)', () {
    test('le bandeau et « À traiter » se lisent tels que servis', () {
      final o = EnrollmentOverviewWire.fromJson(overviewJson());
      expect(o.academicYearId, 'ay-26');
      expect(o.formerStudentSource, FormerStudentSource.reenrollmentModule);
      expect(o.situationAt, DateTime.utc(2026, 9, 5, 14, 12, 9));
      expect(o.headcount.total, 203);
      expect(o.headcount.completePercent, 88);
      expect(o.toProcess.missing.map((m) => m.gap), [
        DossierGap.guardian,
        DossierGap.address,
        DossierGap.previousYear,
        DossierGap.firstName,
      ]);
      expect(o.toProcess.reenrollment!.daysToDeadline, 10);
      expect(o.toProcess.arrears!.students, 7);
      // Jamais additionnés entre devises ; dans l'ordre de `MoneyBag`, le
      // même sur tous les écrans de l'application.
      expect(o.toProcess.arrears!.totals.entries, const [
        Money(125000000, 'CDF'),
        Money(588000, 'USD'),
      ]);
      expect(o.fromCache, isFalse);
    });

    test('A2 : classes + non affectés = école = effectif du bandeau', () {
      final o = EnrollmentOverviewWire.fromJson(overviewJson());
      final classes = [
        for (final c in o.classes.cycles) ...c.classes.map((r) => r.counts),
        o.classes.unassigned!,
      ];
      expect(_sum(classes), o.classes.school);
      expect(o.classes.school.total, o.headcount.total);
      for (final cycle in o.classes.cycles) {
        expect(_sum(cycle.classes.map((r) => r.counts)), cycle.totals);
      }
    });

    test('l’échelle des barres miroir est la plus grande moitié', () {
      final o = EnrollmentOverviewWire.fromJson(overviewJson());
      expect(o.classes.mirrorScaleMax, 49);
      expect(o.classes.classCount, 3);
    });

    test('sans arriérés disponibles : ni point, ni colonne', () {
      final o = EnrollmentOverviewWire.fromJson(
        overviewJson(arrearsAvailable: false),
      );
      expect(o.arrearsAvailable, isFalse);
      expect(o.toProcess.arrears, isNull);
      expect(o.classes.school.arrears, isNull);
    });

    test('un nombre servi malgré `arrearsAvailable` faux reste caché', () {
      final json = overviewJson(arrearsAvailable: false);
      (json['classes'] as Map)['school'] = rowCounts(98, 105, 65, 25, 15, 7);
      (json['toProcess'] as Map)['arrears'] = {'students': 7};
      final o = EnrollmentOverviewWire.fromJson(json);
      expect(o.classes.school.arrears, isNull);
      expect(o.toProcess.arrears, isNull);
    });

    test('un motif inconnu est ignoré, pas un écran d’erreur', () {
      final json = overviewJson();
      ((json['toProcess'] as Map)['missing'] as List).add({
        'code': 'PHOTO',
        'count': 3,
      });
      expect(
        EnrollmentOverviewWire.fromJson(json).toProcess.missing,
        hasLength(4),
      );
    });

    test('une réponse sans effectif lève : pas de tableau à zéro', () {
      final json = overviewJson()..remove('headcount');
      expect(
        () => EnrollmentOverviewWire.fromJson(json),
        throwsFormatException,
      );
    });
  });

  group('rythme (§3)', () {
    test('la semaine de la maquette : barres, courbe, tranche en cours', () {
      final r = EnrollmentRhythmWire.rhythmFromJson(rhythmWeekJson());
      expect(r.period, RhythmPeriodKind.week);
      expect(r.granularity, RhythmGranularity.day);
      expect(r.buckets.map((b) => b.enrolled.total), [11, 4, 6, 8, 15, 13]);
      expect(r.buckets.map((b) => b.headcountAtEnd), [
        422,
        426,
        432,
        440,
        455,
        468,
      ]);
      expect(r.currentIndex, 5);
      expect(r.totals.total, 57);
      expect(r.isEmpty, isFalse);
      expect(r.studentsQuery, {
        'period': 'custom',
        'from': '2026-08-31',
        'to': '2026-09-05',
      });
    });

    test('les dernières inscriptions : heure connue ou non', () {
      final r = EnrollmentRhythmWire.rhythmFromJson(rhythmWeekJson());
      expect(r.latest.first.isNew, isTrue);
      expect(r.latest.first.recordedAt, DateTime.utc(2026, 9, 5, 13, 40));
      expect(r.latest.last.isNew, isFalse);
      expect(r.latest.last.recordedAt, isNull);
    });

    test('aujourd’hui : les sans-heure se lisent hors de l’axe', () {
      final json = rhythmWeekJson()
        ..['period'] = 'today'
        ..['granularity'] = 'HOUR'
        ..['unknownHour'] = {'newStudents': 2, 'formerStudents': 1};
      final r = EnrollmentRhythmWire.rhythmFromJson(json);
      expect(r.granularity, RhythmGranularity.hour);
      expect(r.unknownHour!.total, 3);
    });

    test('la période demandée part telle que le contrat la nomme', () {
      expect(RhythmPeriod.today.toQuery(), {'period': 'today'});
      expect(
        const RhythmPeriod.custom(
          from: '2026-09-01',
          to: '2026-09-30',
        ).toQuery(),
        {'period': 'custom', 'from': '2026-09-01', 'to': '2026-09-30'},
      );
    });
  });

  group('réinscription (§5)', () {
    test('A8 : les quatre états font les attendus, partout', () {
      final r = EnrollmentRhythmWire.reenrollmentFromJson(reenrollmentJson());
      expect(r.counts.isBalanced, isTrue);
      expect(r.classes.every((c) => c.counts.isBalanced), isTrue);
      expect(r.ratePercent, 75);
      expect(r.classes.first.targetLevelLabel, '2ème primaire');
      expect(r.classes.last.targetLevelLabel, isNull);
      expect(r.counts.toChase(deadlinePassed: false), 30);
      expect(r.counts.toChase(deadlinePassed: true), 0);
    });

    test('« À relancer » porte le niveau visé et le tuteur', () {
      final p = EnrollmentRhythmWire.pendingFromJson(pendingJson());
      final row = p.rows.single;
      expect(row.targetLevelLabel, '2ème primaire');
      expect(row.guardianName, 'KASONGO Jean');
      expect(row.guardianPhone, '+243810000009');
      expect(row.arrears!.entries, const [Money(4500, 'USD')]);
      expect(p.totalElements, 1);
    });
  });
}
