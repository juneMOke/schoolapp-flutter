import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';

/// Le palmarès et les pièces des résultats, calculés et composés par le
/// serveur. En ligne seulement : aucun cache.
abstract interface class ResultatsEditionsRepository {
  Future<Either<Failure, Palmares>> palmares(PalmaresQuery query);

  /// Sur les mêmes paramètres que [palmares] : l'écran et le papier disent la
  /// même chose.
  Future<Either<Failure, PrintableDocument>> palmaresPdf(PalmaresQuery query);

  Future<Either<Failure, PrintableDocument>> ficheCours(
    String coursId, {
    required bool vierge,
  });

  /// La fiche d'une étape : [colonneId] est l'id de la sous-période, ou celui
  /// de la période pour son [examen].
  Future<Either<Failure, PrintableDocument>> ficheEtape(
    String classroomId, {
    required String colonneId,
    required bool examen,
  });

  Future<Either<Failure, PrintableDocument>> fichesClasse(
    String classroomId, {
    required bool vierge,
  });
}
