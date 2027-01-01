import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:uuid/uuid.dart';

/// Les gestes de l'enseignant sur ses programmes, à identifiant d'entrée
/// déterministe : un geste remplace celui du même chapitre encore en attente.
abstract final class TeacherChapterOutbox {
  /// Un chapitre commun à plusieurs classes, et ses leçons.
  static const String chapterType = 'PROGRAMME_CHAPITRE';

  /// Les objectifs et les stratégies d'un chapitre commun.
  static const String preparationType = 'CHAPITRE_PREPARATION';

  static String chapterEntry(String id) => '$chapterType:$id';

  /// Deux comptes d'une tablette préparent le même chapitre de l'école : deux
  /// entrées.
  static String preparationEntry(String chapterId, String? uid) =>
      '$preparationType:$chapterId:${uid ?? ''}';

  /// Le chapitre de la classe [coursId] : **le même id qu'au serveur** —
  /// RFC 4122 v5, espace de noms = le chapitre commun. Ne sert que pour un
  /// chapitre créé ici ; sinon l'id se lit dans ses exemplaires.
  static String classChapterId(String chapterId, String coursId) =>
      const Uuid().v5(chapterId, 'cours:${coursId.toLowerCase()}');
}

/// Le corps de `POST programme-chapitres`, rangé tel quel dans la file.
class TeacherChapterPayload {
  final String id;
  final String? clientUpdatedAt;
  final Map<String, Object?> body;

  const TeacherChapterPayload._(this.id, this.clientUpdatedAt, this.body);

  /// La suppression d'un chapitre : elle remplace un envoi en attente.
  const TeacherChapterPayload.deletion(this.id)
    : clientUpdatedAt = null,
      body = const {'suppression': true};

  bool get isDeletion => body['suppression'] == true;

  Map<String, Object?> toJson() => {'id': id, ...body};

  TeacherChapterPayload({
    required this.id,
    required List<String> coursIds,
    required String branchId,
    required String title,
    required String? periodId,
    required bool periodChanged,
    required List<Map<String, Object?>> lessons,
    required String this.clientUpdatedAt,
  }) : body = {
         'id': id,
         'coursIds': coursIds,
         'ligneBaremeId': branchId,
         'titre': title,
         'sousPeriodeId': periodId,
         // Intacte, celle du serveur reste : la direction a pu le déplacer.
         'sousPeriodeModifiee': periodChanged,
         'lecons': [
           for (final l in lessons) {'id': l['id'], 'titre': l['titre']},
         ],
         'clientUpdatedAt': clientUpdatedAt,
       };

  static const _fields = [
    'id',
    'coursIds',
    'ligneBaremeId',
    'titre',
    'sousPeriodeId',
    'sousPeriodeModifiee',
    'lecons',
    'clientUpdatedAt',
  ];

  static TeacherChapterPayload? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json.text('id');
    if (id != null && json['suppression'] == true) {
      return TeacherChapterPayload.deletion(id);
    }
    if (id == null || json['coursIds'] is! List || json['lecons'] is! List) {
      return null;
    }
    return TeacherChapterPayload._(id, json['clientUpdatedAt'] as String?, {
      for (final f in _fields) f: json[f],
    });
  }
}

/// Le corps de `PUT preparations/{chapitreId}`.
class PreparationPayload {
  final String chapterId;
  final String? clientUpdatedAt;
  final Map<String, Object?> body;

  const PreparationPayload(this.chapterId, this.clientUpdatedAt, this.body);

  Map<String, Object?> toJson() => {'chapitreId': chapterId, ...body};

  static PreparationPayload? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json.text('chapitreId');
    if (id == null || json['objectifs'] is! List) return null;
    return PreparationPayload(id, json['clientUpdatedAt'] as String?, {
      for (final f in const ['objectifs', 'strategies', 'clientUpdatedAt'])
        f: json[f],
    });
  }
}
