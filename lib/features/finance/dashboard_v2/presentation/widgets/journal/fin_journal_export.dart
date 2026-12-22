import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/error/report_line_cap.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/states/fin_dash_results_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// PDF ou Excel du journal, **composé par le serveur** sur la question
/// affichée (règle 14, I10). Un PDF consomme un numéro de pièce : il ne se
/// rejoue jamais seul ; le 429 et le plafond de lignes se disent (v1).
Future<bool> openFinJournalExport(
  BuildContext context, {
  required FinDashboardRepository repository,
  required FinDashWindow window,
  required FinJournalFilter filter,
  required CashReportFormat format,
}) async {
  var ready = false;
  FocusManager.instance.primaryFocus?.unfocus();
  await showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return CashReportViewer(
        reportId: l10n.finDashExportReference,
        title: l10n.finDashExportTitle,
        initialFormat: format,
        subtitleBuilder: (file) {
          final number = file?.format == CashReportFormat.pdf
              ? ContentDispositionParser.documentNumber(file?.fileName)
              : null;
          return number == null
              ? l10n.finDashExportReference
              : l10n.finDashExportReferenceNumber(number);
        },
        errorBuilder: (failure, retry) =>
            FinJournalExportErrorState(failure: failure, onRetry: retry),
        loader: (format) async {
          final file = await repository.export(window, filter, format);
          ready = ready || file.isRight();
          return file;
        },
      );
    },
  );
  return ready;
}

/// Les refus nommés de l'export : trop de lignes pour le PDF (l'Excel n'a
/// pas de plafond), un rendu déjà en cours ; le reste suit l'anatomie commune.
class FinJournalExportErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const FinJournalExportErrorState({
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
        title: l10n.finDashExportFailed,
        message: l10n.finDashExportTooLarge(cap.lines, cap.cap),
      );
    }
    if (failure case TooManyRequestsFailure(:final retryAfter)) {
      return EteeloErrorResult(
        type: EteeloErrorType.unknown,
        title: l10n.finDashExportFailed,
        message: l10n.finDashExportBusy(
          (retryAfter ?? AppConstants.feesExportRetryFallback).inSeconds,
        ),
      );
    }
    return FinDashResultsErrorState(failure: failure, onRetry: onRetry);
  }
}
