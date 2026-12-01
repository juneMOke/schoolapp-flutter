import 'package:uuid/uuid.dart';

/// Identifiant d'une réinscription : **le même sur toutes les tablettes et au
/// serveur** — RFC 4122 v5, espace de noms = l'uuid de l'élève, nom =
/// `"reenrollment:" + id de l'année cible` (contrat Inscriptions v1, lot de
/// classe). Un double appui, deux postes ou un élève réinscrit seul puis
/// compris dans un lot de classe convergent sur le même dossier.
///
/// L'uuid de l'année s'écrit tel quel (minuscules avec tirets, forme
/// `UUID.toString()` du serveur).
abstract final class ReenrollmentIds {
  static const Uuid _uuid = Uuid();

  static String enrollmentId({
    required String studentId,
    required String targetAcademicYearId,
  }) => _uuid.v5(
    Uuid.isValidUUID(fromString: studentId)
        ? studentId.toLowerCase()
        : _uuid.v5(Namespace.url.value, 'eteelo:student:$studentId'),
    'reenrollment:${targetAcademicYearId.toLowerCase()}',
  );
}
