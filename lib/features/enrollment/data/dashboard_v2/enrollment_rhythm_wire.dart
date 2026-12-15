import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';

/// Lecture de `/rhythm` (§3), `/reenrollment` (§5) et de la ligne de
/// `/reenrollment/pending`.
abstract final class EnrollmentRhythmWire {
  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  static Map<String, dynamic> _map(Object? v, String what) {
    if (v is Map<String, dynamic>) return v;
    throw FormatException('Réponse illisible : $what');
  }

  static List<Map<String, dynamic>> _list(Object? v) => [
    for (final e in (v as List<dynamic>? ?? const []))
      if (e is Map<String, dynamic>) e,
  ];

  static KindSplit _split(Object? raw) {
    final m = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
    return KindSplit(
      newStudents: _int(m['newStudents']),
      formerStudents: _int(m['formerStudents']),
    );
  }

  static KindSplit? _splitOrNull(Object? raw) =>
      raw is Map<String, dynamic> ? _split(raw) : null;

  static EnrollmentRhythm rhythmFromJson(Object? raw) {
    final j = _map(raw, 'rythme');
    final totals = _map(j['totals'], 'totals');
    return EnrollmentRhythm(
      situationAt: DateTime.parse(j['situationAt'] as String),
      period:
          RhythmPeriodKind.fromWire(j['period'] as String?) ??
          (throw const FormatException('Rythme illisible : period')),
      from: (j['from'] as String?) ?? '',
      to: (j['to'] as String?) ?? '',
      granularity: switch (j['granularity']) {
        'HOUR' => RhythmGranularity.hour,
        'WEEK' => RhythmGranularity.week,
        _ => RhythmGranularity.day,
      },
      buckets: [
        for (final b in _list(j['buckets']))
          RhythmBucket(
            key: (b['key'] as String?) ?? '',
            start: (b['start'] as String?) ?? '',
            end: (b['end'] as String?) ?? '',
            enrolled: _split(b),
            headcountAtEnd: _int(b['headcountAtEnd']),
            current: (b['current'] as bool?) ?? false,
          ),
      ],
      before: _splitOrNull(j['before']),
      after: _splitOrNull(j['after']),
      unknownHour: _splitOrNull(j['unknownHour']),
      totals: _split(totals),
      latest: [for (final l in _list(j['latest'])) _latest(l)],
      studentsQuery: {
        for (final e in (_map(j['studentsQuery'], 'studentsQuery')).entries)
          if (e.value != null) e.key: '${e.value}',
      },
    );
  }

  static LatestEnrollment _latest(Map<String, dynamic> l) => LatestEnrollment(
    enrollmentId: l['enrollmentId'] as String,
    studentId: l['studentId'] as String,
    lastName: (l['lastName'] as String?) ?? '',
    surname: l['surname'] as String?,
    firstName: l['firstName'] as String?,
    classroomName: l['classroomName'] as String?,
    levelLabel: l['levelLabel'] as String?,
    isNew: switch (l['kind']) {
      'NEW' => true,
      'FORMER' => false,
      _ => null,
    },
    gender: l['gender'] as String?,
    enrollmentDate: (l['enrollmentDate'] as String?) ?? '',
    recordedAt: DateTime.tryParse((l['recordedAt'] as String?) ?? ''),
  );

  static ReenrollmentCounts _reCounts(Object? raw) {
    final c = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
    return ReenrollmentCounts(
      expected: _int(c['expected']),
      reenrolled: _int(c['reenrolled']),
      pending: _int(c['pending']),
      notReenrolled: _int(c['notReenrolled']),
      adjourned: _int(c['adjourned']),
    );
  }

  static ReenrollmentClassRow _reClass(Map<String, dynamic> c) =>
      ReenrollmentClassRow(
        previousClassroomId: c['previousClassroomId'] as String?,
        previousClassroomName: c['previousClassroomName'] as String?,
        previousLevelLabel: c['previousLevelLabel'] as String?,
        targetLevelLabel: c['targetLevelLabel'] as String?,
        counts: _reCounts(c['counts']),
        ratePercent: _int(c['ratePercent']),
      );

  static ReenrollmentOverview reenrollmentFromJson(Object? raw) {
    final j = _map(raw, 'réinscription');
    final year = _map(j['previousAcademicYear'], 'previousAcademicYear');
    final unassigned = j['unassigned'];
    return ReenrollmentOverview(
      situationAt: DateTime.parse(j['situationAt'] as String),
      previousAcademicYearId: year['id'] as String,
      previousAcademicYearName: (year['name'] as String?) ?? '',
      deadline: j['deadline'] as String?,
      daysToDeadline: (j['daysToDeadline'] as num?)?.toInt(),
      deadlinePassed: (j['deadlinePassed'] as bool?) ?? false,
      counts: _reCounts(j['counts']),
      ratePercent: _int(j['ratePercent']),
      classes: [for (final c in _list(j['classes'])) _reClass(c)],
      unassigned: unassigned is Map<String, dynamic>
          ? _reClass(unassigned)
          : null,
    );
  }

  static PendingReenrollmentPage pendingFromJson(Object? raw) {
    final j = _map(raw, 'en attente');
    return PendingReenrollmentPage(
      rows: [
        for (final r in _list(j['content']))
          PendingReenrollmentRow(
            studentId: r['studentId'] as String,
            matriculationNumber: r['matriculationNumber'] as String?,
            lastName: (r['lastName'] as String?) ?? '',
            surname: r['surname'] as String?,
            firstName: r['firstName'] as String?,
            gender: r['gender'] as String?,
            previousClassroomName: r['previousClassroomName'] as String?,
            previousLevelLabel: r['previousLevelLabel'] as String?,
            targetLevelLabel: r['targetLevelLabel'] as String?,
            guardianName: _guardianName(r['guardian']),
            guardianPhone:
                (r['guardian'] as Map<String, dynamic>?)?['phone'] as String?,
            arrears: r['arrears'] is List
                ? EnrollmentOverviewWire.moneyBag(r['arrears'])
                : null,
          ),
      ],
      page: _int(j['page']),
      totalPages: _int(j['totalPages']),
      totalElements: _int(j['totalElements']),
    );
  }

  static String? _guardianName(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final name = [
      raw['lastName'],
      raw['surname'],
      raw['firstName'],
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
    return name.isEmpty ? null : name;
  }
}
