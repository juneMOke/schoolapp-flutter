import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/exports/recovery_export_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre un export du tableau de bord dans la visionneuse partagée (aperçu,
/// partage, enregistrement). Le document est composé par le serveur sur les
/// paramètres de l'écran (règle 14) ; la visionneuse garde les octets reçus
/// et ne redemande pas en changeant d'onglet : un PDF consomme un numéro de
/// pièce.
Future<void> openInsTdbExport(
  BuildContext context, {
  required String title,
  required String reference,
  required CashReportFormat format,
  required Future<Either<Failure, CashReportFile>> Function(
    CashReportFormat format,
  )
  loader,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return CashReportViewer(
        reportId: reference,
        title: title,
        initialFormat: format,
        subtitleBuilder: (file) {
          final number = file?.format == CashReportFormat.pdf
              ? ContentDispositionParser.documentNumber(file?.fileName)
              : null;
          return number == null
              ? reference
              : l10n.insTdbExportRefNumber(number);
        },
        errorBuilder: (failure, retry) =>
            RecoveryExportErrorState(failure: failure, onRetry: retry),
        loader: loader,
      );
    },
  );
}
