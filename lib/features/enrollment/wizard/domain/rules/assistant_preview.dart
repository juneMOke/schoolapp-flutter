import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';

/// Le ton d'une ligne de l'aperçu (D4).
enum PreviewTone { ok, later, missing }

/// Ce que dit une ligne de l'aperçu, sans texte : l'écran le traduit.
enum PreviewNote {
  complete,
  noFirstName,
  identityIssues,
  later,
  firstSchool,
  toChoose,
  level,
  withNumber,
  noNumber,
}

class PreviewLine {
  final AssistantStep step;
  final PreviewTone tone;
  final PreviewNote note;

  const PreviewLine(this.step, this.tone, this.note);
}

/// La synthèse sous les lignes : il reste des obligatoires, ou confirmable
/// « à compléter », ou complet.
enum PreviewVerdict { remaining, confirmable, ready }

/// L'aperçu du dossier (D4, R2, R14), calculé à partir de la saisie.
class AssistantPreview {
  final List<PreviewLine> lines;

  /// Étapes obligatoires encore incomplètes (« Il reste {n} »).
  final int remaining;
  final List<AssistantIssue> identityIssues;
  final List<DossierGap> gaps;
  final List<Money> yearTotal;

  const AssistantPreview({
    required this.lines,
    required this.remaining,
    required this.identityIssues,
    required this.gaps,
    required this.yearTotal,
  });

  PreviewVerdict get verdict => remaining > 0
      ? PreviewVerdict.remaining
      : gaps.isEmpty
      ? PreviewVerdict.ready
      : PreviewVerdict.confirmable;

  factory AssistantPreview.of({
    required AssistantForm form,
    required List<LocalParent> guardians,
    required bool guardiansValid,
    List<Money> yearTotal = const [],
  }) {
    final identityIssues = AssistantValidation.issuesOf(
      AssistantStep.identity,
      form,
    );
    final phones = [
      for (final g in guardians)
        [if (g.phoneNumber != null) g.phoneNumber!, ...g.secondaryPhones],
    ];
    final gaps = DossierCompleteness.missing(
      DossierCompletenessInput(
        firstName: form.identity.firstName,
        dateOfBirth: form.identity.dateOfBirth,
        birthPlace: form.identity.birthPlace,
        nationality: form.identity.nationality,
        municipality: form.address.municipality,
        neighborhood: form.address.neighborhood,
        previousYearValues: form.previousYear.completenessValues,
        guardianPhones: phones,
        firstSchooling:
            form.previousYear.schooling == PreviousSchooling.firstSchool,
      ),
    );
    final remaining = AssistantStep.values
        .where(
          (s) => AssistantValidation.issuesOf(
            s,
            form,
            guardiansValid: guardiansValid,
          ).isNotEmpty,
        )
        .length;
    return AssistantPreview(
      lines: [
        _identity(form, identityIssues),
        PreviewLine(
          AssistantStep.address,
          gaps.contains(DossierGap.address)
              ? PreviewTone.later
              : PreviewTone.ok,
          gaps.contains(DossierGap.address)
              ? PreviewNote.later
              : PreviewNote.complete,
        ),
        _previous(form.previousYear, gaps),
        form.target.isComplete
            ? const PreviewLine(
                AssistantStep.target,
                PreviewTone.ok,
                PreviewNote.level,
              )
            : const PreviewLine(
                AssistantStep.target,
                PreviewTone.missing,
                PreviewNote.toChoose,
              ),
        gaps.contains(DossierGap.guardian)
            ? const PreviewLine(
                AssistantStep.guardians,
                PreviewTone.later,
                PreviewNote.noNumber,
              )
            : const PreviewLine(
                AssistantStep.guardians,
                PreviewTone.ok,
                PreviewNote.withNumber,
              ),
      ],
      remaining: remaining,
      identityIssues: identityIssues,
      gaps: gaps,
      yearTotal: yearTotal,
    );
  }

  static PreviewLine _identity(
    AssistantForm form,
    List<AssistantIssue> issues,
  ) {
    if (issues.isNotEmpty) {
      return const PreviewLine(
        AssistantStep.identity,
        PreviewTone.missing,
        PreviewNote.identityIssues,
      );
    }
    if (form.identity.firstName.trim().isEmpty) {
      return const PreviewLine(
        AssistantStep.identity,
        PreviewTone.later,
        PreviewNote.noFirstName,
      );
    }
    return const PreviewLine(
      AssistantStep.identity,
      PreviewTone.ok,
      PreviewNote.complete,
    );
  }

  static PreviewLine _previous(
    AssistantPreviousYear previous,
    List<DossierGap> gaps,
  ) {
    if (previous.schooling == PreviousSchooling.firstSchool) {
      return const PreviewLine(
        AssistantStep.previousYear,
        PreviewTone.ok,
        PreviewNote.firstSchool,
      );
    }
    return gaps.contains(DossierGap.previousYear)
        ? const PreviewLine(
            AssistantStep.previousYear,
            PreviewTone.later,
            PreviewNote.later,
          )
        : const PreviewLine(
            AssistantStep.previousYear,
            PreviewTone.ok,
            PreviewNote.complete,
          );
  }
}
