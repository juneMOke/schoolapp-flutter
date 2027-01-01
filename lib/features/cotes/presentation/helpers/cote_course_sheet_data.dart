import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_checks.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fiche ouverte : un cours, une étape, toute la classe. Ce que partagent la
/// barre, la grille, les cartes et « Un élève à la fois ».
@immutable
class CoteCourseSheetData {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;

  /// « 3ème période ».
  final String stepName;
  final CoteCourseSummary summary;
  final CoteCourseChecks checks;
  final CoteCourseFocus focus;

  const CoteCourseSheetData({
    required this.state,
    required this.cours,
    required this.unit,
    required this.stepName,
    required this.summary,
    required this.checks,
    required this.focus,
  });

  List<CoteEleve> get eleves => state.eleves;
  List<CoteColumn> get inputs => unit.inputsOf(cours);
  List<CoteColumn> get editable => [
    for (final c in inputs)
      if (CoteFocusRegistry.isEditable(cours, c)) c,
  ];

  /// Rien à saisir : l'étape est clôturée.
  bool get locked => editable.isEmpty;
  int get max => unit.head.maxFor(cours);
  bool get isExam => unit.head.isExamen;

  /// Change quand la fiche change, pas pendant la frappe.
  String get replayKey => '${cours.coursId}|${unit.id}';

  CoteCourseEntry row(CoteEleve eleve) => summary.rows[eleve.studentId]!;
  CoteAlert? alert(CoteEleve eleve) =>
      checks.alertOf(eleve.studentId, row(eleve));

  bool get complete =>
      eleves.isNotEmpty &&
      summary.complete == eleves.length &&
      summary.invalid == 0;

  bool isEmpty(String studentId, CoteColumn column) =>
      state.cells.cell(studentId, cours.coursId, column.id)?.isFilled != true;

  /// Le premier élève à qui il reste une case à remplir.
  CoteEleve? get firstToFill => locked
      ? null
      : eleves
            .where((e) => editable.any((c) => isEmpty(e.studentId, c)))
            .firstOrNull;

  CoteCellKey _keyOf(CoteEleve eleve, CoteColumn column) =>
      focus.rowOf(eleve.studentId).keyOf(cours, column);

  /// Les cases que touche « Abs » ou « Disp » : celles qui portent déjà le
  /// statut (il s'enlève), sinon les vides, sinon toutes. En deux notes, un
  /// élève absent à la seconde garde la première.
  List<CoteCellKey> statutTargets(CoteEleve eleve, CoteStatut statut) {
    final keys = [for (final c in editable) _keyOf(eleve, c)];
    CoteCell? cell(CoteCellKey k) =>
        state.cells.cell(k.studentId, k.coursId, k.colonneId);
    final marked = keys.where((k) => cell(k)?.ownStatut == statut).toList();
    if (marked.isNotEmpty) return marked;
    final blank = keys.where((k) => cell(k)?.isFilled != true).toList();
    return blank.isEmpty ? keys : blank;
  }

  bool hasStatut(CoteEleve eleve, CoteStatut statut) => editable.any(
    (c) =>
        state.cells.cell(eleve.studentId, cours.coursId, c.id)?.ownStatut ==
        statut,
  );

  String _short(AppLocalizations l10n, CoteColumn column) =>
      CoteLabels.columnShort(l10n, state.classe.decoupage, column);

  /// « P2 », ou « moy. P1-P2 » pour un examen ; `null` : rien avant.
  String? reminderHeader(AppLocalizations l10n) {
    final steps = checks.reminderSteps;
    if (steps.isEmpty) return null;
    return _stepsLabel(l10n, steps);
  }

  String _stepsLabel(AppLocalizations l10n, List<CoteColumn> steps) =>
      steps.length == 1
      ? _short(l10n, steps.first)
      : l10n.coteReminderAverageOf(
          _short(l10n, steps.first),
          _short(l10n, steps.last),
        );

  String _note(CoteReminder r) =>
      '${formatCentis(r.centis)}/${r.maxCentis ~/ 100}';

  /// « 12/20 ».
  String? reminderNote(CoteEleve eleve) {
    final reminder = checks.reminderOf(eleve.studentId);
    return reminder == null ? null : _note(reminder);
  }

  /// « P2 : 12/20 ».
  String? reminder(AppLocalizations l10n, CoteEleve eleve) {
    final reminder = checks.reminderOf(eleve.studentId);
    if (reminder == null) return null;
    return l10n.coteReminder(
      _stepsLabel(l10n, reminder.steps),
      _note(reminder),
    );
  }

  /// « Zéro : absent plutôt ? », « Écart avec P2 (17/20) ».
  String alertText(AppLocalizations l10n, CoteEleve eleve, CoteAlert alert) {
    final reminder = checks.reminderOf(eleve.studentId);
    if (alert.kind == CoteAlertKind.zero || reminder == null) {
      return l10n.coteAlertZero;
    }
    return l10n.coteAlertGap(
      _stepsLabel(l10n, reminder.steps),
      _note(reminder),
    );
  }
}
