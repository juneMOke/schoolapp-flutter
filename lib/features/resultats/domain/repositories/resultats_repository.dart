import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';

/// Les grandes périodes d'une classe, lues en ligne. L'ancien écran
/// « résultats par classe » (vue classe, focus, recherche) a cédé la place
/// au module `class_results` ; restent les périodes, utilisées par la
/// saisie des notes, le palmarès et les bulletins.
abstract class ResultatsRepository {
  /// Grandes périodes **d'une classe** (source des `periodeScolaireId`), la
  /// période courante marquée. Retournées déjà triées par `ordre` asc (ne pas
  /// re-trier). Le backend résout l'année × cycle depuis [classroomId].
  Future<Either<Failure, List<PeriodeScolaire>>> getPeriodesScolaires(
    String classroomId,
  );
}
