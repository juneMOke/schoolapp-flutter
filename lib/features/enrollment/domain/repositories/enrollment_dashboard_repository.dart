import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Le tableau de bord v2 des inscriptions : une seule source, le serveur
/// (règle 14). Seule la vue d'ensemble a une photo hors ligne, datée.
abstract class EnrollmentDashboardRepository {
  /// Le serveur d'abord ; la dernière photo de l'année [academicYearId]
  /// quand, et seulement quand, le réseau manque. Un 401, un 403 ou un 500
  /// ne se replient jamais sur la photo.
  Future<Either<Failure, EnrollmentOverview>> overview(String academicYearId);

  /// Les brouillons commencés sur cette tablette (décision 2) ; lecture
  /// locale, jamais en échec : 0 si la base ne répond pas.
  Future<int> deviceDrafts(String academicYearId);

  Future<Either<Failure, EnrollmentRhythm>> rhythm(RhythmPeriod period);

  /// `Right(null)` quand l'école n'a pas de réinscription à suivre (mode case
  /// à cocher, ou pas d'année précédente).
  Future<Either<Failure, ReenrollmentOverview?>> reenrollment();

  Future<Either<Failure, PendingReenrollmentPage>> pendingReenrollment(
    PendingReenrollmentQuery query,
  );

  Future<Either<Failure, CashReportFile>> classesExport(
    CashReportFormat format,
  );
}
