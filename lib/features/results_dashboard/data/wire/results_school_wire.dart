import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';

typedef _R = ResultsWireRead;

/// Les ajouts du lot 2 au tableau de bord (§2 du contrat) : le bandeau de
/// l'école, le classement des classes et les cours. Absents d'un serveur plus
/// ancien, ils restent absents — jamais à zéro.
abstract final class ResultsSchoolWire {
  static ResultsSchool? school(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    final fill = _R.mapOrNull(json['remplissage']);
    return ResultsSchool(
      moyenne: _R.number(json['moyenne']),
      tauxReussite: _R.number(json['tauxReussite']),
      comparaison: ResultsDashboardWire.comparison(json['comparaison']),
      elevesClasses: _R.intOr(json['elevesClasses'], 0),
      effectif: _R.intOr(json['effectif'], 0),
      reussites: _R.intOr(json['reussites'], 0),
      cycleLibelle: _R.textOrNull(json['cycleLibelle']),
      frises: [
        for (final f in _R.list(json['frises'])) ResultsDashboardWire.frise(f),
      ],
      remplissage: fill == null
          ? null
          : ResultsSchoolFill(
              cibleKey: _R.textOrNull(fill['cibleKey']),
              code: _R.textOrNull(fill['code']) ?? '',
              classes: _R.intOr(fill['classes'], 0),
              ready: _R.intOr(fill['pretes'], 0),
              percent: _R.intOrNull(fill['pourcentage']),
              missing: _R.intOr(fill['notesManquantes'], 0),
            ),
    );
  }

  static List<ResultsRankedClass> ranking(Object? raw) => [
    for (final item in _R.list(raw)) _ranked(_R.map(item)),
  ];

  static ResultsRankedClass _ranked(WireJson json) => ResultsRankedClass(
    classroomId: _R.text(json['classroomId']),
    classe: _R.textOrNull(json['classe']) ?? '',
    levelId: _R.textOrNull(json['levelId']),
    niveau: _R.textOrNull(json['niveau']) ?? '',
    tauxReussite: _R.number(json['tauxReussite']),
    tauxDeltaPts: _R.number(json['tauxDeltaPts']),
    moyenne: _R.number(json['moyenne']),
    elevesClasses: _R.intOr(json['elevesClasses'], 0),
    effectif: _R.intOr(json['effectif'], 0),
  );

  static ResultsBelowAverage? belowAverage(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    final lowest = _R.mapOrNull(json['plusBasse']);
    return ResultsBelowAverage(
      nombre: _R.integer(json['nombre']),
      moyenne: _R.number(json['moyenne']),
      plusBasse: _R.textOrNull(lowest?['classe']),
      plusBasseMoyenne: _R.number(lowest?['moyenne']),
    );
  }

  static List<ResultsCourseAverage> courses(Object? raw) => [
    for (final item in _R.list(_R.map(raw)['cours'])) _course(_R.map(item)),
  ];

  static ResultsCourseAverage _course(WireJson json) => ResultsCourseAverage(
    brancheId: _R.text(json['brancheId']),
    libelle: _R.textOrNull(json['libelle']) ?? '',
    moyenne: _R.number(json['moyenne']),
    tauxReussite: _R.number(json['tauxReussite']),
    classes: _R.intOr(json['classes'], 0),
  );
}
