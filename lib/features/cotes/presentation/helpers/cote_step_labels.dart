import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots du bandeau de la saisie : noms des étapes, statuts, % saisi.
abstract final class CoteStepLabels {
  /// « P3 », « Examen » ; le nom court que la grille donne, s'il y en a un.
  static String code(AppLocalizations l10n, CoteClasse classe, CoteStep s) =>
      switch (s.unit.head.kind) {
        CoteColumnKind.examen =>
          s.unit.head.intitule?.libelleCourt ?? l10n.coteStepExam,
        _ => CoteLabels.unitShort(l10n, classe, s.unit.head),
      };

  /// « 3ème période », « Examen · 2ème trimestre », « Étape 2 ».
  static String long(AppLocalizations l10n, CoteClasse classe, CoteStep s) {
    final head = s.unit.head;
    return switch (head.kind) {
      CoteColumnKind.examen => l10n.coteStepExamOf(
        CoteLabels.groupLibelle(l10n, s.periode),
      ),
      CoteColumnKind.periode when head.evalId == null =>
        head.intitule?.libelle ?? l10n.coteStepPeriodLong(head.numero),
      _ => CoteLabels.unitLong(l10n, classe, head),
    };
  }

  /// Le nom d'une étape dans sa liste : l'examen n'y répète pas son groupe.
  static String option(AppLocalizations l10n, CoteClasse classe, CoteStep s) =>
      s.isExam ? code(l10n, classe, s) : long(l10n, classe, s);

  /// « P3 + P4 + Examen ».
  static String covers(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteStepGroup group,
  ) => group.steps.map((s) => code(l10n, classe, s)).join(' + ');

  /// « 91 » : le % saisi, arrondi à l'unité.
  static String percent(double fraction) => (fraction * 100).round().toString();

  /// « 91 % saisi » ; l'examen rappelle son barème (A7).
  static String saisi(AppLocalizations l10n, CoteStep s) => s.isExam
      ? l10n.coteStepSaisiExam(percent(s.progress))
      : l10n.coteStepSaisi(percent(s.progress));

  /// « Trimestre », « Semestre », ou « Étape » pour une classe par étape.
  static String groupPicker(AppLocalizations l10n, CoteClasse classe) =>
      classe.unite.parEtape
      ? l10n.cotePickerStep
      : classe.decoupage == Decoupage.trimestre
      ? l10n.cotePickerTrimester
      : l10n.cotePickerSemester;

  /// « trimestres », « semestres », « étapes ».
  static String decoupage(AppLocalizations l10n, CoteClasse classe) =>
      classe.unite.parEtape
      ? l10n.coteBandDecoupageEtapes
      : classe.decoupage == Decoupage.trimestre
      ? l10n.coteBandDecoupageTrimestres
      : l10n.coteBandDecoupageSemestres;

  static IconData icon(CoteStepStatus status) => switch (status) {
    CoteStepStatus.closed => Icons.lock_outline,
    CoteStepStatus.open => Icons.edit_outlined,
    CoteStepStatus.upcoming => Icons.calendar_today_outlined,
  };

  /// L'encre d'un statut d'étape dans la frise.
  static Color ink(CoteStepStatus status) => switch (status) {
    CoteStepStatus.closed => AppColors.textSecondary,
    CoteStepStatus.open => AppColors.warningInk,
    CoteStepStatus.upcoming => AppColors.textMuted,
  };

  /// Clôturée · Ouverte · À venir.
  static ResultsStatusLook stepLook(
    AppLocalizations l10n,
    CoteStepStatus status,
  ) => switch (status) {
    CoteStepStatus.closed => ResultsStatusLook(
      icon: Icons.lock_outline,
      label: l10n.coteStepStatusClosed,
      ink: AppColors.vertSavane,
      soft: AppColors.rtbClosedSoft,
    ),
    CoteStepStatus.open => ResultsStatusLook(
      icon: Icons.edit_outlined,
      label: l10n.coteStepStatusOpen,
      ink: AppColors.warningInk,
      soft: AppColors.rtbCurrentSoft,
    ),
    CoteStepStatus.upcoming => ResultsStatusLook(
      icon: Icons.calendar_today_outlined,
      label: l10n.coteStepStatusUpcoming,
      ink: AppColors.textMuted,
      soft: AppColors.rtbUpcomingSoft,
    ),
  };

  /// Clôturé · En cours · À venir, pour un trimestre.
  static ResultsStatusLook groupLook(
    AppLocalizations l10n,
    CoteStepStatus status,
  ) => switch (status) {
    CoteStepStatus.closed => ResultsStatusLook(
      icon: Icons.lock_outline,
      label: l10n.coteStepStatusClosedGroup,
      ink: AppColors.vertSavane,
      soft: AppColors.rtbClosedSoft,
    ),
    CoteStepStatus.open => ResultsStatusLook(
      icon: Icons.schedule,
      label: l10n.coteStepStatusCurrent,
      ink: AppColors.warningInk,
      soft: AppColors.rtbCurrentSoft,
    ),
    CoteStepStatus.upcoming => stepLook(l10n, status),
  };
}
