import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';

/// Résultats ▸ Tableau de bord, calculé par le serveur. La page seule a une
/// photo hors ligne ; listes, clôture et palmarès demandent le réseau.
abstract class ResultsDashboardRepository {
  Future<Either<Failure, ResultsDashboard>> dashboard(
    String academicYearId,
    ResultsQuestion question,
  );

  Future<Either<Failure, ResultsStudentsPage>> students(
    String academicYearId,
    ResultsQuestion question,
    ResultsStudentFilter filter, {
    required int page,
    required int size,
  });

  Future<Either<Failure, ResultsClosureBoard>> closureBoard(
    String academicYearId,
  );

  /// Lance (ou reprend) la clôture d'école de [cibleKey].
  Future<Either<Failure, ResultsClosureTask>> close({
    required String academicYearId,
    required String cibleKey,
    required int elevesSansNoteVus,
    required String gesteId,
  });

  Future<Either<Failure, ResultsClosureTask>> closureTask(String taskId);

  /// Rend la ligne de clôture à jour.
  Future<Either<Failure, ResultsClosureLine>> reopen({
    required String academicYearId,
    required String cibleKey,
    required String motif,
    required String gesteId,
  });

  Future<Either<Failure, SchoolLeaders>> leaders(
    String academicYearId,
    String cibleKey,
  );

  Future<Either<Failure, PrintableDocument>> leadersPdf(
    String academicYearId,
    String cibleKey,
  );
}
