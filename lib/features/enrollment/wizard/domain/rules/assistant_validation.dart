import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';

/// Ce qui empêche une étape d'avancer (R2, R8, R11). L'ordre est celui du
/// message « Il manque : nom, post-nom, date de naissance, lieu de
/// naissance, sexe. »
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

  /// La première étape obligatoire incomplète (R14) : « Confirmer » y ramène.
  static AssistantStep? firstBlockingStep(
    AssistantForm form, {
    bool guardiansValid = true,
  }) {
    for (final step in AssistantStep.values) {
      if (issuesOf(step, form, guardiansValid: guardiansValid).isNotEmpty) {
        return step;
      }
    }
    return null;
  }

  /// Une étape facultative sans rien de saisi : « Passer cette étape » (R1).
  static bool isSkippable(
    AssistantStep step,
    AssistantForm form, {
    required int guardianCount,
    required int attachmentCount,
  }) {
    if (!step.optional) return false;
    return switch (step) {
      AssistantStep.address => form.address.isBlank,
      AssistantStep.previousYear => form.previousYear.isBlank,
      AssistantStep.guardians => guardianCount == 0,
      AssistantStep.attachments => attachmentCount == 0,
      _ => false,
    };
  }

  static List<AssistantIssue> _identity(AssistantIdentity id) => [
    if (id.lastName.trim().isEmpty) AssistantIssue.lastName,
    if (id.surname.trim().isEmpty) AssistantIssue.surname,
    if (id.dateOfBirth == null && !id.birthDateUnknown)
      AssistantIssue.dateOfBirth,
    if (id.birthPlace.trim().isEmpty && !id.birthPlaceUnknown)
      AssistantIssue.birthPlace,
    if ((id.nationality ?? '').trim().isEmpty) AssistantIssue.nationality,
    if (id.gender == null) AssistantIssue.gender,
  ];

  static bool _rateOutOfRange(double? rate) =>
      rate != null && (rate < 0 || rate > 100);
}
