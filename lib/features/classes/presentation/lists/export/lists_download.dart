import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/board_lookup.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/preview_table.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef ListsFetched = ({
  Either<Failure, PrintableDocument> result,

  /// L'écran ne montrait pas la même liste au moment de la demande.
  bool changed,
});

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

  /// Demande le document et relit les classes : l'envoi de la file a pu
  /// changer ce que l'écran montrait.
  static Future<ListsFetched> fetch(
    ClassesBoardCubit boards,
    ListsEnv env,
    List<String> classroomIds,
    ClassListOptions options, {
    ClassListCancel? cancel,
  }) async {
    final before = _printed(boards, classroomIds, options);
    final result = await getIt<ClassListsRepository>().download(
      ClassListRequest(
        academicYearId: env.academicYearId,
        classroomIds: classroomIds,
        options: options,
      ),
      cancel: cancel,
    );
    if (result.isLeft()) return (result: result, changed: false);
    await boards.refresh();
    return (
      result: result,
      changed: before != _printed(boards, classroomIds, options),
    );
  }

  /// Ce que le document dirait de ces classes, tel que l'écran les connaît.
  static String _printed(
    ClassesBoardCubit boards,
    List<String> ids,
    ClassListOptions options,
  ) => [
    for (final c in options.printable(
      boards.state.board?.classesOf(ids) ?? const [],
    ))
      [
        c.name,
        PreviewTable.subtitle(c),
        ...PreviewTable.of(options, c).rows.map((row) => row.join('|')),
      ].join('\n'),
  ].join('\n\n');

  /// Le bouton d'une carte : la liste simple, sans fenêtre.
  ///
  /// [isHere] : l'accueil est encore à l'écran. Sinon le document attend un
  /// geste au lieu de s'ouvrir par-dessus autre chose.
  static Future<void> quick(
    BuildContext context,
    ListsEnv env,
    BoardClass classroom,
    ClassListFormat format, {
    required VoidCallback onRetry,
    required bool Function() isHere,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final blocked = obstacle(context, l10n, 1);
    if (blocked != null) {
      AppSnackBar.showWarning(context, blocked);
      return;
    }
    final boards = context.read<ClassesBoardCubit>();
    final (:result, :changed) = await fetch(boards, env, [
      classroom.id,
    ], ClassListOptions.initial(personal: env.personal, format: format));
    if (!context.mounted) return;
    result.fold(
      (failure) {
        final text = message(l10n, failure, boards.state.board);
        if (failure is ClassListHeldFailure) {
          AppSnackBar.showWarning(context, text);
          return;
        }
        AppSnackBar.showError(
          context,
          text,
          // Le serveur compose déjà un autre document, ou tarde : à la
          // personne de relancer, jamais à l'écran.
          onRetry:
              failure is TooManyRequestsFailure ||
                  failure is UncertainOutcomeFailure
              ? onRetry
              : null,
          retryLabel: l10n.clsListRetry,
        );
      },
      (document) {
        // Le bouton se libère dès que le document s'ouvre.
        void open() => unawaited(
          show(
            context,
            env,
            document,
            classroom.name,
            format,
            changed: changed,
          ),
        );
        if (isHere()) {
          open();
          return;
        }
        AppSnackBar.showSuccess(
          context,
          l10n.clsListReady(classroom.name),
          duration: AppSnackBar.undoDuration,
          actionLabel: l10n.clsListOpenFile,
          onAction: () {
            if (context.mounted) open();
          },
        );
      },
    );
  }

  static Future<void> show(
    BuildContext context,
    ListsEnv env,
    PrintableDocument document,
    String name,
    ClassListFormat format, {
    required bool changed,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final pdf = format == ClassListFormat.pdf;
    if (changed) {
      AppSnackBar.showInfo(context, l10n.clsListListChanged(name));
    } else {
      AppSnackBar.showSuccess(
        context,
        pdf ? l10n.clsListDonePdf(name) : l10n.clsListDoneXlsx(name),
      );
    }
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

  static String message(
    AppLocalizations l10n,
    Failure failure,
    ClassesBoard? board,
  ) => switch (failure) {
    ClassListHeldFailure() => _held(l10n, failure, board),
    UnauthorizedFailure() => l10n.clsListFailForbidden,
    InvalidCredentialsFailure() => l10n.clsListFailSession,
    ApiValidationFailure(detailCode: 'LIST_EMPTY') => l10n.clsListFailEmpty,
    NotFoundFailure() => l10n.clsListFailUnknown,
    TooManyRequestsFailure() => l10n.clsListFailBusy,
    UncertainOutcomeFailure() => l10n.clsListFailTimeout,
    NetworkFailure() => l10n.clsListOfflineDownload,
    _ => l10n.clsListFailServer,
  };

  static String _held(
    AppLocalizations l10n,
    ClassListHeldFailure failure,
    ClassesBoard? board,
  ) => [
    if (failure.students > 0) l10n.clsListHeld(failure.students),
    if (failure.foreignClassroomIds.isNotEmpty)
      l10n.clsListHeldForeign(
        [
          for (final c
              in board?.classesOf(failure.foreignClassroomIds) ??
                  const <BoardClass>[])
            c.name,
        ].join(', '),
      ),
  ].join('\n');
}
