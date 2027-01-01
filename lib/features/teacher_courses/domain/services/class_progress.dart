import 'package:equatable/equatable.dart';

/// L'état d'une leçon pour une classe.
enum LessonState {
  done('FAITE'),
  skipped('NON_TRAITEE'),
  ongoing('EN_COURS'),
  upcoming('A_VENIR');

  final String wireValue;
  const LessonState(this.wireValue);
}

/// L'état d'un chapitre pour une classe.
enum ChapterState {
  finished('TERMINE'),
  ongoing('EN_COURS'),
  upcoming('A_VENIR');

  final String wireValue;
  const ChapterState(this.wireValue);
}

/// Une sous-période de l'année ; une date nulle prive la classe de repère.
typedef ProgressPeriod = ({String id, DateTime? start, DateTime? end});

/// Un chapitre du programme, leçons dans l'ordre.
typedef ProgressChapter = ({
  String id,
  String? periodId,
  List<String> lessonIds,
});

/// La marque d'une leçon pour la classe. [skipped] : « Ne pas traiter » posé,
/// sans reprise demandée par la direction.
typedef ProgressMark = ({String lessonId, bool doneBeforeV2, bool skipped});

/// Une séance du journal ; [slotRank] départage deux séances du même jour.
typedef ProgressSession = ({
  DateTime date,
  int slotRank,
  String? chapterId,
  String? lessonId,
  bool finished,
});

/// La première séance qui a terminé la leçon ; `null` pour une reprise v1.
typedef LessonProgress = ({LessonState state, DateTime? doneOn});

typedef ProgressPosition = ({String chapterId, String lessonId});

/// L'avancement d'une classe dans un programme : une fonction pure, la même
/// qu'au serveur, tenue alignée par `programme-progress-vectors.json`.
///
/// Les pourcentages se comptent en leçons, arrondis à l'entier le plus proche
/// (demi vers le haut) ; le retard se juge sur les deux entiers affichés.
class ClassProgress extends Equatable {
  /// Écart, en points, à partir duquel une classe est en retard.
  static const int lateThreshold = 10;

  final Map<String, LessonProgress> lessons;
  final Map<String, ChapterState> chapters;
  final int doneCount;
  final int countedCount;

  /// `null` si aucune leçon ne compte.
  final int? seenPercent;

  /// `null` sans repère : date de période manquante, ou classe sans élève.
  final int? expectedPercent;

  /// Où en est la classe ; `null` si le programme est terminé ou sans leçon.
  final ProgressPosition? position;

  const ClassProgress._({
    required this.lessons,
    required this.chapters,
    required this.doneCount,
    required this.countedCount,
    required this.seenPercent,
    required this.expectedPercent,
    required this.position,
  });

  bool get isLate {
    final (seen, expected) = (seenPercent, expectedPercent);
    return seen != null && expected != null && expected - seen >= lateThreshold;
  }

  bool get isStarted => chapters.values.any((s) => s != ChapterState.upcoming);

  /// [periods] : toutes les sous-périodes de l'année. [chapters] : dans
  /// l'ordre du programme. Une séance après [today] ne compte pas.
  factory ClassProgress.compute({
    required DateTime today,
    required int studentCount,
    required DateTime? yearEnd,
    required List<ProgressPeriod> periods,
    required List<ProgressChapter> chapters,
    required List<ProgressMark> marks,
    required List<ProgressSession> sessions,
  }) {
    final day = _dayNumber(today);
    final held = [
      for (final s in sessions)
        if (_dayNumber(s.date) <= day) s,
    ];
    final lessons = _lessons(chapters, marks, held);
    final done = lessons.values.where((l) => l.state == LessonState.done);
    final counted = lessons.values.where((l) => l.state != LessonState.skipped);
    return ClassProgress._(
      lessons: lessons,
      chapters: _chapters(chapters, lessons, held),
      doneCount: done.length,
      countedCount: counted.length,
      seenPercent: counted.isEmpty
          ? null
          : _percent(BigInt.from(done.length), BigInt.from(counted.length)),
      expectedPercent: counted.isEmpty || studentCount == 0
          ? null
          : _expected(
              day: day,
              yearEnd: yearEnd,
              periods: periods,
              chapters: chapters,
              lessons: lessons,
              counted: counted.length,
            ),
      position: _position(chapters, lessons, held),
    );
  }

  static Map<String, LessonProgress> _lessons(
    List<ProgressChapter> chapters,
    List<ProgressMark> marks,
    List<ProgressSession> held,
  ) {
    final markOf = {for (final m in marks.reversed) m.lessonId: m};
    final sessionsOf = <String, List<ProgressSession>>{};
    for (final s in held) {
      final id = s.lessonId;
      if (id != null) (sessionsOf[id] ??= []).add(s);
    }
    return {
      for (final chapter in chapters)
        for (final id in chapter.lessonIds)
          id: _lesson(markOf[id], sessionsOf[id] ?? const []),
    };
  }

  static LessonProgress _lesson(
    ProgressMark? mark,
    List<ProgressSession> sessions,
  ) {
    DateTime? doneOn;
    for (final s in sessions) {
      if (s.finished && (doneOn == null || s.date.isBefore(doneOn))) {
        doneOn = s.date;
      }
    }
    if (doneOn != null || (mark?.doneBeforeV2 ?? false)) {
      return (state: LessonState.done, doneOn: doneOn);
    }
    if (mark?.skipped ?? false) {
      return (state: LessonState.skipped, doneOn: null);
    }
    return (
      state: sessions.isEmpty ? LessonState.upcoming : LessonState.ongoing,
      doneOn: null,
    );
  }

  static Map<String, ChapterState> _chapters(
    List<ProgressChapter> chapters,
    Map<String, LessonProgress> lessons,
    List<ProgressSession> held,
  ) {
    final citedAlone = {
      for (final s in held)
        if (s.lessonId == null) ?s.chapterId,
    };
    ChapterState stateOf(ProgressChapter chapter) {
      final states = {for (final id in chapter.lessonIds) lessons[id]!.state};
      final oneDone = states.contains(LessonState.done);
      if (oneDone &&
          !states.contains(LessonState.ongoing) &&
          !states.contains(LessonState.upcoming)) {
        return ChapterState.finished;
      }
      return oneDone ||
              states.contains(LessonState.ongoing) ||
              citedAlone.contains(chapter.id)
          ? ChapterState.ongoing
          : ChapterState.upcoming;
    }

    return {for (final chapter in chapters) chapter.id: stateOf(chapter)};
  }

  /// Les leçons des périodes finies, plus celles de la période en cours au
  /// prorata de ses jours écoulés, bornes comprises. En fractions exactes : un
  /// arrondi intermédiaire divergerait du serveur sur un demi-point.
  static int? _expected({
    required int day,
    required DateTime? yearEnd,
    required List<ProgressPeriod> periods,
    required List<ProgressChapter> chapters,
    required Map<String, LessonProgress> lessons,
    required int counted,
  }) {
    if (yearEnd == null || periods.isEmpty) return null;
    final bounds = <String, ({int start, int end})>{};
    for (final p in periods) {
      final (start, end) = (p.start, p.end);
      if (start == null || end == null) return null;
      bounds[p.id] = (start: _dayNumber(start), end: _dayNumber(end));
    }
    var numerator = BigInt.zero;
    var denominator = BigInt.one;
    for (final chapter in chapters) {
      final n = chapter.lessonIds
          .where((id) => lessons[id]!.state != LessonState.skipped)
          .length;
      final period = bounds[chapter.periodId];
      final int days;
      final int elapsed;
      if (period == null) {
        days = 1;
        elapsed = day < _dayNumber(yearEnd) ? 0 : 1;
      } else {
        days = period.end - period.start + 1;
        elapsed = (day - period.start + 1).clamp(0, days);
      }
      final d = BigInt.from(days);
      numerator = numerator * d + BigInt.from(n * elapsed) * denominator;
      denominator *= d;
      final gcd = numerator.gcd(denominator);
      numerator ~/= gcd;
      denominator ~/= gcd;
    }
    return _percent(numerator, denominator * BigInt.from(counted));
  }

  /// `round(100 × n ÷ d)`, demi vers le haut.
  static int _percent(BigInt n, BigInt d) =>
      ((n * BigInt.from(200) + d) ~/ (d * BigInt.two)).toInt();

  /// La leçon en cours la plus récente (date, rang du créneau, rang de la
  /// leçon) ; sinon la première à venir.
  static ProgressPosition? _position(
    List<ProgressChapter> chapters,
    Map<String, LessonProgress> lessons,
    List<ProgressSession> held,
  ) {
    final order = <ProgressPosition>[
      for (final chapter in chapters)
        for (final id in chapter.lessonIds)
          (chapterId: chapter.id, lessonId: id),
    ];
    final rank = {for (final (i, p) in order.indexed) p.lessonId: i};
    ({int day, int slot, int rank})? last;
    for (final s in held) {
      final r = rank[s.lessonId];
      if (r == null || lessons[s.lessonId]!.state != LessonState.ongoing) {
        continue;
      }
      final candidate = (day: _dayNumber(s.date), slot: s.slotRank, rank: r);
      if (last == null || _isAfter(candidate, last)) last = candidate;
    }
    if (last != null) return order[last.rank];
    for (final p in order) {
      if (lessons[p.lessonId]!.state == LessonState.upcoming) return p;
    }
    return null;
  }

  static bool _isAfter(
    ({int day, int slot, int rank}) a,
    ({int day, int slot, int rank}) b,
  ) {
    if (a.day != b.day) return a.day > b.day;
    if (a.slot != b.slot) return a.slot > b.slot;
    return a.rank > b.rank;
  }

  /// Le jour civil en numéro : compté en UTC, un changement d'heure ne
  /// raccourcit jamais une période d'un jour.
  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  @override
  List<Object?> get props => [
    lessons,
    chapters,
    doneCount,
    countedCount,
    seenPercent,
    expectedPercent,
    position,
  ];
}
