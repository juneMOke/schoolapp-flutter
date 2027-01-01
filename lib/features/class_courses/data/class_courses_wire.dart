import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';

/// Les réponses du serveur, lues à la main : une ligne illisible est écartée,
/// une réponse sans objet est une erreur du serveur.
abstract final class ClassCoursesWire {
  static const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  static ClassCourses courses(Object? body) {
    final json = body is Map ? body : const <dynamic, dynamic>{};
    final room = json['classe'];
    final id = room is Map ? room.text('id') : null;
    final name = room is Map ? room.text('nom') : null;
    if (room is! Map || id == null || name == null) {
      throw const FormatException('Classe illisible');
    }
    return ClassCourses(
      classroomId: id,
      name: name,
      students: room.integer('effectif') ?? 0,
      room: room.text('salle'),
      withoutGrid: room.flag('sansGrille') ?? false,
      timetablePublished: room.flag('emploiDuTempsPublie') ?? false,
      domains: _all(
        json['domaines'],
        (d) => CourseDomain(
          id: d.text('id'),
          label: d.text('label'),
          courses: _all(d['cours'], _course),
        ),
      ),
    );
  }

  static ClassCourse course(Object? body) =>
      (body is Map ? _course(body) : null) ??
      (throw const FormatException('Cours illisible'));

  static List<TeacherChoice> teachers(Object? body) {
    final raw = body is Map ? body['enseignants'] : null;
    if (raw is! List) throw const FormatException('Enseignants illisibles');
    return _all(raw, (json) {
      final teacher = _teacher(json);
      return teacher == null
          ? null
          : TeacherChoice(
              teacher: teacher,
              subjects: json.texts('matieres'),
              sameBranch: json.flag('memeBranche') ?? false,
              conflicts: _all(json['conflits'], _session),
            );
    });
  }

  static ClassCourse? _course(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final version = json.integer('version');
    final branch = json.text('branche');
    if (id == null || version == null || branch == null) return null;
    final teacher = json['enseignant'];
    final scale = json['bareme'];
    final programme = json['programme'];
    return ClassCourse(
      id: id,
      version: version,
      branch: branch,
      subject: json.text('matiere'),
      teacher: teacher is Map ? _teacher(teacher) : null,
      hours: json.integer('heures'),
      sessions: _all(json['seances'], _session),
      periodMax: scale is Map ? scale.integer('periode') ?? 0 : 0,
      examMax: scale is Map ? scale.integer('examen') ?? 0 : 0,
      chapters: programme is Map ? programme.integer('chapitres') ?? 0 : 0,
      progress: programme is Map ? programme.integer('pourcentage') : null,
      evaluations: json.integer('evaluations') ?? 0,
      stoppedAt: DateTime.tryParse(json.text('arreteLe') ?? ''),
    );
  }

  static CourseTeacher? _teacher(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final name = json.text('nom');
    return id == null || name == null
        ? null
        : CourseTeacher(
            id: id,
            name: name,
            sex: json.text('sexe'),
            load: json.integer('heures') ?? 0,
          );
  }

  static CourseSession? _session(Map<dynamic, dynamic> json) {
    final weekday = _days.indexOf(json.text('jour') ?? '') + 1;
    final start = json.text('debut');
    return weekday == 0 || start == null || start.length < 5
        ? null
        : (weekday: weekday, start: start.substring(0, 5));
  }

  static List<T> _all<T>(
    Object? raw,
    T? Function(Map<dynamic, dynamic> json) read,
  ) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map) ?read(item),
  ];
}
