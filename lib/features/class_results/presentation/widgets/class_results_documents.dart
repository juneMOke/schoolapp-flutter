import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre le classement de la sélection (C22, I4) dans la visionneuse
/// PDF | Excel partagée : imprimer, partager, télécharger. Chaque format
/// n'est demandé qu'une fois par ouverture — le PDF `CL` consomme un numéro
/// de pièce, basculer n'en brûle pas un autre.
Future<void> openClassRanking(
  BuildContext context, {
  required String classroomId,
  required String cibleKey,
  required String title,
  required CashReportFormat format,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final repository = GetIt.instance<ClassResultsRepository>();
  final l10n = AppLocalizations.of(context)!;
  // Le numéro CL vient de l'en-tête X-Document-Number, jamais du nom de
  // fichier (`classement-{classe}-{code}.pdf`, contrat §5).
  String? number;
  return showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (_) => CashReportViewer(
      reportId: l10n.rclRankingReference,
      title: title,
      initialFormat: format,
      subtitleBuilder: (file) {
        final shown = file?.format == CashReportFormat.pdf ? number : null;
        return shown == null
            ? l10n.rclRankingReference
            : l10n.rclRankingReferenceNumber(shown);
      },
      errorBuilder: (failure, retry) =>
          ClassResultsErrorState(failure: failure, onRetry: retry),
      loader: (format) async {
        if (format == CashReportFormat.pdf) {
          final result = await repository.rankingPdf(
            classroomId: classroomId,
            cibleKey: cibleKey,
          );
          return result.map((d) {
            number = d.reference;
            return CashReportFile(
              bytes: d.bytes,
              fileName: d.fileName,
              format: format,
            );
          });
        }
        final result = await repository.rankingXlsx(
          classroomId: classroomId,
          cibleKey: cibleKey,
        );
        return result.map(
          (s) => CashReportFile(
            bytes: s.bytes,
            fileName: s.fileName,
            format: format,
          ),
        );
      },
    ),
  );
}

/// Ouvre le document reçu une fois ; un refus se dit sans quitter la fiche.
Future<void> showClassResultsDocument(
  BuildContext context,
  ClassResultsDocumentsState state,
) async {
  final l10n = AppLocalizations.of(context)!;
  final failure = state.failure;
  if (failure != null) {
    AppSnackBar.showError(context, switch (failure) {
      NetworkFailure() => l10n.rclDocumentOffline,
      TooManyRequestsFailure() => l10n.rclDocumentBusy,
      UnauthorizedFailure() => l10n.rclDocumentForbidden,
      _ => l10n.rclDocumentFailed,
    });
    return;
  }
  final document = state.document;
  if (document == null) return;
  final bulletin = state.kind == ClassResultsDocumentKind.bulletin;
  final kindTitle = bulletin
      ? (state.sealed ? l10n.rclBulletinSealed : l10n.rclBulletinProvisional)
      : l10n.rclSheetEvolution;
  await showEteeloDocumentViewer(
    context,
    title: state.studentName == null
        ? kindTitle
        : l10n.rclDocumentOf(kindTitle, state.studentName!),
    description: bulletin && !state.sealed
        ? l10n.rclBulletinProvisionalNote
        : null,
    document: document,
  );
}
