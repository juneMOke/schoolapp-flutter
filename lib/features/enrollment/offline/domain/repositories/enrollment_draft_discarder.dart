import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';

/// Supprimer un brouillon d'inscription (liste R15, assistant R18) : la
/// saisie, ses pièces jointes et sa photo, sans retour possible. Rien ne part
/// au serveur : un brouillon n'existe que sur l'appareil.
abstract class EnrollmentDraftDiscarder {
  /// `Right(true)` : effacé ; `Right(false)` : il n'y avait plus rien à
  /// effacer (déjà confirmé, synchronisé ou supprimé ailleurs).
  Future<Either<Failure, bool>> discard(String enrollmentId);

  /// R5 / R8 : la saisie est rattachée au dossier de [attachedStudentId] ;
  /// l'élève provisoire [draftStudentId] part (et [enrollmentId], s'il est
  /// donné). Ses tuteurs passent au dossier s'il n'en a aucun ; sa photo et
  /// ses pièces partent. `Right(true)` : une photo ou des pièces sont
  /// parties — l'écran le dit.
  Future<Either<Failure, bool>> discardAttached({
    String? enrollmentId,
    required String draftStudentId,
    required String attachedStudentId,
  });
}
