import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés qui dépendent du découpage de la classe.
abstract final class CoteLabels {
  /// « S1 » ou « T1 ».
  static String groupShort(
    AppLocalizations l10n,
    Decoupage decoupage,
    int ordre,
  ) => decoupage == Decoupage.trimestre
      ? l10n.coteGroupShortTrimester(ordre)
      : l10n.coteGroupShortSemester(ordre);

  /// Le groupe de la première colonne : « S1 », jamais son numéro de période.
  static String firstGroupShort(
    AppLocalizations l10n,
    CoteClasse classe,
    List<CoteColumn> columns,
  ) {
    if (columns.isEmpty) return '';
    final periodeId = columns.first.periodeId;
    final group = classe.periodes.where((p) => p.id == periodeId).firstOrNull;
    return group == null ? '' : groupShort(l10n, classe.decoupage, group.ordre);
  }

  static String _periodeLibelle(
    AppLocalizations l10n,
    CoteClasse classe,
    String periodeId,
  ) => groupLibelle(
    l10n,
    classe.periodes.firstWhere(
      (p) => p.id == periodeId,
      orElse: () => classe.periodes.first,
    ),
  );

  /// Le nom d'un groupe : « Semestre 1 », ou l'étape d'une classe par étape,
  /// que le serveur ne nomme pas toujours (« Étape 2 »).
  static String groupLibelle(AppLocalizations l10n, CotePeriode periode) =>
      periode.libelle.isNotEmpty
      ? periode.libelle
      : l10n.coteEtapeLong(periode.ordre);

  /// « Semestres », « Trimestres » ou « Étapes ».
  static String decoupage(AppLocalizations l10n, CoteClasse classe) =>
      classe.unite.parEtape
      ? l10n.coteDecoupageEtapes
      : classe.decoupage == Decoupage.trimestre
      ? l10n.coteDecoupageTrimestres
      : l10n.coteDecoupageSemestres;

  /// La portée d'un groupe : « Un semestre », « Une étape »…
  static String oneGroup(AppLocalizations l10n, CoteClasse classe) =>
      classe.unite.parEtape
      ? l10n.cotePorteeUneEtape
      : classe.decoupage == Decoupage.trimestre
      ? l10n.cotePorteeUnTrimestre
      : l10n.cotePorteeUnSemestre;

  /// Toute l'année : « Les semestres », « Toutes les étapes »…
  static String allGroups(AppLocalizations l10n, CoteClasse classe) =>
      classe.unite.parEtape
      ? l10n.cotePorteeLesEtapes
      : classe.decoupage == Decoupage.trimestre
      ? l10n.cotePorteeLesTrimestres
      : l10n.cotePorteeLesSemestres;

  /// L'en-tête de colonne : « P3 », « Exam. », « Tot. S1 ». Une colonne que la
  /// grille nomme prend son nom court (« É3 »).
  static String columnShort(
    AppLocalizations l10n,
    Decoupage decoupage,
    CoteColumn column,
  ) => switch (column.kind) {
    // L'intitulé d'une sous-période nomme l'étape : sa colonne TE a son
    // propre titre, fixe.
    CoteColumnKind.periode when column.evalId != null => l10n.coteColumnTe(
      column.numero,
    ),
    CoteColumnKind.periode =>
      column.intitule?.libelleCourt ?? l10n.coteColumnPeriod(column.numero),
    CoteColumnKind.evalEtape =>
      column.intitule?.libelleCourt ?? l10n.coteColumnEvalEtape(column.numero),
    CoteColumnKind.etape => l10n.coteColumnEtape(
      column.intitule?.libelleCourt ?? l10n.coteColumnStepShort(column.numero),
    ),
    CoteColumnKind.examen =>
      column.intitule?.libelleCourt ?? l10n.coteColumnExam,
    CoteColumnKind.totalGroupe => l10n.coteColumnTotalOf(
      groupShort(l10n, decoupage, column.numero),
    ),
  };

  /// Une étape ou un examen dans la saisie par cours : « É1 », « Exam. S1 ».
  static String unitShort(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteColumn head,
  ) => switch (head.kind) {
    CoteColumnKind.periode when head.evalId != null =>
      head.intitule?.libelleCourt ?? l10n.coteColumnStepShort(head.numero),
    CoteColumnKind.examen => l10n.coteCourseUnitExam(
      columnShort(l10n, classe.decoupage, head),
      groupShort(l10n, classe.decoupage, head.numero),
    ),
    _ => columnShort(l10n, classe.decoupage, head),
  };

  /// Une étape ou un examen en toutes lettres : « Étape 1 », « Exam. S1 ».
  static String unitLong(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteColumn head,
  ) => switch (head.kind) {
    CoteColumnKind.periode when head.evalId != null =>
      head.intitule?.libelle ?? l10n.coteEtapeLong(head.numero),
    _ => unitShort(l10n, classe, head),
  };

  /// L'en-tête d'une note dans la fiche d'un cours : l'étape est déjà dans le
  /// titre, la colonne dit seulement ce qu'elle porte.
  static String courseColumn(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteColumn column,
  ) => switch (column.kind) {
    CoteColumnKind.periode when column.evalId != null => l10n.coteCourseColTe,
    CoteColumnKind.evalEtape => l10n.coteCourseColEval,
    _ =>
      column.intitule?.libelle ?? columnShort(l10n, classe.decoupage, column),
  };

  /// L'en-tête d'une colonne de maxima : « Max pér. », « Max ex. », « Max T1 ».
  static String maxShort(
    AppLocalizations l10n,
    Decoupage decoupage,
    CoteColumn column,
  ) => switch (column.kind) {
    CoteColumnKind.periode ||
    CoteColumnKind.evalEtape ||
    CoteColumnKind.etape => l10n.coteColumnMaxPeriod,
    CoteColumnKind.examen => switch (column.intitule) {
      final intitule? => l10n.coteColumnMaxOf(intitule.libelleCourt),
      null => l10n.coteColumnMaxExam,
    },
    CoteColumnKind.totalGroupe => l10n.coteColumnMaxOf(
      groupShort(l10n, decoupage, column.numero),
    ),
  };

  /// L'info-bulle et le lecteur d'écran d'une colonne de maxima.
  static String maxLong(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteColumn column,
  ) => switch (column.kind) {
    CoteColumnKind.periode ||
    CoteColumnKind.evalEtape ||
    CoteColumnKind.etape => l10n.coteColumnMaxPeriodLong,
    CoteColumnKind.examen => switch (column.intitule) {
      final intitule? => l10n.coteColumnMaxGroupLong(intitule.libelle),
      null => l10n.coteColumnMaxExamLong,
    },
    CoteColumnKind.totalGroupe => l10n.coteColumnMaxGroupLong(
      _periodeLibelle(l10n, classe, column.periodeId),
    ),
  };

  /// La puce d'une cible : « P3 », « Examen S1 ».
  static String columnChip(
    AppLocalizations l10n,
    Decoupage decoupage,
    CoteColumn column,
  ) {
    if (!column.isExamen) return columnShort(l10n, decoupage, column);
    final group = groupShort(l10n, decoupage, column.numero);
    final intitule = column.intitule;
    return intitule == null
        ? l10n.coteColumnExamOf(group)
        : l10n.coteColumnNamedOf(intitule.libelle, group);
  }

  /// L'info-bulle et le lecteur d'écran : « 2e période », « Examen · Semestre 1 ».
  static String columnLong(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteColumn column,
  ) => switch (column.kind) {
    CoteColumnKind.periode when column.evalId != null => l10n.coteColumnTeLong(
      column.intitule?.libelle ?? l10n.coteColumnPeriodLong(column.numero),
    ),
    CoteColumnKind.periode =>
      column.intitule?.libelle ?? l10n.coteColumnPeriodLong(column.numero),
    CoteColumnKind.evalEtape =>
      column.intitule?.libelle ?? l10n.coteColumnEvalEtapeLong(column.numero),
    CoteColumnKind.etape => l10n.coteColumnEtapeLong(
      column.intitule?.libelle ?? l10n.coteColumnPeriodLong(column.numero),
    ),
    CoteColumnKind.examen => switch (column.intitule) {
      final intitule? => l10n.coteColumnNamedLong(
        intitule.libelle,
        _periodeLibelle(l10n, classe, column.periodeId),
      ),
      null => l10n.coteColumnExamLong(
        _periodeLibelle(l10n, classe, column.periodeId),
      ),
    },
    CoteColumnKind.totalGroupe => l10n.coteColumnTotalLong(
      _periodeLibelle(l10n, classe, column.periodeId),
    ),
  };

  /// La portée en clair, pour les sous-titres.
  static String scope(
    AppLocalizations l10n,
    CoteClasse classe,
    CoteScope scope,
    List<CoteColumn> columns,
  ) => switch (scope.portee) {
    CotePortee.annee => allGroups(l10n, classe),
    CotePortee.groupe => _periodeLibelle(l10n, classe, scope.cibleId ?? ''),
    CotePortee.colonne =>
      columns.isEmpty ? '' : columnLong(l10n, classe, columns.first),
  };

  /// La pastille d'examen de la légende : le nom que la grille donne à
  /// l'examen, sinon « Examen ».
  static String examLegend(AppLocalizations l10n, List<CoteColumn> columns) =>
      columns.where((c) => c.isExamen).firstOrNull?.intitule?.libelle ??
      l10n.coteLegendExam;

  static String rejection(AppLocalizations l10n, String? reason) =>
      switch (reason) {
        'PERIODE_CLOSE' => l10n.coteRejectedClosed,
        'OUT_OF_RANGE' => l10n.coteRejectedRange,
        'NO_EXAM' => l10n.coteRejectedNoExam,
        'STATUT_WITH_VALUE' => l10n.coteRejectedStatutWithValue,
        'STUDENT_NOT_IN_CLASS' => l10n.coteRejectedStudent,
        'UNKNOWN_COLUMN' => l10n.coteRejectedColumn,
        _ => l10n.coteRejectedOther,
      };

  /// « Abs. », « Disp. » : ce que montre la case, comme sur le bulletin.
  static String statutShort(AppLocalizations l10n, CoteStatut statut) =>
      switch (statut) {
        CoteStatut.absent => l10n.coteStatutAbsent,
        CoteStatut.dispense => l10n.coteStatutDispense,
      };

  /// « Absent », « Dispensé » : dans la grande case.
  static String statutLong(AppLocalizations l10n, CoteStatut statut) =>
      switch (statut) {
        CoteStatut.absent => l10n.coteRowAbsent,
        CoteStatut.dispense => l10n.coteRowExempt,
      };

  /// Le contenu d'une case en lecture seule : la note, le statut, ou « — ».
  static String shown(AppLocalizations l10n, CoteCell? cell) {
    final statut = cell?.displayedStatut;
    if (statut != null) return statutShort(l10n, statut);
    final value = cell?.displayedValue;
    return value == null ? '—' : formatCote(value);
  }

  /// L'aide d'une case modifiable : frappe hors barème, refus, moyenne des
  /// évaluations. La même pour l'info-bulle, le lecteur d'écran et la bande
  /// d'aide sous la grille ; `null` quand la case n'a rien à dire.
  static String? cellHint(AppLocalizations l10n, CoteCell? cell, int max) {
    if (cell == null) return null;
    if (cell.invalidRaw != null) return l10n.coteCellInvalid('$max');
    if (cell.isRejected) return rejection(l10n, cell.rejectionReason);
    final statut = cell.displayedStatut;
    if (statut != null) {
      return switch (statut) {
        CoteStatut.absent when cell.isCalculated =>
          l10n.coteCellAbsentCalculated,
        CoteStatut.absent => l10n.coteCellAbsent,
        CoteStatut.dispense => l10n.coteCellDispense,
      };
    }
    if (cell.isCalculated) return l10n.coteCellCalculated;
    final calculee = cell.calculee;
    return calculee == null
        ? null
        : l10n.coteCellReplaces(formatCote(calculee));
  }
}
