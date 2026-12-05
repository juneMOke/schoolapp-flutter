import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Frais scolaires ▸ Tableau de bord — 100 % en ligne, rien n'est mis en cache.
abstract class FeesDashboardRepository {
  /// Les chiffres de la fenêtre, sous `finance.stats.read`.
  Future<Either<Failure, FeesDashboard>> dashboard(TillWindow window);

  /// La liste filtrée. ⚠️ Peut échouer en **403** là où [dashboard] réussit :
  /// les noms demandent en plus `finance.payment.read`.
  Future<Either<Failure, FeesPaymentsPage>> payments(
    TillWindow window,
    FeesPaymentsFilter filter, {
    required int page,
    required int size,
  });

  /// L'export de la liste, **sur exactement les mêmes filtres**. Le PDF est une
  /// pièce numérotée non archivée : deux appels, deux numéros. Échecs nommés :
  /// 400 `REPORT_LINE_CAP`, 403, 429 (`Retry-After`).
  Future<Either<Failure, CashReportFile>> export(
    TillWindow window,
    FeesPaymentsFilter filter,
    CashReportFormat format,
  );
}
