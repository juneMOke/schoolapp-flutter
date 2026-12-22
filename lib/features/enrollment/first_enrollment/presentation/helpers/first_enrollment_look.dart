import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La part de la teinte dans le fond d'une ligne ou d'une pastille.
const int feSoftPercent = 12;

/// Ce qu'une liste montre (R4) : libellé, icône, teinte. Les sens partagés des
/// tableaux de bord : bleu (tous), ardoise (brouillons), vert (complets),
/// ocre (à compléter), rouge (sans tuteur), gris (désactivés).
class FirstEnrollmentListLook {
  final String label;
  final IconData icon;
  final Color tone;

  const FirstEnrollmentListLook(this.label, this.icon, this.tone);

  Color get soft => DashboardTones.teinte(tone, feSoftPercent);

  static FirstEnrollmentListLook of(
    FirstEnrollmentList list,
    AppLocalizations l10n,
  ) => switch (list) {
    FirstEnrollmentList.all => FirstEnrollmentListLook(
      l10n.feListAll,
      Icons.groups_outlined,
      AppColors.bleuProfond,
    ),
    FirstEnrollmentList.drafts => FirstEnrollmentListLook(
      l10n.feListDrafts,
      Icons.edit_outlined,
      DashboardSense.attendu,
    ),
    FirstEnrollmentList.complete => FirstEnrollmentListLook(
      l10n.feListComplete,
      Icons.check_circle_outline,
      DashboardSense.encaisse,
    ),
    FirstEnrollmentList.incomplete => FirstEnrollmentListLook(
      l10n.feListIncomplete,
      Icons.error_outline,
      DashboardSense.attente,
    ),
    FirstEnrollmentList.withoutGuardian => FirstEnrollmentListLook(
      l10n.feListWithoutGuardian,
      Icons.person_off_outlined,
      DashboardSense.manquant,
    ),
    FirstEnrollmentList.deactivated => FirstEnrollmentListLook(
      l10n.feListDeactivated,
      Icons.person_remove_outlined,
      AppColors.textMuted,
    ),
  };

  /// Le libellé d'une liste dans le champ Dossier (R5).
  static String dossierLabel(FirstEnrollmentList list, AppLocalizations l10n) =>
      switch (list) {
        FirstEnrollmentList.all => l10n.feAllDossiers,
        FirstEnrollmentList.drafts => l10n.feDossierDraft,
        FirstEnrollmentList.complete => l10n.feDossierComplete,
        FirstEnrollmentList.incomplete => l10n.feDossierIncomplete,
        FirstEnrollmentList.withoutGuardian => l10n.feDossierWithoutGuardian,
        FirstEnrollmentList.deactivated => l10n.feDossierDeactivated,
      };

  static String gapLabel(DossierGap gap, AppLocalizations l10n) =>
      switch (gap) {
        DossierGap.guardian => l10n.feGapGuardian,
        DossierGap.address => l10n.feGapAddress,
        DossierGap.previousYear => l10n.feGapPreviousYear,
        DossierGap.firstName => l10n.feGapFirstName,
        DossierGap.birthDate => l10n.feGapBirthDate,
        DossierGap.birthPlace => l10n.feGapBirthPlace,
        DossierGap.nationality => l10n.feGapNationality,
      };

  static String periodLabel(EnrolledPeriod p, AppLocalizations l10n) =>
      switch (p) {
        EnrolledPeriod.year => l10n.fePeriodYear,
        EnrolledPeriod.week => l10n.fePeriodWeek,
        EnrolledPeriod.day => l10n.fePeriodDay,
      };

  static String sortLabel(FirstEnrollmentSort s, AppLocalizations l10n) =>
      switch (s) {
        FirstEnrollmentSort.newest => l10n.feSortNewest,
        FirstEnrollmentSort.matricule => l10n.feSortMatricule,
        FirstEnrollmentSort.name => l10n.feSortName,
        FirstEnrollmentSort.classroom => l10n.feSortClassroom,
      };
}
