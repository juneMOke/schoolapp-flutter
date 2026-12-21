import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';

/// Supprimer un brouillon d'inscription (liste R15, assistant R18) : la
/// saisie, ses pièces jointes et sa photo, sans retour possible. Rien ne part
/// au serveur : un brouillon n'existe que sur l'appareil.
abstract class EnrollmentDraftDiscarder {
  /// `Right(true)` : effacé ; `Right(false)` : il n'y avait plus rien à
  /// effacer (déjà confirmé, synchronisé ou supprimé ailleurs).
  Future<Either<Failure, bool>> discard(String enrollmentId);
}
