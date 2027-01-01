import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/class_journal/data/online/journal_read_api.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_status_rule.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';

/// Les réponses de `/academics/journaux`, lues à la main : une ligne illisible
/// est écartée, une réponse sans objet est une erreur du serveur.
abstract final class TeacherJournalsWire {
  static TeacherJournalsWeek week(Object? body) {
    final json = _object(body);
    final today = _day(json, 'aujourdhui');
    final monday = _day(json, 'lundi');
    final totals = json['totaux'];
    if (today == null || monday == null || totals is! Map) {
      throw const FormatException('Semaine illisible');
    }
    return TeacherJournalsWeek(
      today: today,
      monday: monday,
      teacherCount: totals.integer('enseignants') ?? 0,
      toRemind: totals.integer('aRelancer') ?? 0,
      toSign: totals.integer('aViser') ?? 0,
      filled: totals.integer('remplies') ?? 0,
      due: totals.integer('dues') ?? 0,
      unreadReplies: totals.integer('reponsesALire') ?? 0,
      teachers: _all(json['enseignants'], _teacher),
    );
  }

  /// [now], l'heure murale de l'école : le statut d'une séance en dépend.
  static TeacherJournalSheet sheet(Object? body, {required DateTime now}) {
    final json = _object(body);
    final today = _day(json, 'aujourdhui');
    final monday = _day(json, 'lundi');
    final raw = json['enseignant'];
    final teacher = raw is Map ? _teacher(raw) : null;
    if (today == null || monday == null || teacher == null) {
      throw const FormatException('Fiche illisible');
    }
    final courses = _all(json['avancement'], _course);
    final rule = JournalFillRule(
      evaluationRequiredFrom: _day(json, 'journalEvaluationRequiredFrom'),
    );
    // Une couleur par classe, la même sur toute la fiche.
    final classes = {for (final c in courses) c.className}.toList();
    return TeacherJournalSheet(
      today: today,
      monday: monday,
      teacher: teacher,
      courses: courses,
      days: _all(json['jours'], (raw) {
        final day = _journalDay(raw);
        if (day == null) return null;
        return SheetDay(
          day: day,
          lines: _all(
            raw['lignes'],
            (line) => _line(line, day.date, now, rule, classes),
          ),
          remarks: _all(raw['remarques'], _remark),
        );
      }),
    );
  }

  static JournalRemark remark(Object? body) =>
      _remark(_object(body)) ??
      (throw const FormatException('Remarque illisible'));

  static Map<String, ReminderResult> reminders(Object? body) => {
    for (final (id, result) in _all(_object(body)['resultats'], (raw) {
      final id = raw.text('teacherId');
      final result = ReminderResult.values
          .where((r) => r.wire == raw.text('resultat'))
          .firstOrNull;
      return id == null || result == null ? null : (id, result);
    }))
      id: result,
  };

  static List<UnreadReply> replies(Object? body) =>
      _all(_object(body)['reponses'], _reply);

  static JournalGesture gesture(Object? body) =>
      _gesture(body) ?? (throw const FormatException('Visa illisible'));

  /// `AAAA-MM-JJ`, tel que le serveur le lit.
  static String dayParam(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  static TeacherJournal? _teacher(Map<dynamic, dynamic> json) {
    final id = json.text('teacherId');
    final name = json.text('nom');
    if (id == null || name == null) return null;
    return TeacherJournal(
      teacherId: id,
      name: name,
      sex: json.text('sexe'),
      subjects: json.texts('matieres'),
      courses: json.integer('cours') ?? 0,
      lateCourses: json.integer('coursEnRetard') ?? 0,
      filled: json.integer('remplies') ?? 0,
      due: json.integer('dues') ?? 0,
      days: _all(json['jours'], _journalDay),
      missing: _all(json['manquantes'], _missing),
      reminder: _gesture(json['relance']),
      remindedToday: json.flag('relanceeAujourdhui') ?? false,
    );
  }

  static TeacherJournalDay? _journalDay(Map<dynamic, dynamic> json) {
    final date = _day(json, 'date');
    final state = JournalDayState.fromWire(json.text('etat'));
    if (date == null || state == null) return null;
    return TeacherJournalDay(
      date: date,
      state: state,
      expected: json.integer('attendues') ?? 0,
      filled: json.integer('remplies') ?? 0,
      visa: _gesture(json['visa']),
      changedSinceVisa: json.flag('modifieeDepuisVisa') ?? false,
    );
  }

  static MissingSession? _missing(Map<dynamic, dynamic> json) {
    final course = json.text('coursId');
    final date = _day(json, 'date');
    final slot = json.text('timeSlotId');
    if (course == null || date == null || slot == null) return null;
    final start = json.text('debut');
    return MissingSession(
      courseId: course,
      date: date,
      timeSlotId: slot,
      start: start == null || start.length < 5 ? null : start.substring(0, 5),
      subject: json.text('branche') ?? '',
      className: json.text('classe') ?? '',
    );
  }

  static SheetLine? _line(
    Map<dynamic, dynamic> json,
    DateTime date,
    DateTime now,
    JournalFillRule rule,
    List<String> classes,
  ) {
    final read = JournalReadApi.lineOf(json);
    if (read == null) return null;
    final rank = json.integer('leconRang');
    final count = json.integer('leconsDuChapitre');
    final tone = classes.indexOf(read.classroomLabel);
    return SheetLine(
      line: JournalLine(
        timeSlotId: read.timeSlotId,
        slot: read.slot,
        coursId: read.coursId,
        subjectLabel: read.subjectLabel,
        classroomLabel: read.classroomLabel,
        classRank: tone < 0 ? classes.length : tone,
        entry: read.entry,
        scheduled: read.inTimetable,
        status: JournalStatusRule.of(
          read.entry,
          date: date,
          now: now,
          slot: read.slot,
          rule: rule,
        ),
      ),
      chapter: json.text('chapitreTitre'),
      lesson: json.text('leconTitre'),
      rank: rank == null || count == null
          ? null
          : (rank: rank, count: count, done: read.entry?.lesson?.done ?? false),
    );
  }

  static SheetCourse? _course(Map<dynamic, dynamic> json) {
    final id = json.text('coursId');
    final classroom = json.text('classroomId');
    if (id == null || classroom == null) return null;
    final seen = json.integer('vu');
    return SheetCourse(
      courseId: id,
      subject: json.text('branche') ?? '',
      className: json.text('classe') ?? '',
      progress: ClassProgress(
        classroomId: classroom,
        seen: seen,
        expected: json.integer('attendu'),
        late: json.flag('enRetard') ?? false,
        started: (seen ?? 0) > 0,
      ),
    );
  }

  static JournalRemark? _remark(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final date = _day(json, 'date');
    final at = _instant(json, 'le');
    if (id == null || date == null || at == null) return null;
    return JournalRemark(
      id: id,
      date: date,
      courseId: json.text('coursId'),
      timeSlotId: json.text('timeSlotId'),
      text: json.text('texte') ?? '',
      by: json.text('par'),
      at: at,
      readAt: _instant(json, 'lueLe'),
      replies: _all(json['reponses'], (raw) {
        final id = raw.text('id');
        final at = _instant(raw, 'le');
        return id == null || at == null
            ? null
            : RemarkReply(
                id: id,
                text: raw.text('texte') ?? '',
                at: at,
                readAt: _instant(raw, 'lueLe'),
              );
      }),
    );
  }

  static UnreadReply? _reply(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final teacher = json.text('teacherId');
    final date = _day(json, 'date');
    final at = _instant(json, 'le');
    final remark = json['remarque'];
    if (id == null ||
        teacher == null ||
        date == null ||
        at == null ||
        remark is! Map) {
      return null;
    }
    return UnreadReply(
      id: id,
      teacherId: teacher,
      name: json.text('nom') ?? '',
      sex: json.text('sexe'),
      date: date,
      courseId: json.text('coursId'),
      timeSlotId: json.text('timeSlotId'),
      subject: json.text('branche') ?? '',
      className: json.text('classe') ?? '',
      remark: remark.text('texte') ?? '',
      remarkBy: remark.text('par'),
      text: json.text('texte') ?? '',
      at: at,
    );
  }

  static DateTime? _instant(Map<dynamic, dynamic> json, String key) =>
      DateTime.tryParse(json.instant(key) ?? '');

  static JournalGesture? _gesture(Object? raw) {
    if (raw is! Map) return null;
    final at = DateTime.tryParse(raw.instant('le') ?? '');
    return at == null ? null : JournalGesture(by: raw.text('par'), at: at);
  }

  static DateTime? _day(Map<dynamic, dynamic> json, String key) =>
      DateTime.tryParse(json.day(key) ?? '');

  static Map<dynamic, dynamic> _object(Object? body) =>
      body is Map ? body : throw const FormatException('Réponse illisible');

  static List<T> _all<T>(
    Object? raw,
    T? Function(Map<dynamic, dynamic>) read,
  ) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map) ?read(item),
  ];
}
