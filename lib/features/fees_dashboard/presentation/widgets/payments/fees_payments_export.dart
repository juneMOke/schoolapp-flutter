import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/error/report_line_cap.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/states/finance_stats_results_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre l'export de la liste dans la visionneuse partagée (aperçu, partage,
/// enregistrement), **sur exactement la question affichée**. Un PDF consomme
/// un numéro de pièce à chaque appel : la visionneuse garde les octets reçus
/// et ne redemande pas en changeant d'onglet.
Future<void> openFeesPaymentsExport(
  BuildContext context, {
  required TillWindow window,
  required FeesPaymentsFilter filter,
  required CashReportFormat format,
  FeesDashboardRepository? repository,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final repo = repository ?? getIt<FeesDashboardRepository>();
  return showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return CashReportViewer(
        reportId: l10n.feesExportReference,
        title: l10n.feesExportTitle,
        initialFormat: format,
        subtitleBuilder: (file) {
          final number = file?.format == CashReportFormat.pdf
              ? ContentDispositionParser.documentNumber(file?.fileName)
              : null;
          return number == null
              ? l10n.feesExportReference
              : l10n.feesExportReferenceNumber(number);
        },
        errorBuilder: (failure, retry) =>
            FeesExportErrorState(failure: failure, onRetry: retry),
        loader: (format) => repo.export(window, filter, format),
      );
    },
  );
}

/// Les refus nommés de l'export : trop de lignes pour le PDF (l'Excel n'a pas
/// de plafond), un rendu déjà en cours (il s'attend, il ne se rejoue pas), un
/// droit nominatif manquant ; le reste suit l'anatomie commune.
class FeesExportErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const FeesExportErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cap = ReportLineCap.of(failure);
    if (cap != null) {
      return EteeloErrorResult(
        type: EteeloErrorType.unknown,
        title: l10n.feesExportFailed,
        message: l10n.feesExportTooLarge(cap.lines, cap.cap),
      );
    }
    if (failure is TooManyRequestsFailure) {
      return EteeloErrorResult(
        type: EteeloErrorType.unknown,
        title: l10n.feesExportFailed,
        message: l10n.feesExportBusy,
      );
    }
    if (EteeloErrorType.fromFailure(failure) == EteeloErrorType.forbidden) {
      return EteeloErrorResult(
        type: EteeloErrorType.forbidden,
        title: l10n.feesPaymentsForbiddenTitle,
        message: l10n.feesPaymentsForbidden,
      );
    }
    return FinanceStatsResultsErrorState(failure: failure, onRetry: onRetry);
  }
}
