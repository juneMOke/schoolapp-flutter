import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre le palmarès imprimé (pièce PA, P15) ou son Excel (P16) dans la
/// visionneuse PDF | Excel partagée. ⚠️ Chaque PDF consomme un numéro de
/// pièce : chaque format n'est demandé qu'une fois par ouverture.
Future<void> openPalmaresProclamation(
  BuildContext context, {
  required String academicYearId,
  required ResultsQuestion question,
  required String title,
  CashReportFormat format = CashReportFormat.pdf,
}) {
  final repository = GetIt.instance<PalmaresRepository>();
  return _open(
    context,
    title: title,
    format: format,
    pdf: () => repository.proclamationPdf(academicYearId, question),
    xlsx: () async => (await repository.proclamationXlsx(
      academicYearId,
      question,
    )).map((s) => (bytes: s.bytes, fileName: s.fileName)),
  );
}

Future<void> _open(
  BuildContext context, {
  required String title,
  required CashReportFormat format,
  required Future<Either<Failure, PrintableDocument>> Function() pdf,
  Future<Either<Failure, ({Uint8List bytes, String fileName})>> Function()?
  xlsx,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final l10n = AppLocalizations.of(context)!;
  return showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (_) => CashReportViewer(
      reportId: l10n.rplDocumentReference,
      title: title,
      initialFormat: format,
      subtitleBuilder: (file) {
        final number = file?.format == CashReportFormat.pdf
            ? ContentDispositionParser.documentNumber(file?.fileName)
            : null;
        return number == null
            ? l10n.rplDocumentReference
            : l10n.rplDocumentReferenceNumber(number);
      },
      errorBuilder: (failure, retry) =>
          ClassResultsErrorState(failure: failure, onRetry: retry),
      loader: (wanted) async {
        if (wanted == CashReportFormat.pdf || xlsx == null) {
          final result = await pdf();
          return result.map(
            (d) => CashReportFile(
              bytes: d.bytes,
              fileName: d.fileName,
              format: CashReportFormat.pdf,
            ),
          );
        }
        final result = await xlsx();
        return result.map(
          (s) => CashReportFile(
            bytes: s.bytes,
            fileName: s.fileName,
            format: wanted,
          ),
        );
      },
    ),
  );
}
