import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';

typedef _R = ResultsWireRead;

/// La lecture des listes (§3), de la clôture (§4) et du palmarès d'école (§5).
abstract final class ResultsClosureWire {
  static ResultsStudentsPage students(Object? raw) {
    final json = _R.map(raw);
    return ResultsStudentsPage(
      comparaisonLibelle: _R.textOrNull(json['comparaisonLibelle']),
      total: _R.intOr(json['total'], 0),
      page: _R.intOr(json['page'], 0),
      size: _R.intOr(json['size'], 0),
      eleves: [for (final s in _R.list(json['eleves'])) _R.student(s)],
    );
  }

  static ResultsClosureBoard board(Object? raw) {
    final json = _R.map(raw);
    return ResultsClosureBoard(
      situationAt: _R.instant(json['situationAt']),
      lignes: [for (final l in _R.list(json['lignes'])) line(l)],
      toutesCloturees: _R.flag(json['toutesCloturees']),
      historique: [for (final e in _R.list(json['historique'])) _event(e)],
    );
  }

  static ResultsClosureLine line(Object? raw) {
    final json = _R.map(raw);
    final reopen = _R.mapOrNull(json['rouvrable']);
    final task = _R.mapOrNull(json['tacheEnCours']);
    return ResultsClosureLine(
      cibleKey: _R.textOrNull(json['cibleKey']),
      code: _R.textOrNull(json['code']),
      libelle: _R.textOrNull(json['libelle']),
      rythme: ResultsRythme.fromWire(json['rythme']),
      uniteCloture: _R.textOrNull(json['uniteCloture']) ?? 'PERIODE',
      cycles: _R.cycles(json['cycles']),
      classesPretes: _R.intOr(json['classesPretes'], 0),
      classes: _R.intOr(json['classes'], 0),
      saisiePercent: _R.number(json['saisiePercent']),
      coursSansNote: _R.intOr(json['coursSansNote'], 0),
      elevesSansNote: _R.intOr(json['elevesSansNote'], 0),
      classesDetail: [
        for (final c in _R.list(json['classesDetail']))
          ResultsClassReadiness(
            classroomId: _R.text(_R.map(c)['classroomId']),
            classe: _R.textOrNull(_R.map(c)['classe']) ?? '',
            saisiePercent: _R.number(_R.map(c)['saisiePercent']),
            coursSansNote: _R.intOr(_R.map(c)['coursSansNote'], 0),
            elevesSansNote: _R.intOr(_R.map(c)['elevesSansNote'], 0),
            prete: _R.flag(_R.map(c)['prete']),
            scellee: _R.flag(_R.map(c)['scellee']),
            etat: ResultsFillState.fromWire(_R.map(c)['etat']),
            notesManquantes: _R.intOr(_R.map(c)['notesManquantes'], 0),
            coursVides: _R.intOr(_R.map(c)['coursVides'], 0),
            coursIncomplets: _R.intOr(_R.map(c)['coursIncomplets'], 0),
            elevesIncomplets: _R.intOr(_R.map(c)['elevesIncomplets'], 0),
          ),
      ],
      peutCloturer: _R.flag(json['peutCloturer']),
      refusCloture: _refusal(json['refusCloture']),
      tacheEnCoursId: task == null ? null : _R.textOrNull(task['tacheId']),
      rouvrable: reopen == null
          ? null
          : ResultsReopenable(
              cibleKey: _R.text(reopen['cibleKey']),
              code: _R.textOrNull(reopen['code']) ?? '',
              possible: _R.flag(reopen['possible']),
              refus: _refusal(reopen['refus']),
              bulletinsRemis: _R.intOr(reopen['bulletinsRemis'], 0),
            ),
      examensManquants: _exams(json['examensManquants']),
      examensDispenses: _exams(json['examensDispenses']),
    );
  }

  static List<ResultsMissingExams> _exams(Object? raw) => [
    for (final e in _R.list(raw))
      ResultsMissingExams(
        classroomId: _R.text(_R.map(e)['classroomId']),
        classe: _R.textOrNull(_R.map(e)['classe']) ?? '',
        cours: [
          for (final c in _R.list(_R.map(e)['cours']))
            ResultsMissingExam(
              coursId: _R.text(_R.map(c)['coursId']),
              libelle: _R.textOrNull(_R.map(c)['libelle']) ?? '—',
              periodeScolaireId: _R.textOrNull(_R.map(c)['periodeScolaireId']),
            ),
        ],
      ),
  ];

  static ResultsRefusal? _refusal(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    return ResultsRefusal(
      code: _R.textOrNull(json['code']) ?? '',
      message: _R.textOrNull(json['message']),
    );
  }

  static ResultsClosureEvent _event(Object? raw) {
    final json = _R.map(raw);
    return ResultsClosureEvent(
      geste: json['geste'] == 'REOUVERTURE'
          ? ResultsClosureGesture.reouverture
          : ResultsClosureGesture.cloture,
      cibleKey: _R.textOrNull(json['cibleKey']),
      code: _R.textOrNull(json['code']) ?? '',
      cycles: [
        for (final c in _R.list(json['cycles']))
          if (c is String) c,
      ],
      auteur: _R.textOrNull(json['auteur']),
      le: _R.instant(json['le']),
      motif: _R.textOrNull(json['motif']),
    );
  }

  /// La tâche d'école ; [retryAfter] vient de l'en-tête, en secondes.
  static ResultsClosureTask task(Object? raw, {Duration? retryAfter}) {
    final json = _R.map(raw);
    return ResultsClosureTask(
      id: _R.text(json['tacheId']),
      cibleKey: _R.textOrNull(json['cibleKey']),
      statut: switch (json['statut']) {
        'TERMINEE' => ResultsTaskStatut.terminee,
        'ECHOUEE' => ResultsTaskStatut.echouee,
        _ => ResultsTaskStatut.enCours,
      },
      classes: _R.intOr(json['classes'], 0),
      faites: _R.intOr(json['faites'], 0),
      scellees: _R.intOr(json['scellees'], 0),
      dejaScellees: _R.intOr(json['dejaScellees'], 0),
      refusees: _R.intOr(json['refusees'], 0),
      resultats: [
        for (final r in _R.list(json['resultats']))
          ResultsClassResult(
            classroomId: _R.textOrNull(_R.map(r)['classroomId']) ?? '',
            classe: _R.textOrNull(_R.map(r)['classe']) ?? '',
            statut: switch (_R.map(r)['statut']) {
              'SCELLEE' => ResultsClassOutcome.scellee,
              'DEJA_SCELLEE' => ResultsClassOutcome.dejaScellee,
              'REFUSEE' => ResultsClassOutcome.refusee,
              _ => ResultsClassOutcome.aFaire,
            },
            erreur: _refusal(_R.map(r)['erreur']),
          ),
      ],
      erreur: _refusal(json['erreur']),
      relance: retryAfter ?? const Duration(seconds: 2),
    );
  }

  static SchoolLeaders leaders(Object? raw) {
    final json = _R.map(raw);
    final head = _R.map(json['entete']);
    List<SchoolLeadersGroup> groups(Object? raw, String idKey) => [
      for (final g in _R.list(raw))
        SchoolLeadersGroup(
          id: _R.textOrNull(_R.map(g)[idKey]) ?? '',
          libelle: _R.textOrNull(_R.map(g)['libelle']) ?? '',
          cycleId: _R.textOrNull(_R.map(g)['cycleId']),
          eleves: [for (final s in _R.list(_R.map(g)['eleves'])) _R.student(s)],
        ),
    ];
    return SchoolLeaders(
      anneeScolaire: _R.textOrNull(head['anneeScolaire']) ?? '',
      cibleKey: _R.text(head['cibleKey']),
      cibleLibelle: _R.textOrNull(head['cibleLibelle']) ?? '',
      cycles: _R.cycles(head['cycles']),
      situationAt: _R.instant(head['situationAt']),
      ecole: [for (final s in _R.list(json['ecole'])) _R.student(s)],
      parCycle: groups(json['parCycle'], 'cycleId'),
      parNiveau: groups(json['parNiveau'], 'levelId'),
    );
  }
}
