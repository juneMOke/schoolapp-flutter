import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';

/// Le statut d'une étape (spec S2) : close par la direction, ouverte, ou à
/// venir — pas encore offerte à la saisie.
enum CoteStepStatus { closed, open, upcoming }

/// Une étape de l'année (une période ou un examen) et où en est sa saisie.
class CoteStep {
  final CoteCourseUnit unit;
  final CotePeriode periode;

  /// Les cases renseignées sur les cases attendues, de 0 à 1 (S3).
  final double progress;
  final CoteStepStatus status;

  /// L'écran laisse la choisir. À part du statut : une étape à venir se saisit
  /// si elle porte déjà une note, ou si rien d'autre n'est ouvert.
  final bool selectable;

  const CoteStep({
    required this.unit,
    required this.periode,
    required this.progress,
    required this.status,
    required this.selectable,
  });

  String get id => unit.id;
  bool get isExam => unit.head.kind == CoteColumnKind.examen;
  bool get closed => status == CoteStepStatus.closed;

  /// Se choisit et se saisit : ni close, ni hors d'atteinte.
  bool get writable => selectable && !closed;
}

/// Un trimestre (ou semestre) et ses étapes.
class CoteStepGroup {
  final CotePeriode periode;
  final List<CoteStep> steps;
  final double progress;

  const CoteStepGroup({
    required this.periode,
    required this.steps,
    required this.progress,
  });

  /// Clos quand toutes ses étapes le sont ; en cours dès qu'une est ouverte.
  CoteStepStatus get status => steps.every((s) => s.closed)
      ? CoteStepStatus.closed
      : steps.any((s) => s.status == CoteStepStatus.open)
      ? CoteStepStatus.open
      : CoteStepStatus.upcoming;

  /// La première étape ouverte et incomplète du groupe (I2), sinon la
  /// première qui se choisit.
  CoteStep? get defaultStep =>
      steps.where((s) => s.writable && s.progress < 1).firstOrNull ??
      steps.where((s) => s.selectable).firstOrNull;
}

/// La frise de la saisie : les étapes de l'année, leur statut et leur % saisi.
class CoteStepBoard {
  final List<CoteStepGroup> groups;

  const CoteStepBoard(this.groups);

  List<CoteStep> get steps => [for (final g in groups) ...g.steps];

  factory CoteStepBoard.of({
    required CoteClasse classe,
    required List<CoteColumn> year,
    required List<CoteEleve> eleves,
    required List<CoteCours> cours,
    required CoteCellTable cells,
  }) {
    final units = CoteCourseUnit.of(year);
    final progress = {
      for (final u in units)
        u.id: CoteCourseProgress.ofUnit(
          eleves: eleves,
          cours: cours,
          unit: u,
          cells: cells,
        ),
    };
    final status = _statusOf(classe, units, progress);
    final groups = <CoteStepGroup>[];
    for (final periode in classe.periodes) {
      final steps = [
        for (final u in units)
          if (u.head.periodeId == periode.id)
            CoteStep(
              unit: u,
              periode: periode,
              progress: progress[u.id]!,
              status: status[u.id]!.status,
              selectable: status[u.id]!.selectable,
            ),
      ];
      if (steps.isEmpty) continue;
      groups.add(
        CoteStepGroup(
          periode: periode,
          steps: steps,
          progress: _weighted(steps, (s) => _expected(eleves, cours, s.unit)),
        ),
      );
    }
    return CoteStepBoard(groups);
  }

  /// Le statut vient du serveur, comme sur la frise des autres pages. Un
  /// serveur plus ancien ne le dit pas : sont alors ouvertes les étapes
  /// entamées et la première vierge (S2).
  static Map<String, ({CoteStepStatus status, bool selectable})> _statusOf(
    CoteClasse classe,
    List<CoteCourseUnit> units,
    Map<String, double> progress,
  ) {
    final served = {
      for (final p in classe.periodes) ...{
        for (final sp in p.sousPeriodes) sp.id: ?sp.avancement,
        // Une classe par étape range l'étape sous son propre id.
        if (p.examen.exists) p.id: ?p.avancementExamen,
      },
    };
    var virginOffered = false;
    final result = <String, ({CoteStepStatus status, bool selectable})>{};
    for (final u in units) {
      final started = progress[u.id]! > 0;
      final avancement = served[u.id];
      if (u.inputs.every((c) => c.locked)) {
        result[u.id] = (status: CoteStepStatus.closed, selectable: true);
      } else if (avancement != null) {
        result[u.id] = (
          status: avancement.statut == ResultsStatut.aVenir
              ? CoteStepStatus.upcoming
              : CoteStepStatus.open,
          // Une note saisie ici, pas encore envoyée, suffit à la garder ouverte.
          selectable: avancement.saisissable || started,
        );
      } else {
        final open = started || !virginOffered;
        if (!started) virginOffered = true;
        result[u.id] = (
          status: open ? CoteStepStatus.open : CoteStepStatus.upcoming,
          selectable: open,
        );
      }
    }
    return result;
  }

  static int _expected(
    List<CoteEleve> eleves,
    List<CoteCours> cours,
    CoteCourseUnit unit,
  ) => CoteCourseProgress.expectedOf(eleves: eleves, cours: cours, unit: unit);

  static double _weighted(
    List<CoteStep> steps,
    int Function(CoteStep step) expected,
  ) {
    var done = 0.0;
    var total = 0;
    for (final s in steps) {
      final n = expected(s);
      done += s.progress * n;
      total += n;
    }
    return total == 0 ? 0 : done / total;
  }

  CoteStep? stepOf(String? id) =>
      id == null ? null : steps.where((s) => s.id == id).firstOrNull;

  CoteStepGroup groupOf(CoteStep step) =>
      groups.firstWhere((g) => g.steps.contains(step));

  /// L'étape par défaut (S4) : la première ouverte et incomplète ; sinon la
  /// dernière ouverte, puis la dernière close.
  CoteStep? get defaultStep {
    final all = steps;
    return all.where((s) => s.writable && s.progress < 1).firstOrNull ??
        all.where((s) => s.writable).lastOrNull ??
        all.where((s) => s.selectable).lastOrNull;
  }

  /// L'étape de l'adresse si elle se choisit, sinon celle par défaut.
  CoteStep? resolve(String? id) {
    final asked = stepOf(id);
    if (asked != null && asked.selectable) return asked;
    return defaultStep;
  }
}

/// La portée du bulletin (Par élève) qui suit l'étape choisie : son
/// trimestre, ou l'étape seule quand le bulletin tient sur une colonne.
CoteScope coteScopeForStep(CoteStep step, {required bool singleColumn}) =>
    singleColumn
    ? CoteScope(portee: CotePortee.colonne, cibleId: step.id)
    : CoteScope(portee: CotePortee.groupe, cibleId: step.periode.id);

/// Le tableau des étapes d'une classe prête : le bandeau et la saisie par
/// cours le lisent pareil.
extension CoteSaisieReadyBoard on CoteSaisieReady {
  CoteStepBoard get stepBoard => CoteStepBoard.of(
    classe: classe,
    year: year,
    eleves: eleves,
    cours: cours,
    cells: cells,
  );
}
