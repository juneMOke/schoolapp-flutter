import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';

/// Ce qui empêche un écran d'avancer (R2, R8, R11). L'ordre est celui du
/// message « Il manque : nom, post-nom, sexe. » ; la date, le lieu et la
/// nationalité ne bloquent plus (v2.2, R2) mais restent nommés pour
/// l'aperçu et le dossier.
enum AssistantIssue {
  lastName,
  surname,
  dateOfBirth,
  birthPlace,
  nationality,
  gender,

  /// « Choisissez le cycle puis la classe. »
  target,

  /// Moyenne hors de 0 à 100.
  rateOutOfRange,

  /// Un numéro de tuteur incomplet ou déjà pris (R11), ou une fiche
  /// invalide : l'étape Tuteurs le dit elle-même.
  guardians,
}

/// Les règles pures de l'assistant. Rien ici ne lit l'écran : l'étape
/// Tuteurs, reprise de la v1, apporte sa propre validité ([guardiansValid]).
abstract final class AssistantValidation {
  static List<AssistantIssue> issuesOf(
    AssistantStep step,
    AssistantForm form, {
    bool guardiansValid = true,
  }) => switch (step) {
    AssistantStep.identity => _identity(form.identity),
    AssistantStep.previousYear => [
      if (_rateOutOfRange(form.previousYear.rate))
        AssistantIssue.rateOutOfRange,
    ],
    AssistantStep.target => [
      if (!form.target.isComplete) AssistantIssue.target,
    ],
    AssistantStep.guardians => [if (!guardiansValid) AssistantIssue.guardians],
    AssistantStep.address ||
    AssistantStep.attachments ||
    AssistantStep.fees ||
    AssistantStep.review => const [],
  };

  /// Les manques d'un écran : ceux de ses sections, dans l'ordre.
  static List<AssistantIssue> issuesOfScreen(
    AssistantScreen screen,
    AssistantForm form, {
    bool guardiansValid = true,
  }) => [
    for (final section in screen.sections)
      ...issuesOf(section, form, guardiansValid: guardiansValid),
  ];

  /// Le premier écran obligatoire incomplet (R14) : « Confirmer » y ramène.
  static AssistantScreen? firstBlockingScreen(
    AssistantForm form, {
    bool guardiansValid = true,
  }) {
    for (final screen in AssistantScreen.values) {
      final issues = issuesOfScreen(
        screen,
        form,
        guardiansValid: guardiansValid,
      );
      if (issues.isNotEmpty) return screen;
    }
    return null;
  }

  /// Pièces ou Tuteurs sans rien de saisi : « Passer cette étape » (R1).
  static bool isSkippable(
    AssistantScreen screen, {
    required int guardianCount,
    required int attachmentCount,
  }) => switch (screen) {
    AssistantScreen.guardians => guardianCount == 0,
    AssistantScreen.attachments => attachmentCount == 0,
    _ => false,
  };

  static List<AssistantIssue> _identity(AssistantIdentity id) => [
    if (id.lastName.trim().isEmpty) AssistantIssue.lastName,
    if (id.surname.trim().isEmpty) AssistantIssue.surname,
    if (id.gender == null) AssistantIssue.gender,
  ];

  static bool _rateOutOfRange(double? rate) =>
      rate != null && (rate < 0 || rate > 100);
}
