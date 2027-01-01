import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';

/// Frais et échéances (contrat Finances v2 §1) : lecture **locale** (le
/// référentiel), écriture **en ligne** seulement (U3), pièces BC / BG
/// composées par le serveur.
abstract class FeeScheduleRepository {
  Future<Either<Failure, FeeScheduleData>> load(AcademicYearContext context);

  /// Après un succès, le référentiel est retiré pour que la lecture locale
  /// reflète le changement.
  Future<Either<Failure, FeeWriteOutcome>> create(FeeItemWrite fee);

  Future<Either<Failure, FeeWriteOutcome>> update(FeeItemWrite fee);

  /// Retire le frais de [levelId] (de tous ses niveaux si `null`).
  Future<Either<Failure, FeeWriteOutcome>> delete(
    String feeItemId, {
    String? levelId,
  });

  /// Pièce BC « Barème de la classe », pour les parents (R9).
  Future<Either<Failure, PrintableDocument>> classSheet({
    required String academicYearId,
    required String levelId,
  });

  /// Pièce BG « Grille tarifaire » de l'école (R9).
  Future<Either<Failure, PrintableDocument>> schoolGrid(String academicYearId);
}
