import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Lecture de `/enrollment-stats/overview` (contrat §2). Une réponse sans
/// année ni effectif lève une [FormatException] : mieux vaut un écran
/// d'erreur qu'un tableau de bord à zéro.
abstract final class EnrollmentOverviewWire {
  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  static int? _intOrNull(Object? v) => (v as num?)?.toInt();

  static Map<String, dynamic> _map(Object? v, String what) {
    if (v is Map<String, dynamic>) return v;
    throw FormatException('Vue d’ensemble illisible : $what');
  }

  static Map<String, dynamic>? _mapOrNull(Object? v) =>
      v is Map<String, dynamic> ? v : null;

  static List<Map<String, dynamic>> _list(Object? v) => [
    for (final e in (v as List<dynamic>? ?? const []))
      if (e is Map<String, dynamic>) e,
  ];

  static MoneyBag moneyBag(Object? raw) => MoneyBag.of([
    for (final m in _list(raw))
      Money.parse(_int(m['amountInCents']), (m['currency'] as String?) ?? ''),
  ]);

  static EnrollmentOverview fromJson(Object? raw) {
    final j = _map(raw, 'racine');
    final year = _map(j['academicYear'], 'academicYear');
    final arrearsAvailable = (j['arrearsAvailable'] as bool?) ?? false;
    return EnrollmentOverview(
      situationAt: DateTime.parse(j['situationAt'] as String),
      academicYearId: year['id'] as String,
      academicYearName: (year['name'] as String?) ?? '',
      formerStudentSource: FormerStudentSource.fromWire(
        j['formerStudentSource'] as String?,
      ),
      arrearsAvailable: arrearsAvailable,
      headcount: _headcount(_map(j['headcount'], 'headcount')),
      toProcess: _toProcess(
        _map(j['toProcess'], 'toProcess'),
        arrearsAvailable: arrearsAvailable,
      ),
      classes: _classes(_map(j['classes'], 'classes'), arrearsAvailable),
    );
  }

  static OverviewHeadcount _headcount(Map<String, dynamic> h) =>
      OverviewHeadcount(
        total: _int(h['total']),
        addedToday: _int(h['addedToday']),
        addedThisWeek: _int(h['addedThisWeek']),
        girls: _int(h['girls']),
        boys: _int(h['boys']),
        otherGender: _int(h['otherGender']),
        girlsPercent: _int(h['girlsPercent']),
        newStudents: _int(h['newStudents']),
        formerStudents: _int(h['formerStudents']),
        newPercent: _int(h['newPercent']),
        completeDossiers: _int(h['completeDossiers']),
        incompleteDossiers: _int(h['incompleteDossiers']),
        completePercent: _int(h['completePercent']),
        deactivated: _int(h['deactivated']),
      );

  static ToProcess _toProcess(
    Map<String, dynamic> t, {
    required bool arrearsAvailable,
  }) {
    final reenrollment = _mapOrNull(t['reenrollment']);
    final arrears = arrearsAvailable ? _mapOrNull(t['arrears']) : null;
    return ToProcess(
      withoutGuardian: _int(t['withoutGuardian']),
      incompleteDossiers: _int(t['incompleteDossiers']),
      missing: [
        for (final m in _list(t['missing']))
          if (DossierGap.fromWire(m['code'] as String?) case final gap?)
            (gap: gap, count: _int(m['count'])),
      ],
      deactivated: _int(t['deactivated']),
      reenrollment: reenrollment == null
          ? null
          : ReenrollmentDue(
              previousAcademicYearName:
                  (reenrollment['previousAcademicYearName'] as String?) ?? '',
              pending: _int(reenrollment['pending']),
              notReenrolled: _int(reenrollment['notReenrolled']),
              deadline: reenrollment['deadline'] as String?,
              daysToDeadline: _intOrNull(reenrollment['daysToDeadline']),
              deadlinePassed:
                  (reenrollment['deadlinePassed'] as bool?) ?? false,
            ),
      arrears: arrears == null
          ? null
          : ArrearsDue(
              students: _int(arrears['students']),
              totals: moneyBag(arrears['totalsByCurrency']),
            ),
    );
  }

  static RowCounts _counts(Object? raw, bool arrearsAvailable) {
    final c = _mapOrNull(raw);
    if (c == null) return RowCounts.zero;
    return RowCounts(
      girls: _int(c['girls']),
      boys: _int(c['boys']),
      total: _int(c['total']),
      newStudents: _int(c['newStudents']),
      formerStudents: _int(c['formerStudents']),
      incomplete: _int(c['incomplete']),
      withoutGuardian: _int(c['withoutGuardian']),
      // Un nombre servi alors que les arriérés sont coupés serait un bug du
      // serveur : la colonne reste cachée, comme le point et le filtre.
      arrears: arrearsAvailable ? _intOrNull(c['arrears']) : null,
    );
  }

  static EnrollmentClassesTable _classes(
    Map<String, dynamic> c,
    bool arrearsAvailable,
  ) {
    final unassigned = _mapOrNull(c['unassigned']);
    return EnrollmentClassesTable(
      cycles: [
        for (final cycle in _list(c['cycles']))
          CycleRow(
            cycleId: cycle['cycleId'] as String,
            code: cycle['code'] as String?,
            label: (cycle['label'] as String?) ?? '',
            classCount: _int(cycle['classCount']),
            percentOfSchool: _int(cycle['percentOfSchool']),
            totals: _counts(cycle['totals'], arrearsAvailable),
            classes: [
              for (final row in _list(cycle['classes']))
                ClassRow(
                  classroomId: row['classroomId'] as String,
                  name: (row['name'] as String?) ?? '',
                  levelId: row['levelId'] as String?,
                  levelLabel: row['levelLabel'] as String?,
                  counts: _counts(row['counts'], arrearsAvailable),
                ),
            ],
          ),
      ],
      unassigned: unassigned == null
          ? null
          : _counts(unassigned['counts'], arrearsAvailable),
      school: _counts(c['school'], arrearsAvailable),
    );
  }
}
