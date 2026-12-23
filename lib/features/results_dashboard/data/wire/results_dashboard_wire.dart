import 'package:school_app_flutter/features/results_dashboard/data/wire/results_school_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';

typedef _R = ResultsWireRead;

/// La lecture de `GET /academics/tableau-de-bord` (§2 du contrat).
abstract final class ResultsDashboardWire {
  static ResultsDashboard dashboard(Object? raw) {
    final json = _R.map(raw);
    return ResultsDashboard(
      entete: header(json['entete']),
      frises: [for (final f in _R.list(json['frises'])) frise(f)],
      chiffresCles: _figures(json['chiffresCles']),
      evolution: _evolution(json['evolution']),
      detail: _detail(json['detail']),
      repartition: [for (final b in _R.list(json['repartition'])) bucket(b)],
      meilleurs: [for (final s in _R.list(json['meilleurs'])) _R.student(s)],
      aSurveiller: _watch(json['aSurveiller']),
      ecole: ResultsSchoolWire.school(json['ecole']),
      classement: ResultsSchoolWire.ranking(json['classement']),
    );
  }

  static ResultsHeader header(Object? raw) {
    final json = _R.map(raw);
    final scope = ResultsScope.fromWire(json['scope']);
    if (scope == null) throw const FormatException('Périmètre inconnu');
    return ResultsHeader(
      anneeScolaire: _R.textOrNull(json['anneeScolaire']) ?? '',
      scope: scope,
      scopeId: _R.textOrNull(json['scopeId']),
      scopeLibelle: _R.textOrNull(json['scopeLibelle']) ?? '',
      cibleKey: _R.text(json['cibleKey']),
      cibleLibelle: _R.textOrNull(json['cibleLibelle']) ?? '',
      cibleStatut: ResultsStatut.fromWire(json['cibleStatut']),
      provisoire: _R.flag(json['provisoire']),
      effectif: _R.intOr(json['effectif'], 0),
      elevesClasses: _R.intOr(json['elevesClasses'], 0),
      nonClasses: _R.intOr(json['nonClasses'], 0),
      saisiePercent: _R.number(json['saisiePercent']),
      saisieCibleKey: _R.textOrNull(json['saisieCibleKey']),
      seuil: _R.intOr(json['seuil'], 50),
      rythmesMixtes: _R.flag(json['rythmesMixtes']),
      ciblesOffertes: [
        for (final item in _R.list(json['ciblesOffertes']))
          ResultsCibleOption(
            cibleKey: _R.text(_R.map(item)['cibleKey']),
            code: _R.textOrNull(_R.map(item)['code']),
            libelle: _R.textOrNull(_R.map(item)['libelle']) ?? '',
            statut: ResultsStatut.fromWire(_R.map(item)['statut']),
          ),
      ],
      vide: _R.flag(json['vide']),
      aujourdhui: _R.textOrNull(json['aujourdhui']),
      situationAt: _R.instant(json['situationAt']),
    );
  }

  static ResultsFrise frise(Object? raw) {
    final json = _R.map(raw);
    final annee = _R.mapOrNull(json['annee']);
    final anneeKey = _R.textOrNull(annee?['cibleKey']);
    return ResultsFrise(
      rythme: ResultsRythme.fromWire(json['rythme']),
      uniteCloture: _R.textOrNull(json['uniteCloture']) ?? 'PERIODE',
      cycles: _R.cycles(json['cycles']),
      groupes: [
        for (final item in _R.list(json['groupes']))
          () {
            final g = _R.map(item);
            final statut = g['statut'];
            return ResultsFriseGroup(
              cibleKey: _R.textOrNull(g['cibleKey']),
              libelle: _R.textOrNull(g['libelle']),
              statut: statut == null ? null : ResultsStatut.fromWire(statut),
              moyenne: _R.number(g['moyenne']),
              tauxReussite: _R.number(g['tauxReussite']),
              selectionnable: _R.flag(g['selectionnable']),
              cases: [for (final c in _R.list(g['cases'])) _case(c)],
            );
          }(),
      ],
      annee: annee == null || anneeKey == null
          ? null
          : ResultsFriseYear(
              cibleKey: anneeKey,
              statut: ResultsStatut.fromWire(annee['statut']),
              moyenne: _R.number(annee['moyenne']),
              tauxReussite: _R.number(annee['tauxReussite']),
              selectionnable: _R.flag(annee['selectionnable']),
            ),
    );
  }

  static ResultsFriseCase _case(Object? raw) {
    final json = _R.map(raw);
    return ResultsFriseCase(
      cibleKey: _R.text(json['cibleKey']),
      code: _R.textOrNull(json['code']) ?? '',
      libelle: _R.textOrNull(json['libelle']) ?? '',
      statut: ResultsStatut.fromWire(json['statut']),
      moyenne: _R.number(json['moyenne']),
      tauxReussite: _R.number(json['tauxReussite']),
      selectionnable: _R.flag(json['selectionnable']),
    );
  }

  static ResultsKeyFigures _figures(Object? raw) {
    final json = _R.map(raw);
    final entry = _R.mapOrNull(json['saisie']) ?? const {};
    return ResultsKeyFigures(
      moyenne: _R.number(json['moyenne']),
      tauxReussite: _R.number(json['tauxReussite']),
      comparaison: comparison(json['comparaison']),
      elevesClasses: _R.intOr(json['elevesClasses'], 0),
      effectif: _R.intOr(json['effectif'], 0),
      saisie: ResultsEntryProgress(
        percent: _R.number(entry['percent']),
        cibleKey: _R.textOrNull(entry['cibleKey']),
        classesEnRetard: _R.intOr(entry['classesEnRetard'], 0),
        anneeCloturee: _R.flag(entry['anneeCloturee']),
      ),
      reussites: _R.intOrNull(json['reussites']),
      proches: _R.intOrNull(json['proches']),
      enDifficulte: _R.intOrNull(json['enDifficulte']),
    );
  }

  static ResultsComparison? comparison(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    final libelle = _R.textOrNull(json['libelle']) ?? '';
    return ResultsComparison(
      cibleKey: _R.textOrNull(json['cibleKey']),
      code: _R.textOrNull(json['code']) ?? libelle,
      libelle: libelle,
      moyenneDeltaPts: _R.number(json['moyenneDeltaPts']),
      tauxDeltaPts: _R.number(json['tauxDeltaPts']),
    );
  }

  static ResultsEvolution _evolution(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return const ResultsEvolution();
    final parCycle = json['parCycle'];
    return ResultsEvolution(
      series: [for (final s in _R.list(json['series'])) _series(s)],
      parCycle: parCycle is List
          ? [for (final s in parCycle) _series(s)]
          : null,
      unePeriodeSeulement: _R.flag(json['unePeriodeSeulement']),
    );
  }

  static ResultsEvolutionSeries _series(Object? raw) {
    final json = _R.map(raw);
    final points = json['points'];
    return ResultsEvolutionSeries(
      scope: ResultsScope.fromWire(json['scope']) ?? ResultsScope.school,
      id: _R.textOrNull(json['id']),
      libelle: _R.textOrNull(json['libelle']) ?? '',
      principale: _R.flag(json['principale']),
      points: points is! List
          ? null
          : [
              for (final p in points)
                ResultsEvolutionPoint(
                  cibleKey: _R.textOrNull(_R.map(p)['cibleKey']),
                  code: _R.textOrNull(_R.map(p)['code']) ?? '',
                  moyenne: _R.number(_R.map(p)['moyenne']),
                  tauxReussite: _R.number(_R.map(p)['tauxReussite']),
                  enCours: _R.flag(_R.map(p)['enCours']),
                ),
            ],
    );
  }

  static ResultsDetail _detail(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return const ResultsDetail();
    return ResultsDetail(
      kind: ResultsDetailKind.fromWire(json['kind']),
      groupes: [
        for (final item in _R.list(json['groupes']))
          ResultsDetailGroup(
            cycleId: _R.textOrNull(_R.map(item)['cycleId']),
            cycleLibelle: _R.textOrNull(_R.map(item)['cycleLibelle']),
            moyenne: _R.number(_R.map(item)['moyenne']),
            tauxReussite: _R.number(_R.map(item)['tauxReussite']),
            elevesClasses: _R.intOr(_R.map(item)['elevesClasses'], 0),
            effectif: _R.intOr(_R.map(item)['effectif'], 0),
            lignes: [
              for (final l in _R.list(_R.map(item)['lignes']))
                ResultsDetailLine(
                  id: _R.text(_R.map(l)['id']),
                  libelle: _R.textOrNull(_R.map(l)['libelle']) ?? '',
                  moyenne: _R.number(_R.map(l)['moyenne']),
                  tauxReussite: _R.number(_R.map(l)['tauxReussite']),
                  max: _R.number(_R.map(l)['max']),
                  elevesClasses: _R.intOr(_R.map(l)['elevesClasses'], 0),
                  effectif: _R.intOr(_R.map(l)['effectif'], 0),
                  meilleure: _R.flag(_R.map(l)['meilleure']),
                ),
            ],
          ),
      ],
    );
  }

  /// Une tranche de la répartition (partagée avec Résultats par classe).
  static ResultsBucket bucket(Object? raw) {
    final json = _R.map(raw);
    return ResultsBucket(
      tranche: _R.text(json['tranche']),
      min: _R.number(json['min']) ?? 0,
      max: _R.number(json['max']) ?? 0,
      eleves: _R.intOr(json['eleves'], 0),
      part: _R.number(json['part']) ?? 0,
      procheReussite: _R.flag(json['procheReussite']),
    );
  }

  static ResultsWatch _watch(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return const ResultsWatch();
    final below = _R.mapOrNull(json['sousSeuil']);
    final drop = _R.mapOrNull(json['enBaisse']);
    return ResultsWatch(
      sousSeuil: _R.intOr(below?['eleves'], 0),
      enBaisse: drop == null ? null : _R.intOr(drop['eleves'], 0),
      depuis: _R.textOrNull(drop?['depuis']),
      coursFaibles: [
        for (final c in _R.list(json['coursFaibles']))
          ResultsWeakCourse(
            libelle: _R.textOrNull(_R.map(c)['libelle']) ?? '',
            moyenne: _R.number(_R.map(c)['moyenne']),
            tauxReussite: _R.number(_R.map(c)['tauxReussite']),
          ),
      ],
      classesEnRetard: [
        for (final c in _R.list(json['classesEnRetard']))
          ResultsLateClass(
            classroomId: _R.text(_R.map(c)['classroomId']),
            classe: _R.textOrNull(_R.map(c)['classe']) ?? '',
            saisiePercent: _R.number(_R.map(c)['saisiePercent']),
            coursSansNote: _R.intOr(_R.map(c)['coursSansNote'], 0),
          ),
      ],
      classesSousMoyenne: ResultsSchoolWire.belowAverage(
        json['classesSousMoyenne'],
      ),
    );
  }
}
