import 'package:equatable/equatable.dart';

/// Les périodes du rythme (§3). C'est la seule ressource soumise à une
/// période : la vue d'ensemble porte toujours sur l'année entière.
enum RhythmPeriodKind {
  today('today'),
  week('week'),
  month('month'),
  opening('opening'),
  custom('custom');

  final String wire;
  const RhythmPeriodKind(this.wire);

  static RhythmPeriodKind? fromWire(String? value) {
    for (final k in values) {
      if (k.wire == value) return k;
    }
    return null;
  }
}

/// La période demandée ; [from] et [to] (`yyyy-MM-dd`) seulement en `custom`.
class RhythmPeriod extends Equatable {
  final RhythmPeriodKind kind;
  final String? from;
  final String? to;

  const RhythmPeriod(this.kind) : from = null, to = null;

  const RhythmPeriod.custom({
    required String this.from,
    required String this.to,
  }) : kind = RhythmPeriodKind.custom;

  static const RhythmPeriod today = RhythmPeriod(RhythmPeriodKind.today);

  Map<String, String> toQuery() => {
    'period': kind.wire,
    if (kind == RhythmPeriodKind.custom) ...{'from': from!, 'to': to!},
  };

  @override
  List<Object?> get props => [kind, from, to];
}

enum RhythmGranularity { hour, day, week }

/// Nouveaux et anciens d'une tranche (ou d'un hors-axe).
class KindSplit extends Equatable {
  final int newStudents;
  final int formerStudents;

  const KindSplit({required this.newStudents, required this.formerStudents});

  int get total => newStudents + formerStudents;

  @override
  List<Object?> get props => [newStudents, formerStudents];
}

/// Une tranche de l'axe : une heure, un jour ou une semaine ISO.
class RhythmBucket extends Equatable {
  final String key;

  /// `yyyy-MM-dd` ; pour une heure, `key` porte l'heure.
  final String start;
  final String end;
  final KindSplit enrolled;

  /// L'effectif d'aujourd'hui inscrit au plus à la fin de la tranche — la
  /// courbe. Ce n'est pas un historique : une annulation disparaît partout.
  final int headcountAtEnd;

  /// La tranche qui contient aujourd'hui (ou l'heure en cours).
  final bool current;

  const RhythmBucket({
    required this.key,
    required this.start,
    required this.end,
    required this.enrolled,
    required this.headcountAtEnd,
    this.current = false,
  });

  @override
  List<Object?> get props => [
    key,
    start,
    end,
    enrolled,
    headcountAtEnd,
    current,
  ];
}

/// Une inscription récente de la période (5 au plus).
class LatestEnrollment extends Equatable {
  final String enrollmentId;
  final String studentId;
  final String lastName;
  final String? surname;
  final String? firstName;
  final String? classroomName;
  final String? levelLabel;

  /// `true` nouveau, `false` ancien, `null` inconnu.
  final bool? isNew;
  final String? gender;

  /// `yyyy-MM-dd`, la date du guichet.
  final String enrollmentDate;

  /// L'instant de la confirmation au guichet, s'il est connu.
  final DateTime? recordedAt;

  const LatestEnrollment({
    required this.enrollmentId,
    required this.studentId,
    required this.lastName,
    this.surname,
    this.firstName,
    this.classroomName,
    this.levelLabel,
    this.isNew,
    this.gender,
    required this.enrollmentDate,
    this.recordedAt,
  });

  @override
  List<Object?> get props => [enrollmentId, recordedAt, classroomName];
}

/// Le rythme des inscriptions sur une période (§3).
class EnrollmentRhythm extends Equatable {
  final DateTime situationAt;
  final RhythmPeriodKind period;
  final String from;
  final String to;
  final RhythmGranularity granularity;
  final List<RhythmBucket> buckets;

  /// `opening` seulement : antidatées avant le début de l'année.
  final KindSplit? before;

  /// `opening` seulement : datées après aujourd'hui.
  final KindSplit? after;

  /// `today` seulement : confirmées sans heure connue.
  final KindSplit? unknownHour;

  /// Les barres, plus `before`, `after` et `unknownHour`.
  final KindSplit totals;
  final List<LatestEnrollment> latest;

  /// Les paramètres de fenêtre à passer tels quels à la liste nominative :
  /// elle a alors exactement `totals.total` lignes.
  final Map<String, String> studentsQuery;

  const EnrollmentRhythm({
    required this.situationAt,
    required this.period,
    required this.from,
    required this.to,
    required this.granularity,
    required this.buckets,
    this.before,
    this.after,
    this.unknownHour,
    required this.totals,
    required this.latest,
    required this.studentsQuery,
  });

  bool get isEmpty => totals.total == 0;

  int? get currentIndex {
    final i = buckets.indexWhere((b) => b.current);
    return i < 0 ? null : i;
  }

  @override
  List<Object?> get props => [
    situationAt,
    period,
    from,
    to,
    granularity,
    buckets,
    before,
    after,
    unknownHour,
    totals,
    latest,
    studentsQuery,
  ];
}
