import 'package:school_app_flutter/core/helpers/json_fields.dart';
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
