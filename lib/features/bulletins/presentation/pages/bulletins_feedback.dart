import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'écran dit après un geste : le PDF à imprimer, ou pourquoi il
/// n'est pas venu ; le compte d'une remise.
abstract final class BulletinsFeedback {
  static void onPrint(BuildContext context, BulletinPrintState state) {
    final l10n = AppLocalizations.of(context)!;
    final refus = state.refus;
    if (refus != null || state.error != null) {
      AppSnackBar.showError(context, switch (refus) {
        BulletinPrintRefus.rienDeScelle => l10n.bulletinsNothingSealed,
        BulletinPrintRefus.selectionNonScellee =>
          l10n.bulletinsSelectionNotSealed,
        BulletinPrintRefus.aucunEleve => l10n.bulletinsNoStudentToPrint,
        null => switch (state.error) {
          ResultatsErrorType.forbidden => l10n.resultatsDocumentForbidden,
          ResultatsErrorType.busy => l10n.resultatsDocumentBusy,
          _ => l10n.bulletinsPrintFailed,
        },
      });
      return;
    }
    final document = state.document;
    if (document == null) return;
    unawaited(
      showEteeloDocumentViewer(
        context,
        title: l10n.bulletinsViewerTitle,
        document: document,
      ),
    );
  }

  /// Pourquoi une remise n'a pas été enregistrée.
  static String remiseError(
    AppLocalizations l10n,
    BulletinsRemiseState state,
  ) => state.error == ResultatsErrorType.forbidden
      ? l10n.bulletinsRemiseForbidden
      : l10n.bulletinsRemiseFailed;

  /// Pourquoi le geste n'a rien changé à ce bulletin ; `null` : il a abouti.
  static String? refusOf(
    AppLocalizations l10n,
    BulletinsRemiseState state,
    String bulletinId,
  ) => state.error != null
      ? remiseError(l10n, state)
      : switch (state.refusDe(bulletinId)) {
          RemiseLigneStatut.notToday => l10n.bulletinsRemiseNotToday(1),
          RemiseLigneStatut.rejected => l10n.bulletinsRemiseRefused(1),
          _ => null,
        };

  static void onRemise(BuildContext context, BulletinsRemiseState state) {
    final l10n = AppLocalizations.of(context)!;
    final resultat = state.resultat;
    final annuler = state.geste == RemiseGeste.annuler;
    final faites = resultat?.appliquees ?? 0;
    final refusees = resultat?.refusees ?? 0;
    final notToday =
        resultat?.lignes
            .where((l) => l.statut == RemiseLigneStatut.notToday)
            .length ??
        0;
    if (state.error != null) {
      AppSnackBar.showError(
        context,
        [
          if (faites > 0)
            annuler
                ? l10n.bulletinsRemiseCancelled(faites)
                : l10n.bulletinsRemiseDone(faites),
          remiseError(l10n, state),
        ].join(' '),
      );
      return;
    }
    final message = [
      annuler
          ? l10n.bulletinsRemiseCancelled(faites)
          : l10n.bulletinsRemiseDone(faites),
      if (notToday > 0) l10n.bulletinsRemiseNotToday(notToday),
      if (refusees - notToday > 0)
        l10n.bulletinsRemiseRefused(refusees - notToday),
    ].join(' ');
    if (refusees > 0) {
      AppSnackBar.showWarning(context, message);
    } else {
      AppSnackBar.showSuccess(context, message);
    }
  }
}
