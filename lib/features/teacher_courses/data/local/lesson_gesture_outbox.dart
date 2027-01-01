import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:uuid/uuid.dart';

/// Les gestes qui posent l'état entier d'un petit objet : tous se rangent,
/// partent et s'accusent de la même façon.
enum LessonGesture {
  /// « Ne pas traiter » ou « Remettre », pour un cours.
  mark(
    'LECON_SUIVI',
    TeacherProgrammeTables.suivi,
    'id',
    AppConstants.syncLeconSuivisEndpoint,
    'suivi',
  ),

  /// Un objectif coché ou décoché pour un cours.
  goal(
    'OBJECTIF_ATTEINT',
    TeacherProgrammeTables.atteint,
    'id',
    AppConstants.syncObjectifsAtteintsEndpoint,
    'objectif',
  ),

  /// Le contenu rédigé d'une leçon, commun aux classes de l'enseignant.
  content(
    'LECON_VERSION',
    TeacherProgrammeTables.version,
    'lecon_id',
    AppConstants.syncLeconVersionsEndpoint,
    'version',
  );

  const LessonGesture(
    this.type,
    this.table,
    this.keyColumn,
    this.endpoint,
    this.ackKey,
  );

  final String type;
  final String table;
  final String keyColumn;
  final String endpoint;

  /// Le champ de l'accusé qui porte la version retenue.
  final String ackKey;

  /// La ligne appartient à un compte, et non à un cours.
  bool get owned => this == content;

  /// Deux comptes d'une tablette rédigent la même leçon : deux entrées.
  String entry(String key, String? uid) =>
      owned ? '$type:$key:${uid ?? ''}' : '$type:$key';

  /// Les mêmes ids qu'au serveur (RFC 4122 v5).
  static String markId(String lessonId, String coursId) =>
      const Uuid().v5(lessonId, 'suivi:${coursId.toLowerCase()}');
  static String goalId(String goalId, String coursId) =>
      const Uuid().v5(goalId, 'atteint:${coursId.toLowerCase()}');
}

/// Un geste en file. [target] complète l'adresse : `{leçon}/{cours}`.
class LessonGesturePayload {
  final String chapterId;
  final String key;
  final String target;
  final Map<String, Object?> body;

  const LessonGesturePayload({
    required this.chapterId,
    required this.key,
    required this.target,
    required this.body,
  });

  String? get clientUpdatedAt => body['clientUpdatedAt'] as String?;

  Map<String, Object?> toJson() => {
    'chapitreId': chapterId,
    'cle': key,
    'cible': target,
    'corps': body,
  };

  static LessonGesturePayload? tryParse(Object? json) => switch (json) {
    {
      'chapitreId': final String chapterId,
      'cle': final String key,
      'cible': final String target,
      'corps': final Map<String, Object?> body,
    } =>
      LessonGesturePayload(
        chapterId: chapterId,
        key: key,
        target: target,
        body: body,
      ),
    _ => null,
  };
}
