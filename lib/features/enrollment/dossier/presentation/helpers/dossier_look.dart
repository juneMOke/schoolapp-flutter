import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une section montre (R4) : numéro, icône, et la teinte de son étape
/// d'assistant.
extension DossierSectionLook on DossierSection {
  int get number => index + 1;

  AssistantStep get _step => switch (this) {
    DossierSection.identity => AssistantStep.identity,
    DossierSection.address => AssistantStep.address,
    DossierSection.schooling => AssistantStep.previousYear,
    DossierSection.guardians => AssistantStep.guardians,
    DossierSection.attachments => AssistantStep.attachments,
    DossierSection.fees => AssistantStep.fees,
  };

  Color get tone => _step.tone;

  IconData get icon => switch (this) {
    DossierSection.identity => Icons.person_outline_rounded,
    DossierSection.address => Icons.location_on_outlined,
    DossierSection.schooling => Icons.school_outlined,
    DossierSection.guardians => Icons.people_outline_rounded,
    DossierSection.attachments => Icons.attach_file_rounded,
    DossierSection.fees => Icons.payments_outlined,
  };

  String title(AppLocalizations l10n) => switch (this) {
    DossierSection.identity => l10n.pdSectionIdentity,
    DossierSection.address => l10n.pdSectionAddress,
    DossierSection.schooling => l10n.pdSectionSchooling,
    DossierSection.guardians => l10n.pdSectionGuardians,
    DossierSection.attachments => l10n.pdSectionAttachments,
    DossierSection.fees => l10n.pdSectionFees,
  };

  /// Le mot de la section dans « Dossier modifié : {sections} ».
  String word(AppLocalizations l10n) => switch (this) {
    DossierSection.identity => l10n.pdSecWordIdentity,
    DossierSection.address => l10n.pdSecWordAddress,
    DossierSection.schooling => l10n.pdSecWordSchooling,
    DossierSection.guardians => l10n.pdSecWordGuardians,
    DossierSection.attachments => l10n.pdSecWordAttachments,
    DossierSection.fees => l10n.pdSecWordFees,
  };
}

/// Un manque (R1, R3) : sa section, ses textes et son icône.
extension DossierGapLook on DossierGap {
  DossierSection get section => switch (this) {
    DossierGap.firstName => DossierSection.identity,
    DossierGap.birthDate => DossierSection.identity,
    DossierGap.birthPlace => DossierSection.identity,
    DossierGap.nationality => DossierSection.identity,
    DossierGap.address => DossierSection.address,
    DossierGap.previousYear => DossierSection.schooling,
    DossierGap.guardian => DossierSection.guardians,
  };

  String word(AppLocalizations l10n) => switch (this) {
    DossierGap.firstName => l10n.pdGapFirstName,
    DossierGap.birthDate => l10n.pdGapBirthDate,
    DossierGap.birthPlace => l10n.pdGapBirthPlace,
    DossierGap.nationality => l10n.pdGapNationality,
    DossierGap.address => l10n.pdGapAddress,
    DossierGap.previousYear => l10n.pdGapPreviousYear,
    DossierGap.guardian => l10n.pdGapGuardian,
  };

  /// Date, lieu de naissance et nationalité : une seule carte « Compléter :
  /// état civil » (v2.2, R16), qui ouvre l'identité.
  bool get isCivilStatus =>
      this == DossierGap.birthDate ||
      this == DossierGap.birthPlace ||
      this == DossierGap.nationality;

  /// « Ajouter un tuteur » ou « Compléter : adresse » (§7).
  String action(AppLocalizations l10n) => this == DossierGap.guardian
      ? l10n.pdTodoAddGuardian
      : l10n.pdTodoComplete(word(l10n));

  String hint(AppLocalizations l10n) => switch (this) {
    DossierGap.firstName => l10n.pdTodoHintFirstName,
    DossierGap.birthDate => l10n.pdTodoHintBirthDate,
    DossierGap.birthPlace => l10n.pdTodoHintBirthPlace,
    DossierGap.nationality => l10n.pdTodoHintNationality,
    DossierGap.address => l10n.pdTodoHintAddress,
    DossierGap.previousYear => l10n.pdTodoHintPreviousYear,
    DossierGap.guardian => l10n.pdTodoHintGuardian,
  };

  IconData get icon => switch (this) {
    DossierGap.firstName => Icons.badge_outlined,
    DossierGap.birthDate => Icons.cake_outlined,
    DossierGap.birthPlace => Icons.place_outlined,
    DossierGap.nationality => Icons.flag_outlined,
    DossierGap.address => Icons.location_on_outlined,
    DossierGap.previousYear => Icons.school_outlined,
    DossierGap.guardian => Icons.person_add_alt_outlined,
  };

  /// Le tuteur manquant se dit en rouge (pas de relance), les autres en ocre.
  Color get tone =>
      this == DossierGap.guardian ? AppColors.error : AppColors.gestureWarn;
}

/// Le statut de la carte (R1) : vert, ocre ou gris.
enum DossierStatus { complete, incomplete, deactivated }

extension DossierStatusLook on DossierStatus {
  static DossierStatus of(DossierView view) => view.isSuspended
      ? DossierStatus.deactivated
      : view.isComplete
      ? DossierStatus.complete
      : DossierStatus.incomplete;

  String label(AppLocalizations l10n) => switch (this) {
    DossierStatus.complete => l10n.pdStatusComplete,
    DossierStatus.incomplete => l10n.pdStatusIncomplete,
    DossierStatus.deactivated => l10n.pdStatusDeactivated,
  };

  IconData get icon => switch (this) {
    DossierStatus.complete => Icons.check_circle_outline_rounded,
    DossierStatus.incomplete => Icons.error_outline_rounded,
    DossierStatus.deactivated => Icons.person_remove_outlined,
  };

  Color get ink => switch (this) {
    DossierStatus.complete => AppColors.gestureOk,
    DossierStatus.incomplete => AppColors.gestureWarn,
    DossierStatus.deactivated => AppColors.gestureNeutral,
  };

  Color get fill => switch (this) {
    DossierStatus.complete => AppColors.gestureOkSoft,
    DossierStatus.incomplete => AppColors.gestureWarnSoft,
    DossierStatus.deactivated => AppColors.gestureNeutralSoft,
  };
}

/// L'état d'une ligne de frais (R10) : pastille Payé / Partiel / À payer.
extension DossierFeeStateLook on DossierFeeState {
  String label(AppLocalizations l10n) => switch (this) {
    DossierFeeState.paid => l10n.pdFeeStatePaid,
    DossierFeeState.partial => l10n.pdFeeStatePartial,
    DossierFeeState.unpaid => l10n.pdFeeStateUnpaid,
  };

  Color get ink => switch (this) {
    DossierFeeState.paid => AppColors.gestureOk,
    DossierFeeState.partial => AppColors.gestureWarn,
    DossierFeeState.unpaid => AppColors.error,
  };

  Color get fill => switch (this) {
    DossierFeeState.paid => AppColors.gestureOkSoft,
    DossierFeeState.partial => AppColors.gestureWarnSoft,
    DossierFeeState.unpaid => AppColors.gestureDangerSoft,
  };
}

/// Les fonds pâles de l'écran.
abstract final class PdTones {
  static Color soft(Color tone) =>
      DashboardTones.teinte(tone, PdDim.softPercent);

  /// Le contour d'un bouton ou d'un encadré teinté.
  static Color line(Color tone) =>
      DashboardTones.teinte(tone, PdDim.linePercent);

  static Color faint(Color tone) =>
      DashboardTones.teinte(tone, PdDim.faintPercent);

  /// Le cadre sans photo : la teinte des filles, celle des garçons.
  static Color photoFill(OfflineGender gender) => gender == OfflineGender.female
      ? AppColors.enrollmentStatsFemale
      : AppColors.bleuArdoise;
}
