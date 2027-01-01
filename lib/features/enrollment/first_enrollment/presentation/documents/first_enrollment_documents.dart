import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_dialog.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_documents_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_order.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/documents/first_enrollment_document_error.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les documents de la liste (I10, L8) : composés par le serveur, montrés
/// dans la visionneuse partagée qui garde les octets reçus (un PDF de liste
/// consomme un numéro LN, basculer de format n'en brûle pas un autre).
class FirstEnrollmentDocuments {
  final BuildContext context;

  const FirstEnrollmentDocuments(this.context);

  FirstEnrollmentDocumentsRepository get _repository =>
      getIt<FirstEnrollmentDocumentsRepository>();

  /// Toute la liste, sur la question de l'écran.
  Future<void> exportList(
    FirstEnrollmentQuery query,
    FirstEnrollmentViewData view,
    CashReportFormat format,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final missing = view.draftMatches + view.unsentMatches;
    return _view(
      title: l10n.feExportTitle(
        FirstEnrollmentListLook.of(query.list, l10n).label,
      ),
      reference: [
        l10n.feExportReference,
        if (missing > 0) l10n.feExportNotIncluded(missing),
      ].join(' · '),
      format: format,
      load: (f) =>
          _repository.listExport(query, pdf: f == CashReportFormat.pdf),
    );
  }

  /// L'Excel des élèves cochés, dans l'ordre du tri.
  Future<void> exportSelection(
    List<FirstEnrollmentRow> rows,
    FirstEnrollmentSort sort,
  ) {
    final l10n = AppLocalizations.of(context)!;
    // Le serveur ne connaît pas encore une inscription restée sur la
    // tablette : il l'omet sans le dire (contrat §1, mention de l'export).
    final unsent = rows.where((r) => r.isUnsynced).length;
    return _view(
      title: l10n.feExportSelectionTitle,
      reference: [
        l10n.feSelectedCount(rows.length),
        if (unsent > 0) l10n.feSelectionUnsentNote(unsent),
      ].join(' · '),
      format: CashReportFormat.xlsx,
      singleFormat: true,
      load: (_) => _repository.selectionExport([
        for (final r in rows) r.enrollmentId,
      ], sort),
    );
  }

  /// Les fiches des élèves cochés, dans l'ordre de l'écran ([sort]) et non
  /// dans celui où on les a cochés. Les dossiers pas encore envoyés, et ceux
  /// du web encore en cours (avenant 3), sont retirés avec un message.
  Future<void> printSheets(
    List<FirstEnrollmentRow> rows,
    FirstEnrollmentSort sort,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final waiting = rows.where((r) => r.isUnsynced).length;
    final inProgress = rows
        .where((r) => !r.isDraft && !r.isUnsynced && !r.isCompleted)
        .length;
    final printable = [
      for (final r in rows)
        if (r.isPrintable) r,
    ]..sort(FirstEnrollmentOrder.of(sort));
    final removed = [
      if (waiting > 0) l10n.feSheetsWaitingSync(waiting),
      if (inProgress > 0) l10n.feSheetsNotCompleted(inProgress),
    ];
    if (removed.isNotEmpty) {
      AppSnackBar.showWarning(context, removed.join(' · '));
    }
    if (printable.isEmpty) return;
    final names = {for (final r in printable) r.enrollmentId: _name(r)};
    await _view(
      title: l10n.feSheetsTitle,
      reference: l10n.feSheetsReference(printable.length),
      format: CashReportFormat.pdf,
      singleFormat: true,
      namesOf: (ids) => [for (final id in ids) names[id] ?? id].join(', '),
      load: (_) =>
          _repository.sheets([for (final r in printable) r.enrollmentId]),
    );
  }

  /// La fiche d'un élève : la route unitaire, qui garde la fiche hors ligne.
  Future<void> printOne(FirstEnrollmentRow row, String academicYearId) =>
      printSheet(
        enrollmentId: row.enrollmentId,
        studentId: row.studentId,
        academicYearId: academicYearId,
      );

  /// La fiche d'un dossier — aussi depuis l'écran de fin de l'assistant.
  Future<void> printSheet({
    required String enrollmentId,
    required String studentId,
    required String academicYearId,
  }) => showEditiqueEnrollmentSheetDialog(
    context,
    enrollmentId: enrollmentId,
    studentId: studentId,
    academicYearId: academicYearId,
  );

  static String _name(FirstEnrollmentRow r) => PersonNameFormat.full(
    lastName: r.lastName,
    surname: r.surname,
    firstName: r.firstName,
  );

  Future<void> _view({
    required String title,
    required String reference,
    required CashReportFormat format,
    required Future<Either<Failure, PrintableDocument>> Function(
      CashReportFormat format,
    )
    load,
    bool singleFormat = false,
    String Function(List<String> ids)? namesOf,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    // Le numéro LN vient de `X-Document-Number`, jamais du nom de fichier.
    String? number;
    return showEteeloAdaptiveDialog<void>(
      context: context,
      builder: (_) => CashReportViewer(
        reportId: reference,
        title: title,
        initialFormat: format,
        singleFormat: singleFormat,
        subtitleBuilder: (file) {
          final shown = file?.format == CashReportFormat.pdf ? number : null;
          return shown == null
              ? reference
              : '${l10n.feExportReferenceNumber(shown)} · $reference';
        },
        errorBuilder: (failure, retry) => FirstEnrollmentDocumentError(
          failure: failure,
          onRetry: retry,
          namesOf: namesOf,
        ),
        loader: (f) async => (await load(f)).map((d) {
          if (f == CashReportFormat.pdf) number = d.reference;
          return CashReportFile(
            bytes: d.bytes,
            fileName: d.fileName,
            format: f,
          );
        }),
      ),
    );
  }
}
