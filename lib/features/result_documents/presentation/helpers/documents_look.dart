import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'allure et les mots d'un document : icône, encre, nom, description.
abstract final class DocumentsLook {
  static IconData icon(ResultDocumentKind kind) => switch (kind) {
    ResultDocumentKind.bulletins => Icons.description_outlined,
    ResultDocumentKind.fiche => Icons.grid_view_outlined,
    ResultDocumentKind.palmares => Icons.workspace_premium_outlined,
    ResultDocumentKind.cotes => Icons.grid_on_outlined,
    ResultDocumentKind.classement => Icons.checklist_rounded,
    ResultDocumentKind.evolution => Icons.trending_up_rounded,
    ResultDocumentKind.prix => Icons.emoji_events_outlined,
  };

  static Color ink(ResultDocumentKind kind) => switch (kind) {
    ResultDocumentKind.bulletins => AppColors.docBulletins,
    ResultDocumentKind.fiche => AppColors.docFiche,
    ResultDocumentKind.palmares => AppColors.docPalmares,
    ResultDocumentKind.cotes => AppColors.docCotes,
    ResultDocumentKind.classement => AppColors.docClassement,
    ResultDocumentKind.evolution => AppColors.docEvolution,
    ResultDocumentKind.prix => AppColors.docPrix,
  };

  /// Le fond d'une icône, et celui d'une carte choisie.
  static Color soft(ResultDocumentKind kind) =>
      Color.alphaBlend(ink(kind).withValues(alpha: 0.12), Colors.white);

  static Color wash(ResultDocumentKind kind) =>
      Color.alphaBlend(ink(kind).withValues(alpha: 0.08), Colors.white);

  static String label(AppLocalizations l10n, ResultDocumentKind kind) =>
      switch (kind) {
        ResultDocumentKind.bulletins => l10n.docKindBulletins,
        ResultDocumentKind.fiche => l10n.docKindFiche,
        ResultDocumentKind.palmares => l10n.docKindPalmares,
        ResultDocumentKind.cotes => l10n.docKindCotes,
        ResultDocumentKind.classement => l10n.docKindClassement,
        ResultDocumentKind.evolution => l10n.docKindEvolution,
        ResultDocumentKind.prix => l10n.docKindPrix,
      };

  static String note(
    AppLocalizations l10n,
    ResultDocumentKind kind,
    String unit,
  ) => switch (kind) {
    ResultDocumentKind.bulletins => l10n.docKindBulletinsNote,
    ResultDocumentKind.fiche => l10n.docKindFicheNote,
    ResultDocumentKind.palmares => l10n.docKindPalmaresNote,
    ResultDocumentKind.cotes => l10n.docKindCotesNote,
    ResultDocumentKind.classement => l10n.docKindClassementNote,
    ResultDocumentKind.evolution => l10n.docKindEvolutionNote(unit),
    ResultDocumentKind.prix => l10n.docKindPrixNote,
  };

  static String scope(AppLocalizations l10n, ResultDocumentScope scope) =>
      switch (scope) {
        ResultDocumentScope.school => l10n.docScopeSchool,
        ResultDocumentScope.cycle => l10n.docScopeCycle,
        ResultDocumentScope.level => l10n.docScopeLevel,
        ResultDocumentScope.classroom => l10n.docScopeClassroom,
        ResultDocumentScope.student => l10n.docScopeStudent,
      };

  /// « Bulletins · 2ème trimestre », « Fiches d'évolution ».
  static String title(AppLocalizations l10n, ResultDocument document) => [
    label(l10n, document.choice.kind),
    ?document.cibleLabel,
    ?document.partial,
  ].join(' · ');

  /// Un refus ou un échec, dit en mots simples.
  static String failure(AppLocalizations l10n, Failure? failure, String unit) =>
      switch (failure) {
        NetworkFailure() => l10n.docErrorOffline,
        UnauthorizedFailure() => l10n.docErrorForbidden,
        ResultDocumentRunningFailure() => l10n.docErrorBusy,
        ResultDocumentExpiredFailure() => l10n.docErrorExpired,
        TooManyRequestsFailure() => l10n.docErrorOpenBusy,
        NotFoundFailure() => l10n.docErrorNotFound,
        ApiValidationFailure(:final detailCode) => switch (detailCode) {
          'NO_STUDENT' => l10n.docErrorNoStudent,
          'TARGET_NOT_STARTED' => l10n.docErrorNotStarted,
          'SCOPE_NOT_OFFERED' ||
          'CIBLE_NOT_OFFERED' => l10n.docErrorNotOffered(unit),
          'STUDENT_NOT_IN_CLASSROOM' => l10n.docErrorNotFound,
          _ => l10n.docErrorAny,
        },
        _ => l10n.docErrorAny,
      };
}
