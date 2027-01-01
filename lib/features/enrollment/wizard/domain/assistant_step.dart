import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';

/// Les huit étapes de l'assistant d'inscription v2 (R1), dans l'ordre.
///
/// [optional] : Adresse, Année précédente, Tuteurs et Pièces se passent
/// (INS-03). [stage] : la valeur gardée dans `enrollments.draft_stage` pour
/// rouvrir un brouillon à son étape (A3) : la
/// dernière étape franchie.
enum AssistantStep {
  identity(optional: false, stage: DraftStage.identity),
  address(optional: true, stage: DraftStage.address),
  previousYear(optional: true, stage: DraftStage.previousYear),
  target(optional: false, stage: DraftStage.target),
  guardians(optional: true, stage: DraftStage.guardians),
  attachments(optional: true, stage: DraftStage.attachments),
  fees(optional: false, stage: DraftStage.fees),
  review(optional: false, stage: DraftStage.review);

  const AssistantStep({required this.optional, required this.stage});

  final bool optional;
  final DraftStage stage;

  /// Numéro affiché et valeur de `?etape=` (1 à 8).
  int get number => index + 1;

  static AssistantStep? fromNumber(int? number) {
    if (number == null || number < 1 || number > values.length) return null;
    return values[number - 1];
  }

  /// L'étape à rouvrir : celle qui suit la dernière étape franchie
  /// (`draft_stage` garde la dernière étape quittée par « Continuer », même
  /// règle que la liste, `EnrollmentWizardStepX.resumeAfter`). Sans étape
  /// connue, la première ; jamais au-delà de Vérifier.
  static AssistantStep resumeAfter(DraftStage? stage) {
    for (final step in values) {
      if (step.stage == stage) {
        return step == review ? review : values[step.index + 1];
      }
    }
    return identity;
  }
}
