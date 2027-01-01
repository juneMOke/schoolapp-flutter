import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';

/// Les six écrans de l'assistant v2.2 (R1), dans l'ordre : Identité &
/// adresse · Scolarité · Pièces · Tuteurs · Frais & réductions · Vérifier.
///
/// Un écran regroupe une ou deux **sections** ([AssistantStep]) : la section
/// reste l'unité du brouillon (`draft_stage`), de l'aperçu, de Vérifier et du
/// dossier. Seuls Pièces et Tuteurs se passent ; l'adresse et l'année
/// précédente sont des sections facultatives d'un écran obligatoire.
enum AssistantScreen {
  identity([AssistantStep.identity, AssistantStep.address]),
  schooling([AssistantStep.previousYear, AssistantStep.target]),
  attachments([AssistantStep.attachments]),
  guardians([AssistantStep.guardians]),
  fees([AssistantStep.fees]),
  review([AssistantStep.review]);

  const AssistantScreen(this.sections);

  final List<AssistantStep> sections;

  /// Pièces et Tuteurs : « Passer cette étape » quand rien n'est saisi.
  bool get optional =>
      this == AssistantScreen.attachments || this == AssistantScreen.guardians;

  /// Numéro affiché (« Étape 2 sur 6 ») et valeur de `?etape=` (1 à 6).
  int get number => index + 1;

  /// L'étape stockée quand l'écran est franchi : sa dernière section.
  DraftStage get stage => sections.last.stage;

  static AssistantScreen of(AssistantStep section) =>
      values.firstWhere((s) => s.sections.contains(section));

  static AssistantScreen? fromNumber(int? number) {
    if (number == null || number < 1 || number > values.length) return null;
    return values[number - 1];
  }

  /// L'écran à rouvrir d'après la dernière étape **franchie** (`draft_stage`).
  /// Un brouillon d'avant la v2.2 a pu s'arrêter au milieu d'un écran
  /// (`address`, `previousYear`) : il rouvre cet écran ; la dernière section
  /// d'un écran rouvre le suivant. Sans étape connue, le premier ; jamais
  /// au-delà de Vérifier.
  static AssistantScreen resumeAfter(DraftStage? stage) {
    for (final screen in values) {
      final i = screen.sections.indexWhere((s) => s.stage == stage);
      if (i < 0) continue;
      if (i < screen.sections.length - 1 || screen == review) return screen;
      return values[screen.index + 1];
    }
    return identity;
  }
}
