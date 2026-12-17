import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_attachments_read.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/widgets/suspension_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux lignes d'un évènement de l'historique (R14, §7) : le titre, puis
/// « 5 septembre 2026 à 15h45 · Bofunda Alain » (le nom tel que le serveur
/// le rend, contrat §2.8 ; absent, « · … » se tait).
///
/// Un geste de cette tablette (`mine`, R7) se dit « aujourd'hui à 15h45 ·
/// Vous ».
class DossierHistoryTexts {
  final AppLocalizations l10n;

  /// L'horloge, pour « aujourd'hui » ; `DateTime.now` par défaut.
  final DateTime Function()? _now;

  const DossierHistoryTexts(this.l10n, {DateTime Function()? now}) : _now = now;

  String title(DossierHistoryEntry e) => switch (e.kind) {
    DossierHistoryKind.confirmed => l10n.pdHistConfirmed,
    DossierHistoryKind.recordedIncomplete => l10n.pdHistRecordedIncomplete,
    DossierHistoryKind.edited => l10n.pdHistEdited(
      e.sections.map((s) => s.word(l10n)).join(', '),
    ),
    DossierHistoryKind.classChanged => l10n.pdHistClassChanged,
    DossierHistoryKind.deactivated => l10n.pdHistDeactivated,
    DossierHistoryKind.reactivated => l10n.pdHistReactivated,
    DossierHistoryKind.photoAdded => l10n.pdHistPhoto,
    DossierHistoryKind.documentAdded => l10n.pdHistDocument(
      e.documentKind == null
          ? l10n.pdEmpty
          : DossierAttachmentsRead.titleOf(l10n, e.documentKind!),
    ),
    DossierHistoryKind.feeReceived => l10n.pdHistFee(
      DossierTexts.money(e.amountCents ?? 0, e.currency ?? ''),
    ),
  };

  String sub(DossierHistoryEntry e) {
    final texts = DossierTexts(l10n);
    final author = e.author;
    final parts = <String>[
      // « Enregistré à compléter » dit ses manques au lieu de la date.
      if (e.kind == DossierHistoryKind.recordedIncomplete &&
          e.missing.isNotEmpty)
        l10n.pdHistMissing(e.missing.map((g) => g.word(l10n)).join(', '))
      else
        _when(e, texts),
      if (e.kind == DossierHistoryKind.deactivated) ?_reason(e.reason),
      if (e.kind == DossierHistoryKind.feeReceived)
        l10n.pdHistCashier
      else if (e.mine)
        l10n.pdHistYou
      else if (author != null && author.hasName)
        author.name!.trim(),
      if (e.pending) l10n.pdHistPending,
    ];
    return parts.join(' · ');
  }

  String _when(DossierHistoryEntry e, DossierTexts texts) {
    final now = _now?.call() ?? DateTime.now();
    if (e.mine && !e.dateOnly && DossierTexts.sameLocalDay(e.at, now)) {
      return l10n.pdHistTodayAt(texts.time(e.at));
    }
    return texts.when(e.at, dateOnly: e.dateOnly);
  }

  String? _reason(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return null;
    return SuspensionReason.fromWire(value)?.label(l10n) ?? value;
  }

  static IconData iconOf(DossierHistoryKind kind) => switch (kind) {
    DossierHistoryKind.confirmed => Icons.person_add_alt_outlined,
    DossierHistoryKind.recordedIncomplete => Icons.error_outline_rounded,
    DossierHistoryKind.edited => Icons.edit_outlined,
    DossierHistoryKind.classChanged => Icons.swap_horiz_rounded,
    DossierHistoryKind.deactivated => Icons.person_remove_outlined,
    DossierHistoryKind.reactivated => Icons.person_outline_rounded,
    DossierHistoryKind.photoAdded => Icons.photo_camera_outlined,
    DossierHistoryKind.documentAdded => Icons.attach_file_rounded,
    DossierHistoryKind.feeReceived => Icons.payments_outlined,
  };

  static Color toneOf(DossierHistoryKind kind) => switch (kind) {
    DossierHistoryKind.confirmed => AppColors.bleuArdoise,
    DossierHistoryKind.recordedIncomplete => AppColors.gestureWarn,
    DossierHistoryKind.edited => AppColors.info,
    DossierHistoryKind.classChanged => AppColors.info,
    DossierHistoryKind.deactivated => AppColors.gestureNeutral,
    DossierHistoryKind.reactivated => AppColors.gestureOk,
    DossierHistoryKind.photoAdded => AppColors.bleuArdoise,
    DossierHistoryKind.documentAdded => AppColors.asstStepAttachments,
    DossierHistoryKind.feeReceived => AppColors.gestureOk,
  };
}
