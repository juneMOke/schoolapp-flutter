import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'écran dit d'une étape : libellé de frise, icône, teinte, titre et
/// phrase d'aide (§07 « Étapes », « Titres », « Aides »).
extension AssistantStepMeta on AssistantStep {
  IconData get icon => switch (this) {
    AssistantStep.identity => Icons.person_outline_rounded,
    AssistantStep.address => Icons.location_on_outlined,
    AssistantStep.previousYear => Icons.history_rounded,
    AssistantStep.target => Icons.school_outlined,
    AssistantStep.guardians => Icons.people_outline_rounded,
    AssistantStep.attachments => Icons.attach_file_rounded,
    AssistantStep.fees => Icons.payments_outlined,
    AssistantStep.review => Icons.assignment_outlined,
  };

  Color get tone => switch (this) {
    AssistantStep.identity => AppColors.asstStepIdentity,
    AssistantStep.address => AppColors.asstStepAddress,
    AssistantStep.previousYear => AppColors.asstStepPreviousYear,
    AssistantStep.target => AppColors.asstStepTarget,
    AssistantStep.guardians => AppColors.asstStepGuardians,
    AssistantStep.attachments => AppColors.asstStepAttachments,
    AssistantStep.fees => AppColors.asstStepFees,
    AssistantStep.review => AppColors.asstStepReview,
  };

  String label(AppLocalizations l10n) => switch (this) {
    AssistantStep.identity => l10n.asstStepIdentity,
    AssistantStep.address => l10n.asstStepAddress,
    AssistantStep.previousYear => l10n.asstStepPreviousYear,
    AssistantStep.target => l10n.asstStepTarget,
    AssistantStep.guardians => l10n.asstStepGuardians,
    AssistantStep.attachments => l10n.asstStepAttachments,
    AssistantStep.fees => l10n.asstStepFees,
    AssistantStep.review => l10n.asstStepReview,
  };

  String title(AppLocalizations l10n) => switch (this) {
    AssistantStep.identity => l10n.asstTitleIdentity,
    AssistantStep.address => l10n.asstTitleAddress,
    AssistantStep.previousYear => l10n.asstTitlePreviousYear,
    AssistantStep.target => l10n.asstTitleTarget,
    AssistantStep.guardians => l10n.asstTitleGuardians,
    AssistantStep.attachments => l10n.asstTitleAttachments,
    AssistantStep.fees => l10n.asstTitleFees,
    AssistantStep.review => l10n.asstTitleReview,
  };

  String help(AppLocalizations l10n) => switch (this) {
    AssistantStep.identity => l10n.asstHelpIdentity,
    AssistantStep.address => l10n.asstHelpAddress,
    AssistantStep.previousYear => l10n.asstHelpPreviousYear,
    AssistantStep.target => l10n.asstHelpTarget,
    AssistantStep.guardians => l10n.asstHelpGuardians,
    AssistantStep.attachments => l10n.asstHelpAttachments,
    AssistantStep.fees => l10n.asstHelpFees,
    AssistantStep.review => l10n.asstHelpReview,
  };
}

/// Ce que l'écran dit de lui-même (v2.2, D2-D3) : libellé de frise, icône,
/// teinte, titre et aide. Un écran d'une seule section reprend ses mots.
extension AssistantScreenMeta on AssistantScreen {
  AssistantStep get _lead => sections.first;

  IconData get icon => switch (this) {
    AssistantScreen.schooling => AssistantStep.target.icon,
    _ => _lead.icon,
  };

  Color get tone => switch (this) {
    AssistantScreen.schooling => AssistantStep.target.tone,
    _ => _lead.tone,
  };

  String label(AppLocalizations l10n) => switch (this) {
    AssistantScreen.identity => l10n.asstScreenIdentity,
    AssistantScreen.schooling => l10n.asstScreenSchooling,
    AssistantScreen.fees => l10n.asstScreenFees,
    _ => _lead.label(l10n),
  };

  String title(AppLocalizations l10n) => switch (this) {
    AssistantScreen.identity => l10n.asstScreenTitleIdentity,
    AssistantScreen.schooling => l10n.asstScreenTitleSchooling,
    _ => _lead.title(l10n),
  };

  String help(AppLocalizations l10n) => switch (this) {
    AssistantScreen.identity => l10n.asstScreenHelpIdentity,
    AssistantScreen.schooling => l10n.asstScreenHelpSchooling,
    AssistantScreen.fees => l10n.asstScreenHelpFees,
    _ => _lead.help(l10n),
  };
}

/// Le texte d'un refus de « Continuer » (§07 « Erreurs ») : les manques
/// d'identité se lisent en une phrase, les autres ont la leur.
String assistantIssueMessage(
  AppLocalizations l10n,
  List<AssistantIssue> issues, {
  required bool blockedByConfirm,
}) {
  final names = [for (final issue in issues) ?_identityWord(l10n, issue)];
  final parts = <String>[
    if (blockedByConfirm) l10n.asstErrorBlockedByConfirm,
    if (names.isNotEmpty) l10n.asstMissing(names.join(', ')),
    if (issues.contains(AssistantIssue.target)) l10n.asstErrorTarget,
    if (issues.contains(AssistantIssue.rateOutOfRange)) l10n.asstErrorRate,
    if (issues.contains(AssistantIssue.guardians)) l10n.asstErrorGuardians,
  ];
  return parts.join(' ');
}

String? _identityWord(AppLocalizations l10n, AssistantIssue issue) =>
    switch (issue) {
      AssistantIssue.lastName => l10n.asstMissingLastName,
      AssistantIssue.surname => l10n.asstMissingSurname,
      AssistantIssue.dateOfBirth => l10n.asstMissingDateOfBirth,
      AssistantIssue.birthPlace => l10n.asstMissingBirthPlace,
      AssistantIssue.nationality => l10n.asstMissingNationality,
      AssistantIssue.gender => l10n.asstMissingGender,
      _ => null,
    };
