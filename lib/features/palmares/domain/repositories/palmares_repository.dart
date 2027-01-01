import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Le palmarès v1, calculé et composé par le serveur. En ligne seulement :
/// aucune copie, la cérémonie garde en mémoire la classe chargée.
///
/// Les pièces (PA, GN, PE) sont numérotées à **chaque** appel : l'appelant
/// garde les octets plutôt que de redemander.
abstract interface class PalmaresRepository {
  /// Onglet Par classe et bandeau de la page.
  Future<Either<Failure, PalmaresProclamation>> proclamation(
    String academicYearId,
    ResultsQuestion question,
  );

  /// Onglet Grille des notes : une classe.
  Future<Either<Failure, Palmares>> grid(PalmaresQuery query);

  /// Onglet Par branche : classe ou niveau seulement (PD4).
  Future<Either<Failure, PalmaresBranches>> branches(
    String academicYearId,
    ResultsQuestion question,
  );

  /// Onglet Meilleurs élèves, sous `academics.stats.read` (PD3).
  Future<Either<Failure, PalmaresLeaders>> leaders(
    String academicYearId,
    ResultsQuestion question,
  );

  Future<Either<Failure, PrintableDocument>> proclamationPdf(
    String academicYearId,
    ResultsQuestion question,
  );

  Future<Either<Failure, PrintableDocument>> gridPdf(
    PalmaresQuery query,
    PalmaresGridDisplay affichage,
  );

  Future<Either<Failure, PrintableDocument>> leadersPdf(
    String academicYearId,
    ResultsQuestion question,
  );

  /// Les prix par branche : classe ou niveau seulement.
  Future<Either<Failure, PrintableDocument>> branchesPdf(
    String academicYearId,
    ResultsQuestion question,
  );

  Future<Either<Failure, ClassResultsSpreadsheet>> proclamationXlsx(
    String academicYearId,
    ResultsQuestion question,
  );
}
