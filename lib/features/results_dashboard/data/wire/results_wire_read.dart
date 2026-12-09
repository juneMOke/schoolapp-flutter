import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';

typedef WireJson = Map<String, dynamic>;

/// Les lectures élémentaires du fil du tableau de bord.
///
/// Un champ **obligatoire** absent ou mal typé lève (`FormatException`) : le
/// dépôt en fait un échec plutôt qu'une page à zéro. Un champ facultatif
/// retombe sur son absence — **jamais** sur 0 (§1 du contrat : `null` veut
/// dire « non classé » ou « pas de donnée »).
abstract final class ResultsWireRead {
  static WireJson map(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return raw.cast<String, dynamic>();
    throw const FormatException('Objet attendu');
  }

  static WireJson? mapOrNull(Object? raw) => raw is Map ? map(raw) : null;

  static List<Object?> list(Object? raw) => raw is List ? raw : const [];

  static String text(Object? raw) {
    if (raw is String) return raw;
    throw const FormatException('Texte attendu');
  }

  static String? textOrNull(Object? raw) =>
      raw is String && raw.trim().isNotEmpty ? raw : null;

  static int integer(Object? raw) {
    if (raw is num) return raw.toInt();
    throw const FormatException('Entier attendu');
  }

  static int intOr(Object? raw, int fallback) =>
      raw is num ? raw.toInt() : fallback;

  static int? intOrNull(Object? raw) => raw is num ? raw.toInt() : null;

  static double? number(Object? raw) => raw is num ? raw.toDouble() : null;

  static bool flag(Object? raw) => raw == true;

  static DateTime? instant(Object? raw) =>
      raw is String ? DateTime.tryParse(raw) : null;

  static List<ResultsCycleRef> cycles(Object? raw) => [
    for (final item in list(raw))
      if (item is Map)
        ResultsCycleRef(
          id: textOrNull(item['id']) ?? '',
          libelle: textOrNull(item['libelle']) ?? '',
        ),
  ];

  /// Un élève classé ou non (`place`, `pourcentage` nuls = non classé).
  static ResultsStudent student(Object? raw) {
    final json = map(raw);
    return ResultsStudent(
      studentId: text(json['studentId']),
      nom: textOrNull(json['nom']) ?? '',
      postnom: textOrNull(json['postnom']),
      prenom: textOrNull(json['prenom']),
      classroomId: textOrNull(json['classroomId']),
      classe: textOrNull(json['classe']),
      levelId: textOrNull(json['levelId']),
      niveau: textOrNull(json['niveau']),
      place: intOrNull(json['place']),
      exAequo: flag(json['exAequo']),
      pourcentage: number(json['pourcentage']),
      deltaPts: number(json['deltaPts']),
    );
  }
}
