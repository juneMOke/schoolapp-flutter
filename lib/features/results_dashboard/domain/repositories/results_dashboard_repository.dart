import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';

/// Résultats ▸ Tableau de bord, calculé par le serveur. La page et le
/// remplissage ont une photo hors ligne ; le reste demande le réseau.
abstract class ResultsDashboardRepository {
  Future<Either<Failure, ResultsDashboard>> dashboard(
    String academicYearId,
    ResultsQuestion question,
  );

  /// La dernière réponse gardée sur l'appareil pour cette question, datée, à
  /// montrer en attendant [dashboard]. `null` sans copie.
  Future<ResultsDashboard?> lastDashboard(
    String academicYearId,
    ResultsQuestion question,
  );

  /// Comme [lastDashboard], pour [filling].
  Future<ResultsFilling?> lastFilling(
    String academicYearId,
    ResultsQuestion question,
  );

  /// La saisie des notes de l'étape de [question] ; sans cible, la prochaine à
  /// clôturer.
  Future<Either<Failure, ResultsFilling>> filling(
    String academicYearId,
    ResultsQuestion question,
  );

  /// Ce qui manque dans une classe, par cours et par élève.
  Future<Either<Failure, ResultsClassFilling>> classFilling(
    String classroomId, {
    String? cibleKey,
  });

  /// Tous les cours du périmètre, du plus faible au plus fort.
  Future<Either<Failure, List<ResultsCourseAverage>>> courses(
    String academicYearId,
    ResultsQuestion question,
  );

  /// Relance les enseignants d'une classe à qui il manque des notes ; sans
  /// [teacherIds], tous. Rejouable par [gesteId].
  Future<Either<Failure, ResultsReminder>> remind({
    required String classroomId,
    required String cibleKey,
    required String gesteId,
    List<String> teacherIds,
  });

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

  /// Déclare que [exam] n'a pas lieu : l'examen sort du calcul pour toute la
  /// classe. Rejouable.
  Future<Either<Failure, Unit>> declareWithoutExam(
    ResultsMissingExam exam, {
    String? motif,
  });

  /// Annule cette déclaration : l'examen compte de nouveau. Rejouable.
  Future<Either<Failure, Unit>> restoreExam(ResultsMissingExam exam);

  Future<Either<Failure, SchoolLeaders>> leaders(
    String academicYearId,
    String cibleKey,
  );

  Future<Either<Failure, PrintableDocument>> leadersPdf(
    String academicYearId,
    String cibleKey,
  );
}
