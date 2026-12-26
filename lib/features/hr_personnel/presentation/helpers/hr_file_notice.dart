import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_file_change.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'accusé au retour d'une fiche : ce qui a changé, et où en est la donnée
/// (spec R16).
abstract final class HrFileNotice {
  /// Les agents dont la fiche ouverte a déjà annoncé ce qui a changé.
  static final Set<String> _said = {};

  /// Une fiche s'ouvre : rien n'y a encore été dit.
  static void opening() => _said.clear();

  /// La fiche de [memberId] vient de l'annoncer elle-même.
  static void said(String memberId) => _said.add(memberId);

  /// Annonce [change] au retour — sauf si la fiche l'a déjà dit : le même
  /// message deux fois se lirait comme deux enregistrements.
  static void show(
    BuildContext context,
    HrFileChange change, {
    required bool online,
  }) {
    if (_said.remove(change.member.id)) return;
    AppSnackBar.showSuccess(
      context,
      message(AppLocalizations.of(context)!, change, online: online),
      duration: AppMotion.returnNoticeHold,
    );
  }

  /// Où en est une pièce qui vient d'être versée.
  static String documentDetail(AppLocalizations l10n, {required bool online}) =>
      online ? l10n.hrFileDocumentSending : l10n.hrFileDocumentStored;

  /// [justWritten] : l'écriture vient d'avoir lieu — un contrat attend même
  /// quand la fiche, elle, est déjà au serveur.
  static String message(
    AppLocalizations l10n,
    HrFileChange change, {
    required bool online,
    bool justWritten = false,
  }) {
    final number = change.member.hasProvisionalNumber
        ? change.member.provisionalNumber
        : null;
    final (String title, String detail) = switch (change) {
      HrFileAdded(:final member) => (
        l10n.hrFileAdded(member.fullName),
        online || number == null
            ? _saved(l10n, online)
            : l10n.hrFileSavedProvisional(number),
      ),
      HrFileUpdated() => (l10n.hrFileUpdated, _saved(l10n, online)),
      HrFileDocumentFiled(:final label) => (
        l10n.hrFileDocumentAdded(label),
        documentDetail(l10n, online: online),
      ),
    };
    // Déjà au serveur quand la fiche se referme : rien n'attend plus.
    final arrived =
        !justWritten &&
        change is! HrFileDocumentFiled &&
        change.member.syncState == RecordSyncState.synced;
    return arrived ? title : '$title\n$detail';
  }

  static String _saved(AppLocalizations l10n, bool online) =>
      online ? l10n.hrFileSavedOnline : l10n.hrFileSavedOffline;
}
