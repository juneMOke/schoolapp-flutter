import 'dart:async';

import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le chemin d'une liste : demandée au serveur, annoncée, puis ouverte dans la
/// visionneuse partagée (imprimer, enregistrer, partager).
abstract final class ListsDownload {
  /// Ce qui empêche de demander, avant tout envoi ; `null` : rien.
  static String? obstacle(
    BuildContext context,
    AppLocalizations l10n,
    int classrooms,
  ) {
    if (ListsEnv.isOffline(context)) return l10n.clsListOfflineDownload;
    if (classrooms == 0) return l10n.clsListFailEmpty;
    if (classrooms > ClassListRequest.maxClassrooms) {
      return l10n.clsListFailTooMany;
    }
    return null;
  }

  /// Le bouton d'une carte : la liste simple, sans fenêtre.
  static Future<void> quick(
    BuildContext context,
    ListsEnv env,
    BoardClass classroom,
    ClassListFormat format, {
    required VoidCallback onRetry,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final blocked = obstacle(context, l10n, 1);
    if (blocked != null) {
      AppSnackBar.showWarning(context, blocked);
      return;
    }
    final result = await getIt<ClassListsRepository>().download(
      ClassListRequest(
        academicYearId: env.academicYearId,
        classroomIds: [classroom.id],
        options: ClassListOptions.initial(
          personal: env.personal,
          format: format,
        ),
      ),
    );
    if (!context.mounted) return;
    await result.fold(
      (failure) async => failure is ClassListHeldFailure
          ? AppSnackBar.showWarning(context, message(l10n, failure))
          : AppSnackBar.showError(
              context,
              message(l10n, failure),
              // Le serveur compose déjà un autre document : à la personne de
              // relancer, jamais à l'écran.
              onRetry: failure is TooManyRequestsFailure ? onRetry : null,
              retryLabel: l10n.clsListRetry,
            ),
      // Le bouton se libère dès que le document s'ouvre.
      (document) async =>
          unawaited(show(context, env, document, classroom.name, format)),
    );
  }

  static Future<void> show(
    BuildContext context,
    ListsEnv env,
    PrintableDocument document,
    String name,
    ClassListFormat format,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final pdf = format == ClassListFormat.pdf;
    AppSnackBar.showSuccess(
      context,
      pdf ? l10n.clsListDonePdf(name) : l10n.clsListDoneXlsx(name),
    );
    final file = CashReportFile(
      bytes: document.bytes,
      fileName: document.fileName,
      format: pdf ? CashReportFormat.pdf : CashReportFormat.xlsx,
    );
    return showEteeloAdaptiveDialog<void>(
      context: context,
      builder: (_) => CashReportViewer(
        reportId: document.fileName,
        title: name,
        initialFormat: file.format,
        singleFormat: true,
        subtitleBuilder: (_) => document.fileName,
        pdfPreviewBuilder: env.pdfPreviewBuilder,
        loader: (_) async => Right(file),
      ),
    );
  }

  static String message(AppLocalizations l10n, Failure failure) =>
      switch (failure) {
        ClassListHeldFailure(:final students) => l10n.clsListHeld(students),
        UnauthorizedFailure() => l10n.clsListFailForbidden,
        InvalidCredentialsFailure() => l10n.clsListFailSession,
        ApiValidationFailure(detailCode: 'LIST_EMPTY') => l10n.clsListFailEmpty,
        NotFoundFailure() => l10n.clsListFailUnknown,
        TooManyRequestsFailure() => l10n.clsListFailBusy,
        NetworkFailure() => l10n.clsListOfflineDownload,
        _ => l10n.clsListFailServer,
      };
}
