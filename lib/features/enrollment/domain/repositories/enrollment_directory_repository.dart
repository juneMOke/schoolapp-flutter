import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Liste nominative du tableau de bord (R29) : en ligne, calculée par le
/// serveur avec ses exports.
abstract class EnrollmentDirectoryRepository {
  Future<Either<Failure, StudentDirectoryPage>> students(
    StudentDirectoryQuery query,
  );

  Future<Either<Failure, CashReportFile>> export(
    StudentDirectoryQuery query,
    CashReportFormat format,
  );

  /// Date du passage en « Non réinscrit » (`yyyy-MM-dd`, ou `null`).
  Future<Either<Failure, Unit>> setReenrollmentDeadline(
    String academicYearId,
    String? deadline,
  );

  /// Classeur des élèves en attente de réinscription (R31) ; [query] pose
  /// les paramètres de la liste « À relancer » à l'écran (statut, classe).
  Future<Either<Failure, CashReportFile>> pendingReenrollmentXlsx([
    PendingReenrollmentQuery? query,
  ]);
}
