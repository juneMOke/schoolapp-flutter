import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Finances ▸ Tableau de bord v2 (contrat Finances v2 §3) : tout est calculé
/// par le serveur. Hors ligne, la dernière photo datée de la même question,
/// scopée école et année.
abstract class FinDashboardRepository {
  /// Sous `finance.stats.read`.
  Future<Either<Failure, FinDashboard>> dashboard(
    String academicYearId,
    FinDashWindow window,
  );

  /// Sous `finance.stats.read` **et** `finance.payment.read` : peut rendre un
  /// 403 là où [dashboard] réussit.
  Future<Either<Failure, FinJournalPage>> journal(
    String academicYearId,
    FinDashWindow window,
    FinJournalFilter filter, {
    required int page,
    required int size,
  });

  /// PDF (pièce RP, numérotée à chaque appel ; 429, `REPORT_LINE_CAP`) ou
  /// classeur, sur exactement les mêmes paramètres que le journal.
  Future<Either<Failure, CashReportFile>> export(
    FinDashWindow window,
    FinJournalFilter filter,
    CashReportFormat format,
  );
}
