import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes de l'aperçu (§07 « Aperçu »), d'après le calcul pur.
class AssistantPreviewTexts {
  final AppLocalizations l10n;
  final AssistantState state;
  final AssistantPreview preview;

  const AssistantPreviewTexts(this.l10n, this.state, this.preview);

  /// « Kabongo Mwamba Daniel », ou « Nouvel élève » tant que rien n'est saisi.
  String get displayName {
    final id = state.form.identity;
    final name = [
      id.lastName,
      id.surname,
      id.firstName,
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');
    return name.isEmpty ? l10n.asstNewStudent : name;
  }

  String get initials {
    final id = state.form.identity;
    final letters =
        [id.lastName, id.firstName.isEmpty ? id.surname : id.firstName]
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .map((p) => p.substring(0, 1).toUpperCase())
            .join();
    return letters;
  }

  String? get levelName {
    final target = state.form.target;
    if (!target.isComplete) return null;
    for (final group in state.structure) {
      for (final level in group.levels) {
        if (level.id == target.levelId) return level.name;
      }
    }
    return null;
  }

  String get yearFees => preview.yearTotal.isEmpty
      ? l10n.asstReviewNone
      : preview.yearTotal.map(MoneyFormat.compact).join(' + ');

  String get guardian {
    if (state.guardians.isEmpty) return l10n.asstPreviewGuardianNone;
    final g = state.guardians.first;
    return [g.lastName, g.firstName].where((p) => p.isNotEmpty).join(' ');
  }

  String get born => state.form.identity.dateOfBirth == null
      ? l10n.asstReviewNone
      : _dmy(state.form.identity.dateOfBirth!);

  String note(PreviewLine line) => switch (line.note) {
    PreviewNote.complete => _completeNote(line.step),
    PreviewNote.noFirstName => l10n.asstPreviewNoFirstName,
    PreviewNote.identityIssues => l10n.asstPreviewIssues(
      _identityWords(preview.identityIssues),
    ),
    PreviewNote.later => l10n.asstPreviewLater,
    PreviewNote.firstSchool => l10n.asstPreviewFirstSchool,
    PreviewNote.toChoose => l10n.asstPreviewToChoose,
    PreviewNote.level => levelName ?? l10n.asstPreviewComplete,
    PreviewNote.withNumber => l10n.asstPreviewWithNumber,
    PreviewNote.noNumber => l10n.asstPreviewNoNumber,
  };

  /// « Barumbu · Bitshaku-Tshaku », « C.S. La Grâce » : ce qui a été saisi.
  String _completeNote(AssistantStep step) {
    final form = state.form;
    final detail = switch (step) {
      AssistantStep.address => [
        form.address.municipality,
        form.address.neighborhood,
      ].whereType<String>().where((p) => p.trim().isNotEmpty).join(' · '),
      AssistantStep.previousYear => form.previousYear.schoolName.trim(),
      _ => '',
    };
    return detail.isEmpty ? l10n.asstPreviewComplete : detail;
  }

  String lineLabel(PreviewLine line) => line.step == AssistantStep.guardians
      ? l10n.asstPreviewGuardian
      : line.step.label(l10n);

  String get verdict => switch (preview.verdict) {
    PreviewVerdict.remaining => l10n.asstPreviewRemaining(preview.remaining),
    PreviewVerdict.confirmable => l10n.asstPreviewConfirmable,
    PreviewVerdict.ready => l10n.asstPreviewReady,
  };

  /// La liste des manques d'un dossier « à compléter » (Vérifier, fin).
  String gapList() => preview.gaps.map(gapWord).join(', ');

  String gapWord(DossierGap gap) => switch (gap) {
    DossierGap.firstName => l10n.asstMissingFirstName,
    DossierGap.birthDate => l10n.asstMissingDateOfBirth,
    DossierGap.birthPlace => l10n.asstMissingBirthPlace,
    DossierGap.nationality => l10n.asstMissingNationality,
    DossierGap.address => l10n.asstStepAddress.toLowerCase(),
    DossierGap.previousYear => l10n.asstMissingPreviousYear,
    DossierGap.guardian => l10n.asstMissingGuardianPhone,
  };

  String _identityWords(List<AssistantIssue> issues) => [
    for (final i in issues)
      switch (i) {
        AssistantIssue.lastName => l10n.asstMissingLastName,
        AssistantIssue.surname => l10n.asstMissingSurname,
        AssistantIssue.dateOfBirth => l10n.asstMissingDateOfBirth,
        AssistantIssue.birthPlace => l10n.asstMissingBirthPlace,
        AssistantIssue.nationality => l10n.asstMissingNationality,
        AssistantIssue.gender => l10n.asstMissingGender,
        _ => '',
      },
  ].where((w) => w.isNotEmpty).join(', ');

  static String _dmy(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}
