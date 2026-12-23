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

  /// « 91 » : le % saisi, arrondi à l'unité.
  static String percent(double fraction) => (fraction * 100).round().toString();

  /// « 91 % saisi » ; l'examen rappelle son barème (A7).
  static String saisi(AppLocalizations l10n, CoteStep s) => s.isExam
      ? l10n.coteStepSaisiExam(percent(s.progress))
      : l10n.coteStepSaisi(percent(s.progress));

  /// « T2 », « S1 ».
  static String groupCode(
    AppLocalizations l10n,
    CoteClasse classe,
    CotePeriode periode,
  ) => classe.decoupage == Decoupage.trimestre
      ? l10n.coteStepGroupTrimester(periode.ordre)
      : l10n.coteStepGroupSemester(periode.ordre);

  static IconData icon(CoteStepStatus status) => switch (status) {
    CoteStepStatus.closed => Icons.lock_outline,
    CoteStepStatus.open => Icons.edit_outlined,
    CoteStepStatus.upcoming => Icons.calendar_today_outlined,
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
}
