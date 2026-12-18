import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes de la modification (§7 « Modification », R5, Q6).
abstract final class DossierEditTexts {
  /// Le message rouge d'une section refusée.
  static String error(AppLocalizations l10n, DossierEditError error) =>
      switch (error.kind) {
        // « Il manque : nom. » — mots et ordre de l'assistant.
        DossierEditErrorKind.missing => assistantIssueMessage(
          l10n,
          error.issues,
          blockedByConfirm: false,
        ),
        DossierEditErrorKind.rate => l10n.asstErrorRate,
        DossierEditErrorKind.guardians => l10n.pdGuardiansError,
        DossierEditErrorKind.failed => l10n.pdSaveFailed,
      };

  /// « Section « identité » enregistrée. » / « Modifications
  /// enregistrées. »
  static String saved(AppLocalizations l10n, List<DossierSection> sections) =>
      sections.length == 1
      ? l10n.pdSectionSaved(sections.single.word(l10n))
      : l10n.pdAllSaved;
}
